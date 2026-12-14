import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A one-button notice: tinted badge, the message and an OK button.
class CustomAlertDialogWidget extends StatelessWidget {
  final String description;
  final Function onOkPressed;
  const CustomAlertDialogWidget({super.key, required this.description, required this.onOkPressed});

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          const AppDialogIconBubble(icon: Icons.info_outline_rounded, tone: AppDialogTone.info),
          const SizedBox(height: 18),

          AppDialogTexts(description: description),
          const SizedBox(height: 24),

          AppDialogButton(label: 'ok'.tr, onTap: () => onOkPressed()),

        ]),
      ),
    );
  }
}
