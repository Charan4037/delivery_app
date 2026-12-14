import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/ride_module/ride_order/controllers/ride_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The "Are you sure?" dialog used all over the app: a rounded sheet, a soft tinted badge with the [icon], a bold title, a softer
/// description and two 46 px buttons (quiet on the left, main on the right).
/// For the log-out style ([isLogOut]) the left button is the action ("Yes", pale red) and the right one is "No".
class ConfirmationDialogWidget extends StatelessWidget {
  final String icon;
  final double iconSize;
  final String? title;
  final String description;
  final Function onYesPressed;
  final bool isLogOut;
  final bool hasCancel;
  final Color? iconColor;
  const ConfirmationDialogWidget({super.key, required this.icon, this.iconSize = 50, this.title, required this.description, required this.onYesPressed,
    this.isLogOut = false, this.hasCancel = true, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          AppDialogIconBubble(image: icon),
          const SizedBox(height: 18),

          AppDialogTexts(title: title, description: description),
          const SizedBox(height: 24),

          GetBuilder<OrderController>(builder: (orderController) {
            return GetBuilder<RideController>(builder: (rideController) {
              if(orderController.isLoading || rideController.isLoading) {
                return const AppDialogBusy();
              }
              return Row(children: [

                if(hasCancel) ...[
                  Expanded(child: AppDialogButton(
                    label: isLogOut ? 'yes'.tr : 'no'.tr,
                    kind: isLogOut ? AppDialogButtonKind.dangerQuiet : AppDialogButtonKind.quiet,
                    onTap: () => isLogOut ? onYesPressed() : Get.back(),
                  )),
                  const SizedBox(width: 12),
                ],

                Expanded(child: AppDialogButton(
                  label: isLogOut ? 'no'.tr : hasCancel ? 'yes'.tr : 'ok'.tr,
                  onTap: () => isLogOut ? Get.back() : onYesPressed(),
                )),

              ]);
            });
          }),

        ]),
      ),
    );
  }
}
