import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart_delivery/common/widgets/order_card_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/address/controllers/address_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_design_widgets.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/distance_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/image_cache_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/screens/order_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/screens/order_location_screen.dart';

/// A new order request as a compact card:
///
///   [logo]  Pizza Palace                        5 mins ago
///           [ 3 items ] [ COD ]
///   ------------------------------------------------------
///   o  Pickup        12 Main Street
///   :
///   P  Deliver to    45 Park Road
///   ------------------------------------------------------
///   ( 2.5 km away )  ( View on map )
///   Earning                                          Rs 60
///   [   Ignore   ] [   Accept   ]
class OrderRequestWidget extends StatelessWidget {
  final OrderModel orderModel;
  final int index;
  final bool fromDetailsPage;
  final Function onTap;
  const OrderRequestWidget({super.key, required this.orderModel, required this.index, required this.onTap, this.fromDetailsPage = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    bool isRideActive = AppConstants.appMode == AppMode.ride;
    final config = Get.find<SplashController>().configModel;
    bool showEarning = isRideActive ? (config?.showRiderEarning ?? false) : (config?.showDmEarning ?? false);

    bool parcel = orderModel.orderType == 'parcel';
    bool prescription = orderModel.prescriptionOrder ?? false;
    final OrderModuleKind kind = OrderModuleKind.of(orderModel.orderType, orderModel.moduleType, prescription: prescription);

    final bool cod = orderModel.paymentMethod == 'cash_on_delivery';
    final String paymentText = cod ? 'cod'.tr : orderModel.paymentMethod == 'wallet' ? 'wallet'.tr : 'digitally_paid'.tr;

    /// the card's own colours: a deep green header (the app's green, a little deeper in dark mode) with a small amber tag for cash
    final List<Color> headerColors = t.dark ? const [Color(0xFF0E3B23), Color(0xFF1B6B3C)] : const [Color(0xFF135B33), Color(0xFF2A9849)];
    final Color headerSoft = Colors.white.withValues(alpha: 0.85);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.dark ? t.brand.withValues(alpha: 0.45) : t.tileBorder, width: 1.4),
        boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x2E1F7A45), blurRadius: 18, offset: Offset(0, 7))],
      ),
      child: GetBuilder<OrderController>(builder: (orderController) {
        double distance = Get.find<AddressController>().getRestaurantDistance(
          LatLng(double.parse(parcel ? orderModel.deliveryAddress?.latitude ?? '0' : orderModel.storeLat ?? '0'), double.parse(parcel ? orderModel.deliveryAddress?.longitude ?? '0' : orderModel.storeLng ?? '0')),
        );
        final bool showEarningNow = showEarning && Get.find<ProfileController>().profileModel != null
            && Get.find<ProfileController>().profileModel!.earnings == 1;

        /// the shop address, or for a parcel the address it is collected from
        final String pickupAddress = parcel ? orderModel.deliveryAddress?.address ?? '' : orderModel.storeAddress ?? '';
        final String dropAddress = parcel ? orderModel.receiverDetails?.address ?? '' : orderModel.deliveryAddress?.address ?? '';

        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

          /// the coloured top: who it is from, what it is, how it is paid and how long ago it came
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: headerColors)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

              Container(
                height: 52, width: 52, alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15), color: Colors.white,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 2),
                ),
                child: ClipRRect(borderRadius: BorderRadius.circular(13), child: CustomImageWidget(
                  image: parcel ? '${orderModel.parcelCategory != null ? orderModel.parcelCategory!.imageFullUrl : ''}' : orderModel.storeLogoFullUrl ?? '',
                  height: parcel ? 32 : 48, width: parcel ? 32 : 48, fit: BoxFit.cover, cacheWidth: context.cacheSize(parcel ? 32 : 48),
                )),
              ),
              const SizedBox(width: 12),

              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                Text(
                  parcel ? orderModel.parcelCategory != null ? orderModel.parcelCategory!.name ?? ''
                    : '' : orderModel.storeName ?? 'no_store_data_found'.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 17, height: 1.2, color: Colors.white),
                ),
                const SizedBox(height: 4),

                Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.schedule_rounded, size: 14, color: headerSoft),
                  const SizedBox(width: 4),
                  Flexible(child: Text(
                    DateConverterHelper.beforeTimeFormat(orderModel.createdAt!), maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(color: headerSoft, fontSize: 12.5, height: 1.25),
                  )),
                ]),
                const SizedBox(height: 8),

                Wrap(spacing: 6, runSpacing: 6, children: [
                  /// what kind of order it is: food, grocery, pharmacy, e-commerce or parcel
                  _HeaderPill(label: kind.label, icon: kind.icon, filled: false),
                  if(!prescription || parcel) _HeaderPill(
                    label: parcel ? 'parcel'.tr : '${orderModel.detailsCount} ${orderModel.detailsCount! > 1 ? 'items'.tr : 'item'.tr}',
                    filled: false,
                  ),
                  _HeaderPill(label: paymentText, filled: true, cash: cod),
                ]),

              ])),
            ]),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            /// the trip: where to pick it up and where to take it
            Container(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              decoration: BoxDecoration(
                color: OrderCardColors.of(context).header, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.divider),
              ),
              child: Column(children: [
                OrderRouteStop(label: 'pickup'.tr, address: pickupAddress, isLast: false),
                OrderRouteStop(label: 'deliver_to'.tr, address: dropAddress, isLast: true),
              ]),
            ),
            const SizedBox(height: 12),

            /// how far the pick-up is from the delivery man, and the map
            Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              if(orderModel.deliveryAddress != null) OrderFactPill(
                icon: Icons.near_me_rounded, text: DistanceConverterHelper.getDistanceAwayFromYou(distance),
              ),

              Material(
                color: t.card, borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => Get.to(()=> OrderLocationScreen(orderModel: orderModel, orderController: orderController, index: index, onTap: onTap,)),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: t.neutralTileBorder)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.map_outlined, size: 17, color: t.brandDark),
                      const SizedBox(width: 7),
                      Flexible(child: Text('view_on_map'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 13, color: t.brandDark))),
                    ]),
                  ),
                ),
              ),
            ]),

            /// what the delivery man earns for it: label on the left, the amount at the right edge
            if(showEarningNow) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.tileBorder)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Icon(Icons.payments_outlined, size: 22, color: t.brandDark),
                  const SizedBox(width: 10),
                  Expanded(child: Text('earning'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 15, color: t.brandDark))),
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 150),
                    child: FittedBox(
                      fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        PriceConverterHelper.convertPrice(orderModel.originalDeliveryCharge! + orderModel.dmTips!), maxLines: 1, textDirection: TextDirection.ltr,
                        style: robotoBold.copyWith(fontSize: 22, height: 1.1, color: t.brandDark),
                      ),
                    ),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 14),

            OrderDecisionButtons(
              onIgnore: () => Get.dialog(ConfirmationDialogWidget(
                icon: Images.warning, title: 'are_you_sure_to_ignore'.tr,
                description: parcel ? 'you_want_to_ignore_this_delivery'.tr : 'you_want_to_ignore_this_order'.tr,
                onYesPressed: ()  {
                  Get.back();
                  orderController.ignoreOrder(index);
                },
              ), barrierDismissible: false),
              onAccept: () => Get.dialog(ConfirmationDialogWidget(
                icon: Images.warning, title: 'are_you_sure_to_accept'.tr,
                description: parcel ? 'you_want_to_accept_this_delivery'.tr : 'you_want_to_accept_this_order'.tr,
                onYesPressed: () {
                  orderController.acceptOrder(orderModel.id, index, orderModel).then((isSuccess) {
                    if(isSuccess) {
                      onTap();
                      orderModel.orderStatus = (orderModel.orderStatus == 'pending' || orderModel.orderStatus == 'confirmed') ? 'accepted' : orderModel.orderStatus;
                      Get.toNamed(
                        RouteHelper.getOrderDetailsRoute(orderModel.id),
                        arguments: OrderDetailsScreen(
                          orderId: orderModel.id, isRunningOrder: true, orderIndex: orderController.currentOrderList!.length-1,
                        ),
                      );
                    }else {
                      Get.find<OrderController>().getLatestOrders();
                    }
                  });
                },
              ), barrierDismissible: false),
            ),

            ]),
          ),

        ]);
      }),
    );
  }
}

/// A small pill on the green header: a soft white outline ([filled] false), or solid ([filled] true) - amber when it is cash to
/// collect ([cash]), white otherwise.
class _HeaderPill extends StatelessWidget {
  final String label;
  final bool filled;
  final bool cash;
  final IconData? icon;
  const _HeaderPill({required this.label, required this.filled, this.cash = false, this.icon});

  @override
  Widget build(BuildContext context) {
    final Color background = !filled ? Colors.white.withValues(alpha: 0.16) : cash ? const Color(0xFFFFD66B) : Colors.white;
    final Color foreground = !filled ? Colors.white : cash ? const Color(0xFF5A3A00) : const Color(0xFF135B33);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: background, borderRadius: BorderRadius.circular(20),
        border: filled ? null : Border.all(color: Colors.white.withValues(alpha: 0.45)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if(icon != null) ...[Icon(icon, size: 14, color: foreground), const SizedBox(width: 5)],
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 12.5, color: foreground))),
      ]),
    );
  }
}

/// One stop of the trip: a dot (or a pin for the last one) on a dashed line, the stop's name in small letters and its address under it.
class OrderRouteStop extends StatelessWidget {
  final String label;
  final String address;
  final bool isLast;
  const OrderRouteStop({super.key, required this.label, required this.address, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        SizedBox(width: 24, child: Column(children: [
          isLast
              ? Icon(Icons.location_on_rounded, size: 22, color: t.brand)
              : Padding(
                  padding: const EdgeInsets.only(top: 3, bottom: 3),
                  child: Container(
                    height: 16, width: 16,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: t.card, border: Border.all(color: t.brand, width: 4)),
                  ),
                ),
          if(!isLast) Expanded(child: SizedBox(width: 2, child: CustomPaint(painter: _DashedLinePainter(color: t.neutralTileBorder)))),
        ])),
        const SizedBox(width: 10),

        Expanded(child: Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 12.5, height: 1.25, color: t.textMuted)),
            const SizedBox(height: 2),
            Text(
              address.isEmpty ? '-' : address, maxLines: 3, overflow: TextOverflow.ellipsis,
              style: robotoMedium.copyWith(fontSize: 14, height: 1.3, color: t.text),
            ),
          ]),
        )),

      ]),
    );
  }
}

/// A thin dashed vertical line that fills the height it is given.
class _DashedLinePainter extends CustomPainter {
  final Color color;
  const _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color..strokeWidth = 2..strokeCap = StrokeCap.round;
    const double dash = 4;
    const double gap = 4;
    double y = 2;
    while(y < size.height) {
      canvas.drawLine(Offset(size.width / 2, y), Offset(size.width / 2, (y + dash).clamp(0, size.height)), paint);
      y += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) => oldDelegate.color != color;
}
