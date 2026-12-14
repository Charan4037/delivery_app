import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/camera_button_sheet_widget.dart';

/// "Take a picture": a dialog with a close button, the title and one big soft green camera tile to tap.
class DialogImageWidget extends StatelessWidget {
  const DialogImageWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);
    final ProfileTokens t = ProfileTokens.of(context);

    return AppDialogShell(
      maxWidth: 380,
      child: SingleChildScrollView(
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

          Text(
            'take_a_picture'.tr, textAlign: TextAlign.center,
            style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: c.text),
          ),
          const SizedBox(height: 18),

          GetBuilder<OrderController>(builder: (orderController) {
            final BorderRadius radius = BorderRadius.circular(18);

            return Material(
              color: t.tileBg, borderRadius: radius,
              child: InkWell(
                borderRadius: radius,
                onTap: () {
                  orderController.changeDeliveryImageStatus();
                  if(GetPlatform.isIOS) {
                    Get.find<OrderController>().pickPrescriptionImage(isRemove: false, isCamera: false);
                  }else {
                    Get.bottomSheet(const CameraButtonSheetWidget());
                  }
                },
                child: Container(
                  height: 110, width: double.infinity, alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: t.tileBorder)),
                  child: Icon(Icons.camera_alt_rounded, color: t.brandDark, size: 36),
                ),
              ),
            );
          }),

        ]),
      ),
    );
  }
}
