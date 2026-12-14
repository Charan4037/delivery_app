import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_delivery/util/images.dart';

/// "Delete this payment method?" - the standard dialog look with a quiet No and a red Yes.
class ConfirmDialogWidget extends StatelessWidget {
  final int id;
  const ConfirmDialogWidget({super.key, required this.id, });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DisbursementController>(builder: (disbursementController) {
      return AppDialogShell(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            const AppDialogIconBubble(image: Images.deleteIcon),
            const SizedBox(height: 18),

            AppDialogTexts(
              title: 'delete_this_payment_method'.tr,
              description: 'once_delete_you_cannot_recover_this_information'.tr,
            ),
            const SizedBox(height: 24),

            !disbursementController.isDeleteLoading ? Row(children: [
              Expanded(child: AppDialogButton(label: 'no'.tr, kind: AppDialogButtonKind.quiet, onTap: () => Get.back())),
              const SizedBox(width: 12),

              Expanded(child: AppDialogButton(
                label: 'yes'.tr, kind: AppDialogButtonKind.danger,
                onTap: () => disbursementController.deleteMethod(id),
              )),
            ]) : const AppDialogBusy(),

          ]),
        ),
      );
    });
  }
}
