import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/util/images.dart';

/// "Your request was sent": a soft green badge with a coin, a title and a line, and a close button.
class SuccessDialogWidget extends StatelessWidget {
  const SuccessDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          const AppDialogIconBubble(image: Images.coin, tone: AppDialogTone.info),
          const SizedBox(height: 18),

          AppDialogTexts(title: 'your_request_successfully_sent'.tr, description: 'the_request_just_sent_to_admin'.tr),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: AppDialogButton(label: 'ok'.tr, onTap: () => Get.back()),
          ),

        ]),
      ),
    );
  }
}
