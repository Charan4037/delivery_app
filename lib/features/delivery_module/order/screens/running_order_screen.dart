import 'package:sixam_mart_delivery/common/widgets/no_data_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/order_shimmer_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/selected_type_button.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/history_order_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


/// The "Running orders" tab: the status chips (All, Pending, On the way ...) and the orders in progress as cards.
/// Everything scrolls together; pulling down refreshes, and the next orders load when the end is reached.
class RunningOrderScreen extends StatefulWidget {
  const RunningOrderScreen({super.key});


  @override
  State<RunningOrderScreen> createState() => _RunningOrderScreenState();
}

class _RunningOrderScreenState extends State<RunningOrderScreen> {
  final scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Get.find<OrderController>().getRunningOrders(1, willUpdate: false, status: 'all');
    Get.find<OrderController>().getOrderCount('current');
    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent
          && Get.find<OrderController>().currentOrderList != null
          && !Get.find<OrderController>().paginate) {
        int pageSize = Get.find<OrderController>().lastPage ?? (Get.find<OrderController>().pageSize! / 10).ceil();
        if (Get.find<OrderController>().offset < pageSize) {
          Get.find<OrderController>().setOffset(Get.find<OrderController>().offset+1);
          debugPrint('end of the page - running orders');
          Get.find<OrderController>().showBottomLoader();
          Get.find<OrderController>().getRunningOrders(Get.find<OrderController>().offset);
        }
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return  GetBuilder<OrderController>(builder: (orderController) {
      /// still loading: grey placeholder cards
      if(orderController.currentOrderList == null) {
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          itemCount: 5,
          itemBuilder: (context, index) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600), child: const OrderShimmerWidget(isEnabled: true),
          ))),
        );
      }

      if(orderController.currentOrderList!.isEmpty) {
        return const NoDataWidget(title: 'no_order_found');
      }

      return RefreshIndicator(
        color: t.brand,
        onRefresh: () async {
          await orderController.getRunningOrders(1);
          await orderController.getOrderCount('current');
        },
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: CustomScrollView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [

                /// the status chips (they scroll away with the orders)
                SliverToBoxAdapter(child: SizedBox(
                  height: 56,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 6, 8),
                    clipBehavior: Clip.none,
                    scrollDirection: Axis.horizontal,
                    itemCount: orderController.filteredOrderCountList.length,
                    itemBuilder: (context, index) {
                      final status = orderController.filteredOrderCountList[index];
                      return SelectedTypeButton(
                        title: status.key ?? '',
                        count: status.count ?? 0,
                        orderController: orderController,
                        fromHistory: false,
                      );
                    },
                  ),
                )),

                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => HistoryOrderWidget(orderModel: orderController.currentOrderList![index], isRunning: true, index: index),
                      childCount: orderController.currentOrderList!.length,
                    ),
                  ),
                ),

                if (orderController.paginate)
                  SliverToBoxAdapter(child: Center(child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: CircularProgressIndicator(color: t.brand),
                  ))),

              ],
            ),
          ),
        ),
      );
    });
  }
}
