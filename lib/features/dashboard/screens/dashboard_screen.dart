import 'dart:async';
import 'dart:io';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/disbursement/helper/disbursement_helper.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/ride_module/ride_order/controllers/ride_controller.dart';
import 'package:sixam_mart_delivery/features/ride_module/ride_order/screens/pending_ride_list_screen.dart';
import 'package:sixam_mart_delivery/features/ride_module/ride_order/screens/ride_order_screen.dart';
import 'package:sixam_mart_delivery/helper/notification_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/main.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_alert_dialog_widget.dart';
import 'package:sixam_mart_delivery/features/dashboard/widgets/bottom_nav_item_widget.dart';
import 'package:sixam_mart_delivery/features/dashboard/widgets/new_request_dialog_widget.dart';
import 'package:sixam_mart_delivery/features/home/screens/home_screen.dart';
import 'package:sixam_mart_delivery/features/profile/screens/profile_screen.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/screens/order_request_screen.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/screens/order_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

class DashboardScreen extends StatefulWidget {
  final int pageIndex;
  final bool fromOrderDetails;
  const DashboardScreen({super.key, required this.pageIndex, this.fromOrderDetails = false});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  PageController? _pageController;
  int _pageIndex = 0;
  late List<Widget> _screens;
  final _channel = const MethodChannel('com.sixamtech/app_retain');
  late StreamSubscription _stream;
  DisbursementHelper disbursementHelper = DisbursementHelper();
  bool _canExit = false;
  bool isRideActive = AppConstants.appMode == AppMode.ride;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();

    /// A request that arrives while the app is in the background only rings the alarm. When the delivery man opens the app (by the
    /// notification or by hand) - or when it starts - a recent waiting request is put on the full page.
    _lifecycleListener = AppLifecycleListener(onResume: _showWaitingOrder);
    Future.delayed(const Duration(milliseconds: 1500), _showWaitingOrder);

    /// If this phone has the alert sound switched off, say so once and offer the shortcut to turn it on.
    Future.delayed(const Duration(seconds: 3), () => NotificationHelper.askToTurnOnAlertSound(flutterLocalNotificationsPlugin));

    if (!Get.isRegistered<OrderController>()) {
      Get.lazyPut(() => OrderController(orderServiceInterface: Get.find()));
    }

    _pageIndex = widget.pageIndex;
    _pageController = PageController(initialPage: widget.pageIndex);

    _screens = [
      HomeScreen(onNavigateToOrders: () => _setPage(2)),
      isRideActive
          ? RideRequestScreen(onTap: () => _setPage(0))
          : OrderRequestScreen(onTap: () => _setPage(0)),
      isRideActive
          ? RideOrderScreen()
          : const OrderScreen(),
      const ProfileScreen(),
    ];

    showDisbursementWarningMessage();
    if(AppConstants.appMode == AppMode.ride) {
      Get.find<RideController>().getPendingRideRequestList(1, limit: 20);
    } else {
      Get.find<OrderController>().getLatestOrders();
    }
    
    _stream = FirebaseMessaging.onMessage.listen((RemoteMessage message) {

      String? type = message.data['body_loc_key'] ?? message.data['type'];
      String? orderID = message.data['title_loc_key'] ?? message.data['order_id'];
      bool isParcel = (message.data['order_type'] == 'parcel_order');
      bool isPrescription = (message.data['order_type'] == 'prescription');
      if(type != 'assign' && type != 'new_order' && type != 'message' && type != 'order_request' && type != 'order_status' && type != 'maintenance') {
        NotificationHelper.showNotification(message, flutterLocalNotificationsPlugin);
      }
      if(type == 'new_order' || type == 'order_request') {
        Get.find<OrderController>().getRunningOrders(Get.find<OrderController>().offset, status: 'all');
        Get.find<OrderController>().getOrderCount(Get.find<OrderController>().orderType);
        Get.find<OrderController>().getLatestOrders();
        NewRequestDialogWidget.show(
          orderId: int.parse(message.data['order_id'].toString()), isRequest: true, hideItemCount: isParcel || isPrescription,
          onAccepted: () => _setPage(0),
        );
      }else if(type == 'assign' && orderID != null && orderID.isNotEmpty) {
        Get.find<OrderController>().getRunningOrders(Get.find<OrderController>().offset, status: 'all');
        Get.find<OrderController>().getOrderCount(Get.find<OrderController>().orderType);
        Get.find<OrderController>().getLatestOrders();
        NewRequestDialogWidget.show(orderId: int.parse(message.data['order_id'].toString()), isRequest: false, hideItemCount: isParcel || isPrescription);
      }else if(type == 'block') {
        Get.find<AuthController>().clearSharedData();
        Get.find<ProfileController>().stopLocationRecord();
        Get.offAllNamed(RouteHelper.getSignInRoute());
      }
    });

  }

  void _showWaitingOrder() {
    if(mounted) {
      NewRequestDialogWidget.showWaitingOrder(onAccepted: () => _setPage(0));
    }
  }

  Future<void> showDisbursementWarningMessage() async{
    if(!widget.fromOrderDetails){
      disbursementHelper.enableDisbursementWarningMessage(true);
    }
  }

  void _navigateRequestPage() {
    if(isDeliveryManActive()){
      _setPage(1);
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _stream.cancel();
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async{
        if(_pageIndex != 0) {
          _setPage(0);
        }else {
          if(_canExit) {
            if (GetPlatform.isAndroid) {
              if (Get.find<ProfileController>().profileModel!.active == 1) {
                _channel.invokeMethod('sendToBackground');
              }
              SystemNavigator.pop();
            } else if (GetPlatform.isIOS) {
              exit(0);
            }
          }
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('back_press_again_to_exit'.tr, style: robotoMedium.copyWith(color: Colors.white)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF1F7A45),
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ));
          _canExit = true;

          Timer(const Duration(seconds: 2), () {
            _canExit = false;
          });
        }
      },
      child: Scaffold(
        bottomNavigationBar: GetPlatform.isDesktop ? const SizedBox() : Container(
          height: 72 + MediaQuery.of(context).padding.bottom,
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            border: Get.isDarkMode ? Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))) : null,
            boxShadow: Get.isDarkMode ? null : const [BoxShadow(color: Color(0x14101814), blurRadius: 12, offset: Offset(0, -4))],
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Row(children: [
                BottomNavItemWidget(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'home'.tr, isSelected: _pageIndex == 0, onTap: () => _setPage(0)),
                BottomNavItemWidget(icon: Icons.two_wheeler_outlined, activeIcon: Icons.two_wheeler_rounded, label: 'request'.tr, isSelected: _pageIndex == 1, pageIndex: 1, onTap: () {
                  _navigateRequestPage();
                }),
                BottomNavItemWidget(icon: isRideActive ? Icons.history_rounded : Icons.receipt_long_outlined, activeIcon: isRideActive ? Icons.history_rounded : Icons.receipt_long_rounded, label: isRideActive ? "history".tr : 'orders'.tr, isSelected: _pageIndex == 2, onTap: () => _setPage(2)),
                BottomNavItemWidget(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'profile'.tr, isSelected: _pageIndex == 3, onTap: () => _setPage(3)),
              ]),
            ),
          ),
        ),
        body: PageView.builder(
          controller: _pageController,
          itemCount: _screens.length,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return _screens[index];
          },
        ),
      ),
    );
  }

  void _setPage(int pageIndex) {
    setState(() {
      _pageController!.jumpToPage(pageIndex);
      _pageIndex = pageIndex;
    });
  }
}

bool isDeliveryManActive({bool showPopUp = true}){
  if(Get.find<ProfileController>().profileModel != null && Get.find<ProfileController>().profileModel!.active == 1
      && Get.find<OrderController>().currentOrderList != null && Get.find<OrderController>().currentOrderList!.isEmpty) {
    return true;
  }else {
    if(Get.find<ProfileController>().profileModel == null || Get.find<ProfileController>().profileModel!.active == 0) {
      if(showPopUp){
        WidgetsBinding.instance.addPostFrameCallback((_){
          Get.dialog(CustomAlertDialogWidget(description: 'you_are_offline_now'.tr, onOkPressed: () => Get.back()));
        });
      }
      return false;
    }else {
      return true;
    }
  }
}