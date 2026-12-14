import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/order_shimmer_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/order_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/title_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';

/// "Active order": the section title with the number of running orders (and "See all" when there are several), then the first
/// running order as a card (or the grey loading card while the list loads). Nothing is shown when there is no running order.
class ActiveOrderWidget extends StatelessWidget {
  final Function()? onNavigateToOrders;
  const ActiveOrderWidget({super.key, this.onNavigateToOrders});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderController>(builder: (orderController) {

      bool hasActiveOrder = orderController.currentOrderList == null || orderController.currentOrderList!.isNotEmpty;
      bool hasMoreOrder = orderController.currentOrderList != null && orderController.currentOrderList!.length > 1;

      if(!hasActiveOrder) {
        return const SizedBox();
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

          TitleWidget(
            title: 'active_order'.tr, showOrderCount: true, orderCount: orderController.currentOrderList?.length ?? 0,
            onTap: hasMoreOrder ? () {
              onNavigateToOrders?.call();
            } : null,
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          orderController.currentOrderList == null ? OrderShimmerWidget(
            isEnabled: orderController.currentOrderList == null,
          ) : LayoutBuilder(builder: (context, constraints) {
            return OrderWidget(
              orderModel: orderController.currentOrderList![0], isRunningOrder: true, orderIndex: 0, cardWidth: constraints.maxWidth,
            );
          }),

        ]),
      );
    });
  }
}
