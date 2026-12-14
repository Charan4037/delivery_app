import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// A confirmation in a bottom sheet: drag handle, tinted badge with the picture, bold title, softer description and two buttons.
class CustomConfirmationBottomSheet extends StatelessWidget {
  final String? image;
  final String title;
  final String? description;
  final String? confirmButtonText;
  final String? cancelButtonText;
  final Function? onConfirm;
  final Widget? buttonWidget;
  const CustomConfirmationBottomSheet({super.key, this.image, required this.title, this.description, this.confirmButtonText, this.cancelButtonText, this.onConfirm, this.buttonWidget});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<OrderController>(builder: (orderController) {
      return GetBuilder<ProfileController>(builder: (profileController) {
        return GetBuilder<AuthController>(builder: (authController) {
          final bool busy = orderController.isLoading || authController.isLoading || profileController.isLoading;

          return FlowSheet(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(22, 16, 22, 22 + MediaQuery.of(context).padding.bottom),
              child: Column(mainAxisSize: MainAxisSize.min, children: [

                AppDialogIconBubble(image: image ?? Images.warning, size: 72),
                const SizedBox(height: 16),

                Text(title, style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text), textAlign: TextAlign.center),
                if(description != null && description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(description!, style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: t.textMuted), textAlign: TextAlign.center),
                ],
                const SizedBox(height: 24),

                buttonWidget ?? (busy ? const AppDialogBusy() : Row(children: [

                  Expanded(child: AppDialogButton(
                    label: cancelButtonText ?? 'cancel'.tr, kind: AppDialogButtonKind.quiet,
                    onTap: () => Get.back(),
                  )),
                  const SizedBox(width: 12),

                  Expanded(child: AppDialogButton(
                    label: confirmButtonText ?? 'accept'.tr,
                    onTap: () {
                      if(onConfirm != null) {
                        onConfirm!();
                      }
                    },
                  )),

                ])),

              ]),
            ),
          );
        });
      });
    });
  }
}
