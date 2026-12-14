import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/order_card_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/screens/order_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// The order card of the Home page (the active order). The icon beside the place - and the small pill under it - tell what kind of
/// order it is: food, grocery, pharmacy, e-commerce or parcel.
///
///   +-----------------------------------------------------+
///   | Parcel #100154 (3 items)               ( Accepted ) |   status-coloured header
///   | 27 Nov 2026  8:28 AM                                |
///   +-----------------------------------------------------+
///   | [store]  Pizza Palace                               |
///   |          12 Main Street, Springfield                |
///   | [ Paid ] [ Cash on delivery ]                       |
///   | [   Details   ] [  > Direction  ]                   |
///   +-----------------------------------------------------+
class OrderWidget extends StatelessWidget {
  final OrderModel orderModel;
  final bool isRunningOrder;
  final int orderIndex;
  final double cardWidth;
  const OrderWidget({super.key, required this.orderModel, required this.isRunningOrder, required this.orderIndex, required this.cardWidth});

  void _openDetails() {
    Get.toNamed(
      RouteHelper.getOrderDetailsRoute(orderModel.id),
      arguments: OrderDetailsScreen(orderId: orderModel.id, isRunningOrder: isRunningOrder, orderIndex: orderIndex),
    );
  }

  Future<void> _openDirections() async {
    final bool parcel = orderModel.orderType == 'parcel';
    String url;
    if(parcel && (orderModel.orderStatus == 'picked_up')) {
      url = 'https://www.google.com/maps/dir/?api=1&destination=${orderModel.receiverDetails!.latitude}'
          ',${orderModel.receiverDetails!.longitude}&mode=d';
    }else if(parcel) {
      url = 'https://www.google.com/maps/dir/?api=1&destination=${orderModel.deliveryAddress!.latitude}'
          ',${orderModel.deliveryAddress!.longitude}&mode=d';
    }else if(orderModel.orderStatus == 'picked_up') {
      url = 'https://www.google.com/maps/dir/?api=1&destination=${orderModel.deliveryAddress!.latitude}'
          ',${orderModel.deliveryAddress!.longitude}&mode=d';
    }else {
      url = 'https://www.google.com/maps/dir/?api=1&destination=${orderModel.storeLat ?? '0'}'
          ',${orderModel.storeLng ?? '0'}&mode=d';
    }
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url, mode: LaunchMode.externalApplication);
    } else {
      showCustomSnackBar('${'could_not_launch'.tr} $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final OrderStatusStyle style = OrderStatusStyle.of(orderModel.orderStatus, dark: t.dark);
    final bool parcel = orderModel.orderType == 'parcel';
    final bool prescription = (orderModel.prescriptionOrder ?? false);
    final bool paid = orderModel.paymentStatus == 'paid';
    final OrderModuleKind kind = OrderModuleKind.of(orderModel.orderType, orderModel.moduleType, prescription: prescription);
    final String title = '${parcel ? 'parcel'.tr : 'order'.tr} #${orderModel.id}'
        '${parcel || prescription ? '' : '  (${orderModel.detailsCount} ${(orderModel.detailsCount ?? 0) > 1 ? 'items'.tr : 'item'.tr})'}';

    /// what the first stop is called, and where it is
    final String placeName = parcel ? 'customer_location'.tr : (orderModel.storeName ?? 'store_not_found'.tr);
    final String placeAddress = (parcel && orderModel.orderStatus != 'picked_up')
        ? orderModel.deliveryAddress!.address.toString()
        : (parcel && orderModel.orderStatus == 'picked_up')
            ? orderModel.receiverDetails!.address.toString()
            : orderModel.storeAddress ?? 'address_not_found'.tr;

    return Container(
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.cardBorder),
        boxShadow: OrderUi.cardShadow(t),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: _openDetails,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            /// number, status and the day it was placed
            OrderCardHeader(
              title: title, status: orderModel.orderStatus, subtitle: OrderUi.dateText(orderModel.createdAt),
              curved: true, titleIcon: Icons.timer_outlined, subtitleIcon: Icons.schedule_rounded,
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                /// where to go: the place and its address
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  OrderIconTile(icon: kind.icon, tone: style, size: 46),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(placeName, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14.5, height: 1.25, color: t.text)),
                    const SizedBox(height: 3),
                    Row(children: [
                      Icon(Icons.location_on_outlined, size: 15, color: t.textMuted),
                      const SizedBox(width: 3),
                      Expanded(child: Text(placeAddress, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13, height: 1.3, color: t.textMuted))),
                    ]),
                  ])),
                  const SizedBox(width: 10),

                  /// the order's kind as a round badge on the right (food, grocery, pharmacy, e-commerce, parcel)
                  _KindBadge(icon: kind.icon, style: style, dark: t.dark, imageUrl: parcel ? orderModel.parcelCategory?.imageFullUrl : orderModel.storeLogoFullUrl),
                ]),
                const SizedBox(height: 12),

                /// paid or not, and how
                Wrap(spacing: 6, runSpacing: 6, children: [
                  OrderKindPill(kind: kind),
                  FlowPill(label: paid ? 'paid'.tr : 'unpaid'.tr, tone: paid ? FlowTone.green : FlowTone.red),
                  FlowPill(label: OrderUi.paymentText(orderModel.paymentMethod), tone: FlowTone.neutral),
                ]),
                const SizedBox(height: 14),

                Row(children: [
                  Expanded(child: OrderActionButton(label: 'details'.tr, onTap: _openDetails)),
                  const SizedBox(width: 10),
                  Expanded(child: OrderActionButton(icon: Icons.directions_rounded, label: 'direction'.tr, onTap: _openDirections, style: style)),
                ]),

              ]),
            ),

          ]),
        ),
      ),
    );
  }
}

/// The round picture on the right of the card: the store's own logo (for a parcel, the parcel category's picture) in a ring of the
/// order's colour, with the small kind icon on its corner. Without a picture it is the kind icon on a soft round badge.
class _KindBadge extends StatelessWidget {
  final IconData icon;
  final OrderStatusStyle style;
  final bool dark;
  final String? imageUrl;
  const _KindBadge({required this.icon, required this.style, required this.dark, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final bool hasImage = imageUrl != null && imageUrl!.isNotEmpty;
    final Color ring = style.from.withValues(alpha: dark ? 0.7 : 0.55);

    return SizedBox(
      height: 68, width: 68,
      child: Stack(clipBehavior: Clip.none, children: [

        Container(
          height: 68, width: 68, alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle, color: Colors.white,
            gradient: hasImage ? null : RadialGradient(colors: [style.from.withValues(alpha: dark ? 0.34 : 0.22), style.to.withValues(alpha: dark ? 0.12 : 0.06)]),
            border: Border.all(color: ring, width: 2),
          ),
          child: hasImage
              ? ClipOval(child: CustomImageWidget(image: imageUrl!, height: 64, width: 64, fit: BoxFit.cover, cacheWidth: 160))
              : Icon(icon, size: 32, color: dark ? Color.lerp(style.from, Colors.white, 0.35) : style.to),
        ),

        if(hasImage) Positioned(
          right: -2, bottom: -2,
          child: Container(
            height: 26, width: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2),
              gradient: LinearGradient(colors: [style.from, style.to], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Icon(icon, size: 14, color: Colors.white),
          ),
        ),

      ]),
    );
  }
}
