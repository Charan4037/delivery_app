import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// One stretch of the trip drawn on the map: its points along the road, and the two colours it fades between.
class RouteLeg {
  final String id;
  final List<LatLng> points;
  final Color from;
  final Color to;
  const RouteLeg({required this.id, required this.points, required this.from, required this.to});
}

/// Draws the delivery trip on a Google map as two roads that grow along the way, one after the other:
///
///   1. you -> the pick-up (the shop, or the sender of a parcel)   orange fading to amber
///   2. the pick-up -> the customer (or the receiver of a parcel)  deep green fading to light green
///
/// Each road is cut into small pieces whose colours step along a gradient (the map plugin has no gradient lines), over a white
/// outline so it reads on any map colour. Give it the map's `polylines` and rebuild when [onChanged] fires.
class OrderRouteAnimator {
  final TickerProvider vsync;
  final VoidCallback onChanged;

  /// Called when the drawing starts a new road, with the area the map should show: the whole trip while the first road grows, then -
  /// when the second road is much shorter than the first - just that road, so it can be seen.
  final void Function(LatLngBounds bounds)? onFocus;
  late final AnimationController _controller;
  int _focusLeg = -1;
  bool _disposed = false;

  List<RouteLeg> _legs = const [];
  Set<Polyline> polylines = <Polyline>{};

  /// How many pieces a road is cut into (more = a smoother colour fade).
  static const int _pieces = 18;

  /// A very long road (hundreds of km) can have thousands of points; thinning it keeps the map light and the drawing smooth.
  static const int _maxPoints = 1600;
  static const Color pickupFrom = Color(0xFFE8590C);
  static const Color pickupTo = Color(0xFFFFB627);
  static const Color deliverFrom = Color(0xFF0B6B3A);
  static const Color deliverTo = Color(0xFF3DDC84);

  OrderRouteAnimator({required this.vsync, required this.onChanged, this.onFocus}) {
    _controller = AnimationController(vsync: vsync, duration: const Duration(milliseconds: 3200))..addListener(_update);
  }

  bool get hasRoute => _legs.isNotEmpty;

  /// All the points of the route (to zoom the camera so the whole trip fits).
  LatLngBounds? get bounds => _boundsOf([for(final RouteLeg leg in _legs) ...leg.points]);

  static LatLngBounds? _boundsOf(List<LatLng> all) {
    if(all.length < 2) {
      return null;
    }
    double south = all.first.latitude, north = all.first.latitude, west = all.first.longitude, east = all.first.longitude;
    for(final LatLng p in all) {
      south = min(south, p.latitude);
      north = max(north, p.latitude);
      west = min(west, p.longitude);
      east = max(east, p.longitude);
    }
    return LatLngBounds(southwest: LatLng(south, west), northeast: LatLng(north, east));
  }

  static double _span(LatLngBounds b) => max((b.northeast.latitude - b.southwest.latitude).abs(), (b.northeast.longitude - b.southwest.longitude).abs());

  /// The length of a road in km (summed along its points), or null while it is not known. [id] is 'pickup' (you -> the pick-up)
  /// or 'deliver' (the pick-up -> the customer).
  double? kmOf(String id) {
    for(final RouteLeg leg in _legs) {
      if(leg.id == id) {
        double meters = 0;
        for(int i = 1; i < leg.points.length; i++) {
          meters += _haversine(leg.points[i - 1], leg.points[i]);
        }
        return meters / 1000;
      }
    }
    return null;
  }

  static double _haversine(LatLng a, LatLng b) {
    const double earth = 6371000;
    final double dLat = (b.latitude - a.latitude) * pi / 180;
    final double dLng = (b.longitude - a.longitude) * pi / 180;
    final double h = pow(sin(dLat / 2), 2) + cos(a.latitude * pi / 180) * cos(b.latitude * pi / 180) * pow(sin(dLng / 2), 2);
    return 2 * earth * asin(sqrt(h));
  }

  /// Finds the pick-up and drop-off of [order], asks the server for the roads and starts drawing them.
  Future<void> loadFor({required OrderModel order, required bool parcel, required OrderController orderController, LatLng? fallbackMe}) async {
    LatLng? point(String? lat, String? lng) {
      final double? la = double.tryParse(lat ?? ''), ln = double.tryParse(lng ?? '');
      return (la == null || ln == null || (la == 0 && ln == 0)) ? null : LatLng(la, ln);
    }

    /// a normal order is picked up at the shop and brought to the customer; a parcel is collected from the sender (the
    /// "delivery address") and brought to the receiver
    final LatLng? pickup = parcel ? point(order.deliveryAddress?.latitude, order.deliveryAddress?.longitude) : point(order.storeLat, order.storeLng);
    final LatLng? drop = parcel ? point(order.receiverDetails?.latitude, order.receiverDetails?.longitude) : point(order.deliveryAddress?.latitude, order.deliveryAddress?.longitude);
    final double? meLat = Get.find<ProfileController>().recordLocationBody?.latitude;
    final double? meLng = Get.find<ProfileController>().recordLocationBody?.longitude;
    final LatLng? me = point(meLat?.toString(), meLng?.toString()) ?? fallbackMe;

    final List<Future<List<LatLng>>> jobs = [];
    final List<RouteLeg Function(List<LatLng>)> makers = [];
    if(me != null && pickup != null) {
      jobs.add(_road(orderController, me, pickup));
      makers.add((pts) => RouteLeg(id: 'pickup', points: pts, from: pickupFrom, to: pickupTo));
    }
    if(pickup != null && drop != null) {
      jobs.add(_road(orderController, pickup, drop));
      makers.add((pts) => RouteLeg(id: 'deliver', points: pts, from: deliverFrom, to: deliverTo));
    }
    if(jobs.isEmpty) {
      return;
    }

    final List<List<LatLng>> roads = await Future.wait(jobs);
    _legs = [for(int i = 0; i < roads.length; i++) makers[i](roads[i])];
    replay();
  }

  /// The road between two places from the server; a straight line (smoothed into steps) if the server cannot give one.
  Future<List<LatLng>> _road(OrderController orderController, LatLng from, LatLng to) async {
    List<LatLng> points = [];
    try {
      points = await orderController.getRoutePoints(from, to);
    } catch (_) {}
    if(points.length >= 2) {
      return _thin(points);
    }
    const int steps = 48;
    return [
      for(int i = 0; i <= steps; i++)
        LatLng(from.latitude + (to.latitude - from.latitude) * i / steps, from.longitude + (to.longitude - from.longitude) * i / steps),
    ];
  }

  /// Keeps every n-th point (always the first and the last) when a road has more than [_maxPoints] points.
  static List<LatLng> _thin(List<LatLng> points) {
    if(points.length <= _maxPoints) {
      return points;
    }
    final int stride = (points.length / _maxPoints).ceil();
    final List<LatLng> out = [for(int i = 0; i < points.length; i += stride) points[i]];
    if(out.last != points.last) {
      out.add(points.last);
    }
    return out;
  }

  /// Starts again from nothing: the first road grows, then the second one.
  void replay() {
    if(_disposed || _legs.isEmpty) {
      return;
    }
    _controller.duration = Duration(milliseconds: 1900 * _legs.length);
    _focusLeg = -1;
    _controller.forward(from: 0);
  }

  DateTime _lastUpdate = DateTime.fromMillisecondsSinceEpoch(0);

  void _update() {
    if(_disposed) {
      return;
    }
    /// the map is a native view: updating it 60 times a second is wasted work, 25 looks just as smooth
    final DateTime now = DateTime.now();
    if(_controller.value < 1 && now.difference(_lastUpdate).inMilliseconds < 40) {
      return;
    }
    _lastUpdate = now;

    final Set<Polyline> out = <Polyline>{};
    final double total = _controller.value * _legs.length;
    final int current = min(total.floor(), _legs.length - 1);
    if(current != _focusLeg) {
      _focusLeg = current;
      _focus(current);
    }
    for(int i = 0; i < _legs.length; i++) {
      final double local = (total - i).clamp(0.0, 1.0);
      if(local <= 0) {
        break;
      }
      _addLeg(out, _legs[i], Curves.easeInOut.transform(local));
    }
    polylines = out;
    onChanged();
  }

  /// Tells the map what to show while road [index] is drawn.
  void _focus(int index) {
    final LatLngBounds? all = bounds;
    if(onFocus == null || all == null) {
      return;
    }
    LatLngBounds target = all;
    if(index > 0) {
      final LatLngBounds? leg = _boundsOf(_legs[index].points);
      if(leg != null && _span(leg) < _span(all) * 0.3) {
        target = leg;
      }
    }
    onFocus!(target);
  }

  void _addLeg(Set<Polyline> out, RouteLeg leg, double progress) {
    final List<LatLng> pts = leg.points;
    final int count = pts.length;
    if(count < 2) {
      return;
    }
    final int shown = (progress * (count - 1)).round().clamp(1, count - 1);   // index of the last point drawn
    final int pieces = min(_pieces, count - 1);
    final double step = (count - 1) / pieces;

    for(int i = 0; i < pieces; i++) {
      final int start = (i * step).floor();
      if(start >= shown) {
        break;
      }
      final int end = min(((i + 1) * step).ceil(), shown);
      final List<LatLng> part = pts.sublist(start, end + 1);
      final Color color = Color.lerp(leg.from, leg.to, pieces == 1 ? 0 : i / (pieces - 1))!;

      out.add(Polyline(
        polylineId: PolylineId('o_${leg.id}_$i'), points: part, color: Colors.white, width: 11, zIndex: 1,
        startCap: Cap.roundCap, endCap: Cap.roundCap, jointType: JointType.round,
      ));
      out.add(Polyline(
        polylineId: PolylineId('l_${leg.id}_$i'), points: part, color: color, width: 7, zIndex: 2,
        startCap: Cap.roundCap, endCap: Cap.roundCap, jointType: JointType.round,
      ));
    }
  }

  void dispose() {
    _disposed = true;
    _controller.dispose();
  }
}

/// The small key on the map that says what the two roads are: orange = to the pick-up, green = to the customer.
class OrderRouteLegend extends StatelessWidget {
  final String pickupLabel;
  final String dropLabel;
  const OrderRouteLegend({super.key, required this.pickupLabel, required this.dropLabel});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    Widget item(Color a, Color b, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        height: 6, width: 22,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(3), gradient: LinearGradient(colors: [a, b])),
      ),
      const SizedBox(width: 7),
      Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 12.5, color: t.text))),
    ]);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.cardBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: t.dark ? 0.4 : 0.12), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        item(OrderRouteAnimator.pickupFrom, OrderRouteAnimator.pickupTo, pickupLabel),
        const SizedBox(height: 7),
        item(OrderRouteAnimator.deliverFrom, OrderRouteAnimator.deliverTo, dropLabel),
      ]),
    );
  }
}

/// The round button on the map that draws the route again.
class OrderRouteReplayButton extends StatelessWidget {
  final VoidCallback onTap;
  const OrderRouteReplayButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Material(
      color: t.card, shape: const CircleBorder(), elevation: 3, shadowColor: Colors.black.withValues(alpha: 0.3),
      child: InkWell(
        onTap: onTap, customBorder: const CircleBorder(),
        child: Container(
          height: 44, width: 44,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.cardBorder)),
          child: Icon(Icons.replay_rounded, size: 22, color: t.brandDark),
        ),
      ),
    );
  }
}
