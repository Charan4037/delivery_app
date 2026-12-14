import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Are you sure?" sheet for turning the system notifications on or off: a pale badge with the warning picture, a bold question,
/// a softer line saying what happens, and a Yes / No pair of buttons (a spinner while it is saving).
class NotificationStatusChangeBottomSheet extends StatelessWidget {
  const NotificationStatusChangeBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<AuthController>(builder: (authController) {
      return FlowSheet(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22, 16, 22, 22 + MediaQuery.of(context).padding.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            AppDialogIconBubble(image: Images.cautionDialogIcon, size: 72, tone: authController.notification ? AppDialogTone.danger : AppDialogTone.info),
            const SizedBox(height: 16),

            Text('are_you_sure'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text)),
            const SizedBox(height: 8),

            Text(
              !authController.notification ? 'you_want_to_enable_notification'.tr : 'you_want_to_disable_notification'.tr,
              textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: t.textMuted),
            ),
            const SizedBox(height: 24),

            authController.notificationLoading ? const AppDialogBusy() : Row(children: [

              Expanded(child: AppDialogButton(
                label: 'yes'.tr,
                kind: authController.notification ? AppDialogButtonKind.danger : AppDialogButtonKind.primary,
                onTap: () async {
                  if(await Permission.notification.status.isDenied || await Permission.notification.status.isPermanentlyDenied){
                    showCustomSnackBar('make_sure_to_enable_app_notifications_first'.tr);
                  }else{
                    await authController.setNotificationActive(!authController.notification);
                    Get.back();
                  }
                },
              )),
              const SizedBox(width: 12),

              Expanded(child: AppDialogButton(
                label: 'no'.tr, kind: AppDialogButtonKind.quiet,
                onTap: () => Get.back(),
              )),

            ]),

          ]),
        ),
      );
    });
  }
}
