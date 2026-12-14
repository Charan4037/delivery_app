import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/home/widgets/count_card_widget.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';

/// The order numbers and/or the ride numbers of a delivery man who works in both modes, one section under the other (each is a
/// titled row of count cards, so nothing has a fixed width or height).
class OrdersAndRidesView extends StatelessWidget {
  final ProfileController profileController;
  const OrdersAndRidesView({super.key, required this.profileController});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

      if(profileController.profileModel?.isDeliveryOn??false)
        CountSectionWidget(
          title: 'orders'.tr,
          items: [
            CountItem(icon: Icons.today_rounded, title: 'todays_orders'.tr, value: profileController.profileModel?.todaysOrderCount.toString()),
            CountItem(icon: Icons.date_range_rounded, title: 'this_week_orders'.tr, value: profileController.profileModel?.thisWeekOrderCount.toString()),
            CountItem(icon: Icons.receipt_long_rounded, title: 'total_orders'.tr, value: profileController.profileModel?.orderCount.toString()),
          ],
        ),

      if(profileController.profileModel?.isRideOn??false)
        CountSectionWidget(
          title: 'rides'.tr,
          items: [
            CountItem(icon: Icons.today_rounded, title: 'todays_rides'.tr, value: profileController.profileModel?.todayRideCount.toString()),
            CountItem(icon: Icons.date_range_rounded, title: 'this_week_rides'.tr, value: profileController.profileModel?.thisWeekRideCount.toString()),
            CountItem(icon: Icons.two_wheeler_rounded, title: 'total_rides'.tr, value: profileController.profileModel?.totalRides.toString()),
          ],
        ),

    ]);
  }
}
