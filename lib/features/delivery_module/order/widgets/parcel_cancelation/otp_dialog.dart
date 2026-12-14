import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/order_sheet_widgets.dart';

/// "Enter the cancellation OTP": a dialog with a green badge, the instruction, four code boxes and a Submit button. It scrolls
/// when the keyboard leaves little room.
class OtpDialog extends StatelessWidget {
  final int orderId;
  const OtpDialog({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);

    return AppDialogShell(
      maxWidth: 440,
      child: GetBuilder<OrderController>(builder: (orderController) {
        return SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            /// close
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: InkWell(
                onTap: () => Get.back(),
                customBorder: const CircleBorder(),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle, border: Border.all(color: c.line)),
                  child: Icon(Icons.close_rounded, color: c.muted, size: 18),
                ),
              ),
            ),

            const AppDialogIconBubble(icon: Icons.lock_outline_rounded, tone: AppDialogTone.info, size: 64),
            const SizedBox(height: 14),

            AppDialogTexts(title: 'enter_cancellation_otp'.tr, description: 'collect_the_otp_from_customer'.tr),
            const SizedBox(height: 22),

            OrderOtpField(onChanged: (String text) => orderController.setOtp(text)),
            const SizedBox(height: 24),

            orderController.isLoading ? const AppDialogBusy() : AppDialogButton(
              label: 'submit'.tr,
              onTap: () {
                orderController.submitParcelReturn(orderId: orderId);
              },
            ),
          ]),
        );
      }),
    );
  }
}
