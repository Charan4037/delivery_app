import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/home/widgets/count_card_widget.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';

/// "Orders": today's, this week's and the total number of orders, as three count cards.
class OrderCountWidget extends StatelessWidget {
  final ProfileController profileController;
  const OrderCountWidget({super.key, required this.profileController});

  @override
  Widget build(BuildContext context) {
    return CountSectionWidget(
      title: 'orders'.tr,
      items: [
        CountItem(icon: Icons.today_rounded, title: 'todays_orders'.tr, value: profileController.profileModel?.todaysOrderCount.toString()),
        CountItem(icon: Icons.date_range_rounded, title: 'this_week_orders'.tr, value: profileController.profileModel?.thisWeekOrderCount.toString()),
        CountItem(icon: Icons.receipt_long_rounded, title: 'total_orders'.tr, value: profileController.profileModel?.orderCount.toString()),
      ],
    );
  }
}
