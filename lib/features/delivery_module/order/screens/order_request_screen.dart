import 'dart:async';
import 'package:sixam_mart_delivery/common/widgets/no_data_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/order_shimmer_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_requset_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The list of new order requests, one card each with Ignore / Accept. Refreshes by itself every 10 seconds, and by pulling down.
class OrderRequestScreen extends StatefulWidget {
  final Function onTap;
  final bool? fromMapScreen;
  const OrderRequestScreen({super.key, required this.onTap, this.fromMapScreen = false});

  @override
  OrderRequestScreenState createState() => OrderRequestScreenState();
}

class OrderRequestScreenState extends State<OrderRequestScreen> {
  Timer? _timer;

  @override
  initState() {
    super.initState();

    if(Get.find<ProfileController>().profileModel == null) {
      Get.find<ProfileController>().getProfile();
    }

    Get.find<OrderController>().getLatestOrders();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      Get.find<OrderController>().getLatestOrders();
    });
  }

  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: 'order_request'.tr, isBackButtonExist: false),

      body: GetBuilder<OrderController>(builder: (orderController) {
        /// still loading: grey placeholder cards
        if(orderController.latestOrderList == null) {
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            itemCount: 4,
            itemBuilder: (context, index) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600), child: const OrderShimmerWidget(isEnabled: true),
            ))),
          );
        }

        if(orderController.latestOrderList!.isEmpty) {
          return const NoDataWidget(title: 'no_order_request_available');
        }

        return RefreshIndicator(
          color: t.brand,
          onRefresh: () async {
            await Get.find<OrderController>().getLatestOrders();
          },
          child: ListView.builder(
            itemCount: orderController.latestOrderList!.length,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            physics: const AlwaysScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return Center(child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: OrderRequestWidget(orderModel: orderController.latestOrderList![index], index: index, onTap: widget.onTap),
              ));
            },
          ),
        );
      }),
    );
  }
}
