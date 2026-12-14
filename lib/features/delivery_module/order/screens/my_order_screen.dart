import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/no_data_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/order_shimmer_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import '../controllers/order_controller.dart';
import '../widgets/history_order_widget.dart';
import '../widgets/selected_type_button.dart';

/// The "My orders" tab: the finished orders as cards, with the status chips (All, Delivered, Canceled ...) on top.
/// Everything scrolls together; pulling down refreshes, and the next orders load when the end is reached.
class MyOrderScreen extends StatefulWidget {
  const MyOrderScreen({super.key});

  @override
  State<MyOrderScreen> createState() => _MyOrderScreenState();
}

class _MyOrderScreenState extends State<MyOrderScreen> {
  final scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    Get.find<OrderController>().getCompletedOrders(1, willUpdate: false);
    Get.find<OrderController>().getOrderCount('history');
    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent
          && Get.find<OrderController>().completedOrderList != null
          && !Get.find<OrderController>().paginate) {
        int pageSize = Get.find<OrderController>().lastPage ?? (Get.find<OrderController>().pageSize! / 10).ceil();
        if (Get.find<OrderController>().offset < pageSize) {
          Get.find<OrderController>().setOffset(Get.find<OrderController>().offset+1);
          debugPrint('end of the page');
          Get.find<OrderController>().showBottomLoader();
          Get.find<OrderController>().getCompletedOrders(Get.find<OrderController>().offset);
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

    return GetBuilder<OrderController>(builder: (orderController) {
      /// still loading: grey placeholder cards
      if(orderController.completedOrderList == null) {
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          itemCount: 5,
          itemBuilder: (context, index) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600), child: const OrderShimmerWidget(isEnabled: true),
          ))),
        );
      }

      /// the status chips (they scroll away with the orders); nothing when the counts have not come yet
      final Widget chips = orderController.filteredHistoryOrderCountList.isNotEmpty ? SizedBox(
        height: 56,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 6, 8),
          clipBehavior: Clip.none,
          scrollDirection: Axis.horizontal,
          itemCount: orderController.filteredHistoryOrderCountList.length,
          itemBuilder: (context, index) {
            final status = orderController.filteredHistoryOrderCountList[index];
            return SelectedTypeButton(
              title: status.key ?? '',
              count: status.count ?? 0,
              orderController: orderController,
              fromHistory: true,
            );
          },
        ),
      ) : const SizedBox(height: 8);

      return RefreshIndicator(
        color: t.brand,
        onRefresh: () async {
          await orderController.getCompletedOrders(1);
          await orderController.getOrderCount('history');
        },
        child: Align(
          alignment: Alignment.topCenter,
          // CustomScrollView + SliverList so the (paginated, unbounded) order history builds
          // lazily — only visible rows are instantiated instead of the whole list up front.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: CustomScrollView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [

                SliverToBoxAdapter(child: chips),

                if(orderController.completedOrderList!.isEmpty)
                  SliverFillRemaining(hasScrollBody: false, child: const NoDataWidget(title: 'no_order_found'))
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => HistoryOrderWidget(orderModel: orderController.completedOrderList![index], isRunning: false, index: index),
                        childCount: orderController.completedOrderList!.length,
                      ),
                    ),
                  ),

                if(orderController.paginate)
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
