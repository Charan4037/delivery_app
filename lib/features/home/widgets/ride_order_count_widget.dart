import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/home/widgets/count_card_widget.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';

/// "Rides": today's, this week's and the total number of rides, as three count cards. When the profile has no earnings
/// (earnings != 1) the original page showed the ORDER numbers under the ride titles; that data choice is kept as it was.
class RideOrderCountWidget extends StatelessWidget {
  final ProfileController profileController;
  const RideOrderCountWidget({super.key, required this.profileController});

  @override
  Widget build(BuildContext context) {
    final bool showRideNumbers = profileController.profileModel != null && profileController.profileModel!.earnings == 1;

    return CountSectionWidget(
      title: 'rides'.tr,
      items: showRideNumbers ? [
        CountItem(icon: Icons.today_rounded, title: 'todays_rides'.tr, value: profileController.profileModel?.todayRideCount.toString()),
        CountItem(icon: Icons.date_range_rounded, title: 'this_week_rides'.tr, value: profileController.profileModel?.thisWeekRideCount.toString()),
        CountItem(icon: Icons.two_wheeler_rounded, title: 'total_rides'.tr, value: profileController.profileModel?.totalRides.toString()),
      ] : [
        CountItem(icon: Icons.today_rounded, title: 'todays_orders'.tr, value: profileController.profileModel?.todaysOrderCount.toString()),
        CountItem(icon: Icons.date_range_rounded, title: 'this_week_orders'.tr, value: profileController.profileModel?.thisWeekOrderCount.toString()),
        CountItem(icon: Icons.receipt_long_rounded, title: 'total_orders'.tr, value: profileController.profileModel?.orderCount.toString()),
      ],
    );
  }
}
