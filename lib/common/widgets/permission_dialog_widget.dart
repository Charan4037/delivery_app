import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';

/// Shown when location permission was denied: a soft green badge, the message, then Close (quiet) and Settings (main).
class PermissionDialogWidget extends StatelessWidget {
  const PermissionDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      maxWidth: 480,
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          const AppDialogIconBubble(icon: Icons.add_location_alt_rounded, tone: AppDialogTone.info),
          const SizedBox(height: 18),

          AppDialogTexts(description: 'you_denied_location_permission'.tr),
          const SizedBox(height: 24),

          Row(children: [
            Expanded(child: AppDialogButton(label: 'close'.tr, kind: AppDialogButtonKind.quiet, onTap: () => Navigator.pop(context))),
            const SizedBox(width: 12),
            Expanded(child: AppDialogButton(label: 'settings'.tr, onTap: () async {
              await Geolocator.openAppSettings();
              Get.back();
            })),
          ]),

        ]),
      ),
    );
  }
}
