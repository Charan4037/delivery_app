import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/ride_module/ride_order/controllers/ride_controller.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// One tab of the bottom bar. The selected tab is shown only by colour (dark-green icon and bold name); no pill, box or ripple.
/// [pageIndex] == 1 is the Requests tab, which carries the red count of waiting requests (hidden when there are none).
class BottomNavItemWidget extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final Function() onTap;
  final bool isSelected;
  final int? pageIndex;
  final String label;
  const BottomNavItemWidget({super.key, required this.icon, required this.activeIcon, required this.onTap, this.isSelected = false, this.pageIndex, required this.label});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool dark = theme.brightness == Brightness.dark;
    final Color selectedColor = dark ? theme.primaryColor : const Color(0xFF16683B);
    final Color inactiveColor = dark ? Colors.white.withValues(alpha: 0.7) : const Color(0xFF5B6B62);
    final Color color = isSelected ? selectedColor : inactiveColor;

    return Expanded(
      child: Semantics(
        button: true, selected: isSelected, label: label,
        child: InkResponse(
          onTap: onTap,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
          canRequestFocus: false,
          radius: 36,
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(mainAxisSize: MainAxisSize.min, children: [

              Stack(clipBehavior: Clip.none, children: [
                SizedBox(
                  width: 60, height: 32,
                  child: Icon(isSelected ? activeIcon : icon, size: 27, color: color),
                ),

                if(pageIndex == 1) Positioned(
                  top: -4, right: 6,
                  child: GetBuilder<RideController>(builder: (rideController) {
                    return GetBuilder<OrderController>(builder: (orderController) {
                      final bool isRideActive = AppConstants.appMode == AppMode.ride;
                      final int count = isRideActive ? (rideController.pendingRideRequestModel?.totalSize ?? 0) : (orderController.latestOrderList?.length ?? 0);
                      if(count <= 0) {
                        return const SizedBox();
                      }
                      return Container(
                        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD92D20), borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: theme.cardColor, width: 2),
                        ),
                        alignment: Alignment.center,
                        child: Text(count > 99 ? '99+' : '$count', style: robotoBlack.copyWith(color: Colors.white, fontSize: 9, height: 1)),
                      );
                    });
                  }),
                ),
              ]),
              const SizedBox(height: 4),

              ExcludeSemantics(
                child: Text(
                  label, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                  style: (isSelected ? robotoBold : robotoMedium).copyWith(fontSize: 11.5, height: 1.2, color: color),
                ),
              ),

            ]),
          ),
        ),
      ),
    );
  }
}
