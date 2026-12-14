import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/screens/my_order_screen.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_design_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'running_order_screen.dart';

/// "My Orders": a light two-tab switch (Running orders / My orders) under the app bar. The raised green chip slides to the
/// chosen tab; the tabs change by tapping them.
class OrderScreen extends StatefulWidget {
  final int? index;
  const OrderScreen({super.key, this.index});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> with SingleTickerProviderStateMixin {

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return DefaultTabController(length: 2, child: Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'my_orders'.tr, isBackButtonExist: false),
      body: Builder(builder: (context) {
        final TabController controller = DefaultTabController.of(context);

        return Column(children: [

          Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: AnimatedBuilder(
                animation: controller.animation!,
                builder: (context, child) => OrderTabSwitch(
                  labels: ['running_orders'.tr, 'my_orders'.tr],
                  selected: controller.animation!.value.round(),
                  onChanged: (int index) => controller.animateTo(index),
                ),
              ),
            ),
          )),

          const Expanded(child: TabBarView(
            physics: NeverScrollableScrollPhysics(),
            children: [RunningOrderScreen(), MyOrderScreen()],
          )),

        ]);
      }),
    ));
  }
}
