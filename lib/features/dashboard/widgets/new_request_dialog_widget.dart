import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle, rootBundle;
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart_delivery/api/api_response_extension.dart';
import 'package:sixam_mart_delivery/common/models/response_model.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/slider_button_widget.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/screens/order_details_screen.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_design_widgets.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_requset_widget.dart' show OrderRouteStop;
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_route_animator.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/helper/alarm_sound_helper.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/distance_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/image_cache_helper.dart';
import 'package:sixam_mart_delivery/helper/notification_helper.dart' show ensureNewOrderAlarm, silenceNewOrderAlarm, takePendingAlarm;
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// What the delivery man sees when a new order arrives: a full page over whatever screen the app is on. It opens when the order
/// arrives while the app is open, and when the app is opened or brought to the front while an order is waiting (see
/// [NewRequestDialogWidget.showWaitingOrder]).
///
///   +-------------------------------------------------+
///   | ( Ignore x )                  (bell) New Order   |
///   |                                                 |
///   |        MAP: you -> pick-up -> customer          |   the two roads grow one after the other
///   |                                                 |
///   |=================================================|
///   |              Estimated Earning                  |
///   |                   Rs 60            [ COD ]      |
///   |   To pickup 2.1 km | Trip 3.1 km | Est. 18 min  |
///   |   [logo] Pizza Palace              5 mins ago   |
///   |   o Pickup      12 Main Street                  |
///   |   P Deliver to  45 Park Road                    |
///   |-------------------------------------------------|
///   |   ( Swipe to accept order  >>> )                |   stays at the bottom
///   +-------------------------------------------------+
///
/// A request has to be answered: the back button does nothing and the alarm rings (sound as an alarm, plus a buzz) until it is
/// accepted or ignored - or until it is no longer available (someone else took it, or the customer cancelled it), when the alarm stops
/// and the page says so. An order that was ASSIGNED to the delivery man has nothing to accept: the page rings until "View order" is
/// tapped. A request is read from the requests list; an assigned order is read from the server.
class NewRequestDialogWidget extends StatefulWidget {
  final int orderId;
  /// True for a request the delivery man can accept or ignore; false for an order that was assigned to him.
  final bool isRequest;
  /// Parcels (and prescriptions) have no item list.
  final bool hideItemCount;
  /// Called after the request was accepted (the dashboard goes back to Home).
  final VoidCallback? onAccepted;
  /// False in tests (no sound).
  final bool alarm;

  const NewRequestDialogWidget({super.key, required this.orderId, required this.isRequest, required this.hideItemCount, this.onAccepted, this.alarm = true});

  /// How often the page asks the server whether the request is still there.
  static const Duration checkEvery = Duration(seconds: 8);

  /// Requests older than this are not put on the page when the app is opened (they are in the Request list).
  static const Duration waitingOrderMaxAge = Duration(minutes: 60);

  static bool _pageIsOpen = false;

  /// True while the New Order page is on the screen. Code that clears dialogs (the location-permission check) must leave it alone.
  static bool get isOpen => _pageIsOpen;
  static final Set<int> _alreadyShown = <int>{};

  /// How the alarm is started and stopped (replaced in tests, which have no phone to ring).
  static Future<bool> Function(int orderId, bool isRequest) alarmStarter = (int orderId, bool isRequest) => ensureNewOrderAlarm(orderId, isRequest: isRequest);
  static Future<void> Function() alarmStopper = silenceNewOrderAlarm;

  /// Opens the page for this order - unless a page is already open. This is the one way the page is opened, whether the order
  /// arrived while the app was open or while it was in the background.
  static Future<void> show({required int orderId, required bool isRequest, required bool hideItemCount, VoidCallback? onAccepted}) async {
    if(_pageIsOpen) {
      return;
    }
    _pageIsOpen = true;
    _alreadyShown.add(orderId);
    try {
      /// useSafeArea: false - the page paints itself edge to edge (the map runs under the status bar)
      await Get.dialog(
        NewRequestDialogWidget(orderId: orderId, isRequest: isRequest, hideItemCount: hideItemCount, onAccepted: onAccepted),
        useSafeArea: false, barrierDismissible: false,
      );
    } finally {
      _pageIsOpen = false;
    }
  }

  /// Opens the page for an order the delivery man has not seen on it yet. Called when the app is opened or brought back to the
  /// front: an order that arrived while the app was in the background only rang the alarm, so this is what shows it.
  static Future<void> showWaitingOrder({VoidCallback? onAccepted}) async {
    try {
      if(_pageIsOpen || !Get.find<AuthController>().isLoggedIn()) {
        return;
      }
      if(AppConstants.appMode == AppMode.ride) {
        return;
      }

      /// an order the background alarm was ringing for: open the page on exactly that order (a request or an assigned one)
      final pending = await takePendingAlarm();
      if(pending != null && !_pageIsOpen && !_alreadyShown.contains(pending.orderId)) {
        await show(orderId: pending.orderId, isRequest: pending.isRequest, hideItemCount: pending.hideItemCount, onAccepted: onAccepted);
        return;
      }

      final ProfileController profile = Get.find<ProfileController>();
      if(profile.profileModel == null || profile.profileModel!.active != 1) {
        return;
      }
      final OrderController controller = Get.find<OrderController>();
      await controller.getLatestOrders();
      if(_pageIsOpen) {
        return;
      }
      final DateTime now = DateTime.now();
      for(final OrderModel order in controller.latestOrderList ?? <OrderModel>[]) {
        final int? id = order.id;
        if(id == null || _alreadyShown.contains(id) || order.createdAt == null) {
          continue;
        }
        try {
          if(now.difference(DateConverterHelper.dateTimeStringToDate(order.createdAt!)) > waitingOrderMaxAge) {
            continue;
          }
        } catch (_) {
          continue;
        }
        await show(
          orderId: id, isRequest: true, onAccepted: onAccepted,
          hideItemCount: order.orderType == 'parcel' || (order.prescriptionOrder ?? false),
        );
        return;
      }
    } catch(e) {
      debugPrint('new order page: waiting order not shown: $e');
    }
  }

  @override
  State<NewRequestDialogWidget> createState() => _NewRequestDialogWidgetState();
}

class _NewRequestDialogWidgetState extends State<NewRequestDialogWidget> with TickerProviderStateMixin {
  Timer? _timer;
  Timer? _check;
  AudioPlayer? _audioPlayer;
  late final AnimationController _pulse;
  late final OrderRouteAnimator _route;
  GoogleMapController? _mapController;
  Set<Marker> _markers = <Marker>{};
  /// Where the phone last was, for when the app has not recorded the delivery man's position yet (just after it opened).
  LatLng? _lastKnown;

  OrderModel? _order;
  bool _accepting = false;
  /// Why the last swipe did not accept the order (too far from the pick-up, taken by someone else, no GPS ...), as the server says it.
  String? _acceptError;
  /// True once the order was answered or the page closed: an alarm that is still starting must then be switched straight off.
  bool _alarmStopped = false;
  /// False once the request is gone (taken by someone else, cancelled): the page stops ringing and says so.
  bool _available = true;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
    _route = OrderRouteAnimator(
      vsync: this,
      onChanged: () {
        if(mounted) {
          setState(() {});
        }
      },
      onFocus: (LatLngBounds bounds) {
        try {
          _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 56));
        } catch (_) {}
      },
    );
    if(widget.alarm) {
      _startAlarm();
    }
    _loadOrder();
    Get.find<OrderController>().getOrderDetails(widget.orderId, widget.hideItemCount);
    if(widget.isRequest) {
      _check = Timer.periodic(NewRequestDialogWidget.checkEvery, (_) => _checkStillThere());
    }
  }

  @override
  void dispose() {
    _alarmStopped = true;
    _timer?.cancel();
    _check?.cancel();
    _audioPlayer?.dispose();
    _pulse.dispose();
    _route.dispose();
    super.dispose();
  }

  /// The alarm rings in the background service, not in this page: it keeps ringing (and keeps its notification) if the delivery man
  /// closes the app or swipes it away, and goes on until the order is answered. Only if the service cannot start does the page ring
  /// by itself.
  Future<void> _startAlarm() async {
    final bool inService = await NewRequestDialogWidget.alarmStarter(widget.orderId, widget.isRequest);
    if(_alarmStopped || !mounted) {
      /// the page was answered or closed while the alarm was still starting
      if(inService && widget.alarm) {
        NewRequestDialogWidget.alarmStopper();
      }
      return;
    }
    if(!inService && _timer == null) {
      _ring();
      _timer = Timer.periodic(const Duration(seconds: 3), (timer) => _ring());
    }
  }

  void _stopAlarm() {
    _alarmStopped = true;
    _timer?.cancel();
    _timer = null;
    _audioPlayer?.stop();
    if(widget.alarm) {
      NewRequestDialogWidget.alarmStopper();
    }
  }

  Future<void> _ring() async {
    final AudioPlayer? player = await AlarmSound.ring(_audioPlayer);
    if(!mounted) {
      player?.dispose();
      return;
    }
    _audioPlayer = player;
    AlarmSound.buzz();
  }

  OrderModel? _fromRequestList() {
    return Get.find<OrderController>().latestOrderList?.firstWhereOrNull((OrderModel order) => order.id == widget.orderId);
  }

  /// A request is read from the requests list (it is not the delivery man's own order yet, so the single-order call refuses it);
  /// an assigned order is read from the server by its number. The list may not hold it yet when the page opens, so it is read again.
  Future<void> _loadOrder() async {
    try {
      final OrderController controller = Get.find<OrderController>();
      if(widget.isRequest) {
        OrderModel? order = _fromRequestList();
        for(int attempt = 0; order == null && attempt < 3 && mounted; attempt++) {
          await controller.getLatestOrders();
          order = _fromRequestList();
          if(order == null) {
            await Future.delayed(const Duration(milliseconds: 800));
          }
        }
        if(order != null && mounted) {
          _onOrderLoaded(order);
          return;
        }
      }
      final Response response = await controller.orderServiceInterface.getOrderWithId(widget.orderId);
      if(response.statusCode == 200 && mounted) {
        _onOrderLoaded(OrderModel.fromJson(response.content));
      } else if(mounted && widget.isRequest && _order == null) {
        /// a request that is in neither place is gone
        _stopAlarm();
        setState(() => _available = false);
      }
    } catch (e) {
      debugPrint('new order page: order #${widget.orderId} not loaded: $e');
    }
  }

  void _onOrderLoaded(OrderModel order) {
    setState(() => _order = order);
    _buildMarkers(order);
    _startRoute(order);
  }

  /// Finds where you are (if the app has not recorded it yet), lets the page and the map finish opening, then draws the roads.
  Future<void> _startRoute(OrderModel order) async {
    if(Get.find<ProfileController>().recordLocationBody == null) {
      await _resolveMe();
      if(mounted && _lastKnown != null) {
        _buildMarkers(order);
      }
    }
    await Future.delayed(const Duration(milliseconds: 500));
    if(mounted) {
      _route.loadFor(order: order, parcel: order.orderType == 'parcel', orderController: Get.find<OrderController>(), fallbackMe: _lastKnown);
    }
  }

  Future<void> _resolveMe() async {
    try {
      Position? position = await Geolocator.getLastKnownPosition();
      position ??= await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 4)));
      _lastKnown = LatLng(position.latitude, position.longitude);
    } catch (_) {}
  }

  /// Where the three pins go: the pick-up (the shop, or the sender of a parcel), the customer (or the receiver), and you.
  ({LatLng? pickup, LatLng? drop, LatLng? me}) _points(OrderModel o) {
    LatLng? point(String? lat, String? lng) {
      final double? la = double.tryParse(lat ?? ''), ln = double.tryParse(lng ?? '');
      return (la == null || ln == null || (la == 0 && ln == 0)) ? null : LatLng(la, ln);
    }
    final bool parcel = o.orderType == 'parcel';
    final recorded = Get.find<ProfileController>().recordLocationBody;
    return (
      pickup: parcel ? point(o.deliveryAddress?.latitude, o.deliveryAddress?.longitude) : point(o.storeLat, o.storeLng),
      drop: parcel ? point(o.receiverDetails?.latitude, o.receiverDetails?.longitude) : point(o.deliveryAddress?.latitude, o.deliveryAddress?.longitude),
      me: recorded == null ? _lastKnown : point('${recorded.latitude}', '${recorded.longitude}'),
    );
  }

  Future<Uint8List> _asset(String path, int width) async {
    final ByteData data = await rootBundle.load(path);
    final ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
    final ui.FrameInfo frame = await codec.getNextFrame();
    return (await frame.image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  }

  Future<void> _buildMarkers(OrderModel o) async {
    try {
      final bool parcel = o.orderType == 'parcel';
      final pts = _points(o);
      final Uint8List shop = await _asset(parcel ? Images.userMarker : Images.restaurantMarker, parcel ? 70 : 100);
      final Uint8List customer = await _asset(Images.customerMarker, 100);
      final Uint8List you = await _asset(Images.yourMarker, 100);
      if(!mounted) {
        return;
      }
      setState(() => _markers = {
        if(pts.pickup != null) Marker(markerId: const MarkerId('pickup'), position: pts.pickup!, icon: BitmapDescriptor.bytes(shop, height: 40, width: 40)),
        if(pts.drop != null) Marker(markerId: const MarkerId('drop'), position: pts.drop!, icon: BitmapDescriptor.bytes(customer, height: 40, width: 40)),
        if(pts.me != null) Marker(markerId: const MarkerId('me'), position: pts.me!, icon: BitmapDescriptor.bytes(you, height: 40, width: 40)),
      });
      _fitPins();
    } catch (e) {
      debugPrint('new order page: pins not drawn: $e');
    }
  }

  /// Shows all the pins (until the roads are drawn, which then takes over the camera).
  void _fitPins() {
    if(_order == null || _mapController == null) {
      return;
    }
    final pts = _points(_order!);
    final List<LatLng> all = [if(pts.pickup != null) pts.pickup!, if(pts.drop != null) pts.drop!, if(pts.me != null) pts.me!];
    if(all.length < 2) {
      return;
    }
    double south = all.first.latitude, north = all.first.latitude, west = all.first.longitude, east = all.first.longitude;
    for(final LatLng p in all) {
      south = p.latitude < south ? p.latitude : south;
      north = p.latitude > north ? p.latitude : north;
      west = p.longitude < west ? p.longitude : west;
      east = p.longitude > east ? p.longitude : east;
    }
    try {
      _mapController!.moveCamera(CameraUpdate.newLatLngBounds(LatLngBounds(southwest: LatLng(south, west), northeast: LatLng(north, east)), 56));
    } catch (_) {}
  }

  /// A request can leave the list while the page is open (someone else accepted it, or the customer cancelled it). The page then
  /// stops ringing and says so, instead of letting the delivery man swipe a request that is gone.
  Future<void> _checkStillThere() async {
    if(_accepting || !mounted || !_available) {
      return;
    }
    try {
      final OrderController controller = Get.find<OrderController>();
      await controller.getLatestOrders();
      if(!mounted || _accepting || controller.latestOrderList == null) {
        return;
      }
      if(!controller.latestOrderList!.any((OrderModel order) => order.id == widget.orderId)) {
        _stopAlarm();
        setState(() => _available = false);
      } else if(widget.alarm && _timer == null && !_alarmStopped) {
        /// still there: make sure the alarm is still going (tapping its notification stops it)
        NewRequestDialogWidget.alarmStarter(widget.orderId, widget.isRequest);
      }
    } catch(e) {
      debugPrint('new order page: availability check failed: $e');
    }
  }

  /// Closes this page itself. (Not Get.back(): while a message is still showing, Get.back() only dismisses that message.)
  void _close() {
    _stopAlarm();
    if(mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  /// An assigned order: open it.
  void _viewOrder() {
    _stopAlarm();
    if(Get.isDialogOpen ?? false) {
      Get.back();
    }
    Get.offAllNamed(RouteHelper.getOrderDetailsRoute(widget.orderId, fromNotification: true));
  }

  /// Accept (the swipe): the app sends the delivery man's position and the server decides whether he is close enough to take the
  /// order. Accepted: the page closes and the order opens. Refused (too far from the pick-up, taken by someone else, no GPS ...): the
  /// page STAYS, says why in the words of the server, and the bar comes back - so he can ignore it, or move closer and try again.
  Future<void> _accept() async {
    final OrderModel? order = _order;
    if(_accepting || order == null) {
      return;
    }
    setState(() {
      _accepting = true;
      _acceptError = null;
    });
    final OrderController controller = Get.find<OrderController>();
    try {
      bool stillThere() => controller.latestOrderList?.any((OrderModel item) => item.id == widget.orderId) ?? false;
      if(!stillThere()) {
        await controller.getLatestOrders();
        if(!stillThere()) {
          _stopAlarm();
          if(mounted) {
            setState(() => _available = false);
          }
          return;
        }
      }
      if(controller.currentOrderList == null) {
        await controller.getRunningOrders(1, status: 'all');
      }

      final ResponseModel result = await controller.acceptRequest(order.id, order);
      if(result.isSuccess) {
        _close();
        widget.onAccepted?.call();
        order.orderStatus = (order.orderStatus == 'pending' || order.orderStatus == 'confirmed') ? 'accepted' : order.orderStatus;
        Get.toNamed(
          RouteHelper.getOrderDetailsRoute(order.id),
          arguments: OrderDetailsScreen(orderId: order.id, isRunningOrder: true, orderIndex: controller.currentOrderList!.length - 1),
        );
      } else {
        /// the alarm has done its job: he has seen the order and tried to take it
        _stopAlarm();
        controller.getLatestOrders();
        if(mounted) {
          setState(() => _acceptError = (result.message ?? '').trim().isEmpty ? 'could_not_accept_order'.tr : result.message);
        }
      }
    } catch(e) {
      debugPrint('new order page: accept failed: $e');
      _stopAlarm();
      if(mounted) {
        setState(() => _acceptError = 'could_not_accept_order'.tr);
      }
    } finally {
      if(mounted) {
        setState(() => _accepting = false);
      }
    }
  }

  /// Ignore: the request is dropped from the list (the same as on the request card) and the alarm stops.
  void _ignore() {
    if(_accepting) {
      return;
    }
    final OrderController controller = Get.find<OrderController>();
    final int index = controller.latestOrderList?.indexWhere((OrderModel item) => item.id == widget.orderId) ?? -1;
    if(index >= 0) {
      controller.ignoreOrder(index);
    }
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final ThemeData theme = Theme.of(context);
    final bool mustAnswer = widget.isRequest && _available;
    final OrderModel? o = _order;
    final MediaQueryData media = MediaQuery.of(context);

    /// the map is light in both themes, so the status bar icons over it are dark; the bottom bar follows the theme
    final SystemUiOverlayStyle overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: t.card,
      systemNavigationBarIconBrightness: t.dark ? Brightness.light : Brightness.dark,
    );

    final String title = !_available ? 'order_no_longer_available'.tr : widget.isRequest ? 'new_order_request'.tr : 'new_order_assigned'.tr;
    final double mapHeight = (media.size.height * (media.size.height < 640 ? 0.34 : 0.42)).clamp(200.0, 420.0);

    final LatLng start = (o == null ? null : _points(o).pickup) ?? const LatLng(20.5937, 78.9629);

    return PopScope(
      canPop: !mustAnswer,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlay,
        child: Dialog.fullscreen(
          backgroundColor: theme.scaffoldBackgroundColor,
          child: Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Stack(children: [

                  /// the map: you -> pick-up -> customer
                  Positioned(
                    top: 0, left: 0, right: 0, height: mapHeight + 28,
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(target: start, zoom: 14),
                      minMaxZoomPreference: const MinMaxZoomPreference(0, 18),
                      padding: EdgeInsets.only(top: media.padding.top + 64, bottom: 40, left: 12, right: 12),
                      zoomControlsEnabled: false, myLocationButtonEnabled: false, mapToolbarEnabled: false, compassEnabled: false,
                      markers: _markers,
                      polylines: _route.polylines,
                      onMapCreated: (GoogleMapController controller) {
                        _mapController = controller;
                        Future.delayed(const Duration(milliseconds: 300), _fitPins);
                      },
                    ),
                  ),

                  /// over the map: Ignore (or close) on the left, and what the two roads mean on the right
                  Positioned(
                    top: media.padding.top + 10, left: 14, right: 14,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                      mustAnswer
                          ? _MapPill(label: 'ignore'.tr, icon: Icons.close_rounded, color: t.danger, onTap: _accepting ? null : _ignore)
                          : _MapPill(label: 'close'.tr, icon: Icons.close_rounded, color: const Color(0xFF0F1A14), onTap: _close),
                    ]),
                  ),
                  if(_route.hasRoute) Positioned(
                    top: media.padding.top + 10, right: 14,
                    child: OrderRouteLegend(pickupLabel: 'pickup'.tr, dropLabel: 'deliver_to'.tr),
                  ),

                  /// the card under the map, with the answer pinned at its bottom
                  Positioned(
                    top: mapHeight, left: 0, right: 0, bottom: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: t.card,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                        border: Border(top: BorderSide(color: t.cardBorder)),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: t.dark ? 0.5 : 0.16), blurRadius: 20, offset: const Offset(0, -4))],
                      ),
                      child: Column(children: [

                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                              _SheetTitle(animation: _pulse, ringing: _available, label: title),
                              const SizedBox(height: 14),
                              if(!_available) _Note(t: t, icon: Icons.info_outline_rounded, text: 'order_no_longer_available_message'.tr, danger: true),
                              if(!widget.isRequest) _Note(t: t, icon: Icons.assignment_turned_in_rounded, text: 'order_assigned_to_you'.tr, danger: false),
                              if(_acceptError != null) _Note(t: t, icon: Icons.location_off_rounded, title: 'could_not_accept_order'.tr, text: _acceptError!, danger: true),
                              _OrderDetails(
                                orderId: widget.orderId, order: o, hideItems: widget.hideItemCount, dim: !_available,
                                toPickupKm: _route.kmOf('pickup'), tripKm: _route.kmOf('deliver'),
                              ),

                              /// Ignore again, at the end of the page
                              if(mustAnswer) ...[
                                const SizedBox(height: 18),
                                _IgnoreButton(label: 'ignore'.tr, onTap: _accepting ? null : _ignore),
                              ],
                            ]),
                          ),
                        ),

                        /// the answer
                        Container(
                          padding: EdgeInsets.fromLTRB(16, 12, 16, 14 + media.viewPadding.bottom),
                          decoration: BoxDecoration(border: Border(top: BorderSide(color: t.cardBorder))),
                          child: mustAnswer
                              ? SliderButton(
                                  key: const ValueKey('new_order_accept'),
                                  label: 'swipe_to_accept'.tr, enabled: o != null && !_accepting, action: _accept, solid: true,
                                )
                              : FlowButton(
                                  key: const ValueKey('new_order_view'),
                                  label: widget.isRequest ? 'close'.tr : 'view_order'.tr,
                                  onPressed: widget.isRequest ? _close : _viewOrder,
                                ),
                        ),

                      ]),
                    ),
                  ),

                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A white pill on the map with a word and an icon ("Ignore x", "Close x").
class _MapPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _MapPill({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white, elevation: 4, shadowColor: Colors.black.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label, maxLines: 1, style: robotoBold.copyWith(fontSize: 14.5, color: onTap == null ? Colors.black38 : color)),
            const SizedBox(width: 6),
            Icon(icon, size: 18, color: onTap == null ? Colors.black38 : color),
          ]),
        ),
      ),
    );
  }
}

/// The sheet's heading: a bell that shakes and sends out a ring while the alarm is going, and what this is ("New Order Request").
class _SheetTitle extends StatelessWidget {
  final Animation<double> animation;
  final bool ringing;
  final String label;
  const _SheetTitle({required this.animation, required this.ringing, required this.label});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      SizedBox(
        width: 40, height: 40,
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            final double phase = ringing ? animation.value : 1;
            return Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
              if(ringing) Opacity(
                opacity: (1 - phase) * 0.5,
                child: Container(width: 30 + 10 * phase, height: 30 + 10 * phase, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.brand, width: 2))),
              ),
              Container(
                width: 30, height: 30,
                decoration: BoxDecoration(shape: BoxShape.circle, color: ringing ? t.brand : Theme.of(context).disabledColor),
                child: Transform.rotate(
                  /// a short shake in the first third of every cycle, then still
                  angle: ringing && phase < 0.35 ? 0.35 * (1 - phase / 0.35) * ((phase * 24).floor().isEven ? 1 : -1) : 0,
                  child: Icon(ringing ? Icons.notifications_active_rounded : Icons.notifications_off_rounded, color: Colors.white, size: 17),
                ),
              ),
            ]);
          },
        ),
      ),
      const SizedBox(width: 8),
      Flexible(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 19, height: 1.2, color: t.text))),
    ]);
  }
}

/// A short message box: "This order is no longer available" (red) or "This order has been assigned to you" (green).
class _Note extends StatelessWidget {
  final ProfileTokens t;
  final IconData icon;
  final String text;
  final bool danger;
  final String? title;
  const _Note({required this.t, required this.icon, required this.text, required this.danger, this.title});

  @override
  Widget build(BuildContext context) {
    final Color tone = danger ? t.danger : t.brandDark;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: danger ? (t.dark ? t.danger.withValues(alpha: 0.14) : const Color(0xFFFEF2F2)) : t.tileBg, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: danger ? t.dangerBorder : t.tileBorder),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 22, color: tone),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if(title != null) ...[
            Text(title!, style: robotoBold.copyWith(fontSize: 14.5, height: 1.3, color: tone)),
            const SizedBox(height: 3),
          ],
          Text(text, style: robotoMedium.copyWith(fontSize: 14, height: 1.35, color: danger ? t.text : tone)),
        ])),
      ]),
    );
  }
}

/// The order under the map: what it pays (big), how far and how long, who it is from, and the trip. Grey bars while it is still
/// being read.
class _OrderDetails extends StatelessWidget {
  final int orderId;
  final OrderModel? order;
  final bool hideItems;
  final bool dim;
  final double? toPickupKm;
  final double? tripKm;
  const _OrderDetails({required this.orderId, required this.order, required this.hideItems, required this.dim, required this.toPickupKm, required this.tripKm});

  /// A rough time for the whole trip at 25 km/h (a bike in a town); the real time depends on the traffic.
  static int _minutes(double km) => (km / 25 * 60).ceil().clamp(1, 9999);

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final OrderModel? o = order;
    final bool parcel = o?.orderType == 'parcel';
    final bool prescription = o?.prescriptionOrder ?? false;

    final bool isRideActive = AppConstants.appMode == AppMode.ride;
    final config = Get.find<SplashController>().configModel;
    final bool showEarning = isRideActive ? (config?.showRiderEarning ?? false) : (config?.showDmEarning ?? false);
    final bool showEarningNow = o != null && showEarning && Get.find<ProfileController>().profileModel?.earnings == 1
        && o.originalDeliveryCharge != null && o.dmTips != null;

    String time = '';
    if(o?.createdAt != null) {
      try {
        time = DateConverterHelper.beforeTimeFormat(o!.createdAt!);
      } catch (_) {}
    }

    /// the shop address, or for a parcel the address it is collected from
    final String pickupAddress = o == null ? '' : parcel ? o.deliveryAddress?.address ?? '' : o.storeAddress ?? '';
    final String dropAddress = o == null ? '' : parcel ? o.receiverDetails?.address ?? '' : o.deliveryAddress?.address ?? '';
    final String name = o == null ? '${'order'.tr} #$orderId' : parcel ? o.parcelCategory?.name ?? '${'order'.tr} #$orderId' : o.storeName ?? '${'order'.tr} #$orderId';

    final String pay = o == null ? '' : OrderUi.paymentText(o.paymentMethod, detailed: true);
    final bool cod = o?.paymentMethod == 'cash_on_delivery';

    Widget bar(double? width, {double height = 14}) => Container(
      height: height, width: width,
      decoration: BoxDecoration(color: t.dark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE9EEEB), borderRadius: BorderRadius.circular(7)),
    );

    Widget stat(IconData icon, String value, String label) => Expanded(child: Column(children: [
      Icon(icon, size: 20, color: t.brandDark),
      const SizedBox(height: 4),
      FittedBox(fit: BoxFit.scaleDown, child: Text(value, maxLines: 1, style: robotoBold.copyWith(fontSize: 15.5, color: t.text))),
      const SizedBox(height: 1),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted)),
    ]));

    if(o == null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: bar(150, height: 18)), const SizedBox(height: 12), Center(child: bar(120, height: 34)),
        const SizedBox(height: 20), bar(null, height: 56), const SizedBox(height: 16), bar(null), const SizedBox(height: 10), bar(null), const SizedBox(height: 10), bar(200),
      ]);
    }

    final double? total = (toPickupKm != null || tripKm != null) ? (toPickupKm ?? 0) + (tripKm ?? 0) : null;

    return Opacity(
      opacity: dim ? 0.55 : 1,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        /// what it pays
        if(showEarningNow) ...[
          Text('estimated_earning'.tr, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 14, color: t.textMuted)),
          const SizedBox(height: 4),
          Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
            Flexible(child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                PriceConverterHelper.convertPrice(o.originalDeliveryCharge! + o.dmTips!), maxLines: 1, textDirection: TextDirection.ltr,
                style: robotoBold.copyWith(fontSize: 38, height: 1.1, color: t.text),
              ),
            )),
            if(pay.isNotEmpty) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: cod ? (t.dark ? const Color(0xFFFFD66B).withValues(alpha: 0.16) : const Color(0xFFFFF1CC)) : t.neutralTileBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: cod ? (t.dark ? const Color(0xFFFFD66B).withValues(alpha: 0.5) : const Color(0xFFF1D58A)) : t.neutralTileBorder),
                ),
                child: Text(pay, maxLines: 1, style: robotoBold.copyWith(fontSize: 12.5, color: cod ? (t.dark ? const Color(0xFFFFD66B) : const Color(0xFF8A5A00)) : t.text)),
              ),
            ],
          ]),
          const SizedBox(height: 16),
        ],

        /// how far and how long
        if(toPickupKm != null || tripKm != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.tileBorder)),
            child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if(toPickupKm != null) stat(Icons.near_me_rounded, DistanceConverterHelper.getDistanceWithUnit(toPickupKm, asFixed: 1), 'to_pickup'.tr),
              if(toPickupKm != null && tripKm != null) VerticalDivider(width: 1, thickness: 1, color: t.tileBorder),
              if(tripKm != null) stat(Icons.route_rounded, DistanceConverterHelper.getDistanceWithUnit(tripKm, asFixed: 1), 'trip'.tr),
              if(total != null) VerticalDivider(width: 1, thickness: 1, color: t.tileBorder),
              if(total != null) stat(Icons.schedule_rounded, '${_minutes(total)} ${'min'.tr.toLowerCase()}', 'estimated_time'.tr),
            ])),
          ),
          const SizedBox(height: 16),
        ],

        /// who it is from
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Container(
            height: 46, width: 46, alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: t.tileBg, border: Border.all(color: t.tileBorder)),
            child: ClipRRect(borderRadius: BorderRadius.circular(13), child: CustomImageWidget(
              image: parcel ? '${o.parcelCategory != null ? o.parcelCategory!.imageFullUrl : ''}' : o.storeLogoFullUrl ?? '',
              height: parcel ? 28 : 44, width: parcel ? 28 : 44, fit: BoxFit.cover, cacheWidth: context.cacheSize(parcel ? 28 : 44),
            )),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, height: 1.2, color: t.text)),
            const SizedBox(height: 3),
            Text(
              [
                '#$orderId',
                if(time.isNotEmpty) time,
                if(!prescription || parcel) parcel ? 'parcel'.tr : '${o.detailsCount} ${(o.detailsCount ?? 0) > 1 ? 'items'.tr : 'item'.tr}',
              ].join('  ·  '),
              maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.3, color: t.textMuted),
            ),
          ])),
        ]),
        const SizedBox(height: 14),

        /// the trip
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: t.dark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAF9), borderRadius: BorderRadius.circular(16), border: Border.all(color: t.divider)),
          child: Column(children: [
            OrderRouteStop(label: 'pickup'.tr, address: pickupAddress, isLast: false),
            OrderRouteStop(label: 'deliver_to'.tr, address: dropAddress, isLast: true),
          ]),
        ),

        /// the items: the count is always there, the items themselves only when it is opened
        if(!hideItems && !prescription) ...[
          const SizedBox(height: 12),
          _ItemsCard(order: o, count: o.detailsCount ?? 0),
        ],

      ]),
    );
  }
}

/// The quiet "Ignore" button at the end of the page.
class _IgnoreButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _IgnoreButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius r = BorderRadius.circular(14);

    return Material(
      color: t.card, borderRadius: r,
      child: InkWell(
        onTap: onTap, borderRadius: r,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50), alignment: Alignment.center,
          decoration: BoxDecoration(borderRadius: r, border: Border.all(color: onTap == null ? t.divider : t.dangerBorder, width: 1.3)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label, maxLines: 1, style: robotoBold.copyWith(fontSize: 15, color: onTap == null ? t.textMuted : t.danger)),
            const SizedBox(width: 6),
            Icon(Icons.close_rounded, size: 18, color: onTap == null ? t.textMuted : t.danger),
          ]),
        ),
      ),
    );
  }
}

/// "Items  (3)  v": how many items there are is always shown; the items themselves (picture, name, quantity, price, choices and
/// add-ons) only when the card is opened.
class _ItemsCard extends StatefulWidget {
  final OrderModel order;
  final int count;
  const _ItemsCard({required this.order, required this.count});

  @override
  State<_ItemsCard> createState() => _ItemsCardState();
}

class _ItemsCardState extends State<_ItemsCard> {
  bool _open = false;

  /// "Size - Large", "Crust (Thin)" ... whatever was chosen for this item.
  static String _choices(OrderDetailsModel item) {
    final List<String> parts = [];
    if(item.variation != null && item.variation!.isNotEmpty) {
      final String type = item.variation!.first.type ?? '';
      if(type.isNotEmpty) {
        parts.add(type);
      }
    } else if(item.foodVariation != null) {
      for(final FoodVariation variation in item.foodVariation!) {
        final String values = (variation.variationValues ?? []).map((VariationValue value) => value.level ?? '').where((String level) => level.isNotEmpty).join(', ');
        parts.add('${variation.name ?? ''}${values.isEmpty ? '' : ' ($values)'}');
      }
    }
    for(final AddOn addOn in item.addOns ?? <AddOn>[]) {
      parts.add('${addOn.name ?? ''} (${addOn.quantity ?? 1})');
    }
    return parts.where((String part) => part.trim().isNotEmpty).join('  ·  ');
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<OrderController>(builder: (controller) {
      final List<OrderDetailsModel> items = (controller.orderDetailsModel ?? <OrderDetailsModel>[]).where((OrderDetailsModel item) => item.itemDetails != null).toList();
      final int count = widget.count > 0 ? widget.count : items.length;

      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.divider)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
              child: Row(children: [
                Container(
                  height: 38, width: 38,
                  decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
                  child: Icon(Icons.shopping_bag_outlined, size: 20, color: t.brandDark),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(
                  '${'items'.tr} ($count)', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 15.5, color: t.text),
                )),
                const SizedBox(width: 8),
                AnimatedRotation(turns: _open ? 0.5 : 0, duration: const Duration(milliseconds: 200), child: Icon(Icons.keyboard_arrow_down_rounded, size: 26, color: t.textMuted)),
              ]),
            ),
          ),

          AnimatedSize(
            duration: const Duration(milliseconds: 220), curve: Curves.easeOut, alignment: Alignment.topCenter,
            child: !_open ? const SizedBox(width: double.infinity) : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Divider(height: 1, color: t.divider),
              if(items.isEmpty) Padding(
                padding: const EdgeInsets.all(16),
                child: Center(child: SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: t.brand))),
              ) else for(int index = 0; index < items.length; index++) ...[
                if(index > 0) Divider(height: 1, color: t.divider),
                _itemRow(t, items[index]),
              ],
            ]),
          ),

        ]),
      );
    });
  }

  Widget _itemRow(ProfileTokens t, OrderDetailsModel item) {
    final int quantity = item.quantity ?? 1;
    final double price = item.price ?? 0;
    final String choices = _choices(item);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: CustomImageWidget(image: item.itemDetails?.imageFullUrl ?? '', height: 46, width: 46, fit: BoxFit.cover, cacheWidth: context.cacheSize(46)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.itemDetails?.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14.5, height: 1.25, color: t.text)),
          const SizedBox(height: 3),
          Text('$quantity x ${PriceConverterHelper.convertPrice(price)}', style: robotoMedium.copyWith(fontSize: 13, color: t.textMuted)),
          if(choices.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(choices, maxLines: 3, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.3, color: t.textMuted)),
          ],
        ])),
        const SizedBox(width: 10),
        Text(PriceConverterHelper.convertPrice(price * quantity), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 14.5, color: t.text)),
      ]),
    );
  }
}
