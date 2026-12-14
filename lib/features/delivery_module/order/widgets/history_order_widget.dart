import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/order_card_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_design_widgets.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/screens/order_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// One order of the Running orders / My orders lists, as a card:
///
///   +-----------------------------------------------+
///   | Order #100154                     ( Delivered )|   status-coloured header
///   | 27 Nov 2026  8:28 AM                           |
///   +-----------------------------------------------+
///   | [store]  Pizza Palace                       >  |
///   |          [ 3 items ] [ Food ]                  |
///   +-----------------------------------------------+
class HistoryOrderWidget extends StatelessWidget {
  final OrderModel orderModel;
  final bool isRunning;
  final int index;
  const HistoryOrderWidget({super.key, required this.orderModel, required this.isRunning, required this.index});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final OrderStatusStyle style = OrderStatusStyle.of(orderModel.orderStatus, dark: t.dark);
    final bool parcel = orderModel.orderType == 'parcel';
    final int itemCount = orderModel.detailsCount ?? 0;
    final OrderModuleKind kind = OrderModuleKind.of(orderModel.orderType, orderModel.moduleType, prescription: orderModel.prescriptionOrder ?? false);
    final String placeName = parcel
        ? (orderModel.parcelCategory?.name ?? 'no_parcel_category_data_found'.tr)
        : (orderModel.storeName ?? 'no_store_data_found'.tr);
    final IconData placeIcon = parcel && orderModel.parcelCategory?.name == 'Gifts' ? Icons.card_giftcard_rounded : kind.icon;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.cardBorder),
        boxShadow: OrderUi.cardShadow(t),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => OrderDetailsScreen(orderId: orderModel.id, isRunningOrder: isRunning, orderIndex: index))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            /// number, status and the day it was placed
            OrderCardHeader(
              title: '${parcel ? 'parcel'.tr : 'order'.tr} #${orderModel.id}',
              status: orderModel.orderStatus,
              subtitle: OrderUi.dateText(orderModel.createdAt),
            ),

            /// where it comes from, how many items, which module
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                OrderIconTile(icon: placeIcon, tone: style, size: 42),
                const SizedBox(width: 12),

                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(placeName, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14.5, height: 1.25, color: t.text)),
                  ...[
                    const SizedBox(height: 6),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      if(itemCount > 0) FlowPill(label: '$itemCount ${itemCount > 1 ? 'items'.tr : 'item'.tr}', tone: FlowTone.neutral),
                      OrderKindPill(kind: kind),
                    ]),
                  ],
                ])),
                const SizedBox(width: 6),

                Icon(Icons.chevron_right_rounded, size: 24, color: t.chevron),
              ]),
            ),

          ]),
        ),
      ),
    );
  }
}
