import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// A soft green banner at the top of Home that asks for the notification (or the "run in background") permission: a round icon,
/// the message, a green "Allow" pill and a small cross to hide it. Only shown on Android, as before. On a narrow phone the
/// "Allow" pill drops under the message so the message keeps its width.
class PermissionWarningWidget extends StatelessWidget {
  final bool isBatteryPermission;
  final VoidCallback onTap;
  final VoidCallback closeOnTap;
  const PermissionWarningWidget({super.key, required this.isBatteryPermission, required this.onTap, required this.closeOnTap});

  @override
  Widget build(BuildContext context) {
    if(!GetPlatform.isAndroid) {
      return const SizedBox();
    }

    final ThemeData theme = Theme.of(context);
    final ProfileTokens t = ProfileTokens.of(context);
    final String message = isBatteryPermission ? 'for_better_performance_allow_notification_to_run_in_background'.tr
        : 'notification_is_disabled_please_allow_notification'.tr;

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      child: LayoutBuilder(builder: (context, constraints) {
        final bool stacked = constraints.maxWidth < 340;
        final Widget messageText = Text(
          message, maxLines: 4, overflow: TextOverflow.ellipsis,
          style: robotoMedium.copyWith(fontSize: 12.5, height: 1.3, color: t.text.withValues(alpha: 0.9)),
        );

        return Container(
          padding: const EdgeInsets.only(left: Dimensions.paddingSizeSmall, top: 6, bottom: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: t.dark ? theme.primaryColor.withValues(alpha: 0.16) : const Color(0xFFE6F7EE),
            border: Border.all(color: theme.primaryColor.withValues(alpha: 0.22)),
          ),
          child: Row(crossAxisAlignment: stacked ? CrossAxisAlignment.start : CrossAxisAlignment.center, children: [

            Padding(
              padding: EdgeInsets.only(top: stacked ? 4 : 0),
              child: Container(
                height: 34, width: 34,
                decoration: BoxDecoration(color: theme.primaryColor, shape: BoxShape.circle),
                child: Icon(isBatteryPermission ? Icons.battery_charging_full_rounded : Icons.notifications_active_rounded, size: 18, color: Colors.white),
              ),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Expanded(
              child: stacked ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                messageText,
                const SizedBox(height: Dimensions.paddingSizeSmall),
                _AllowButton(onTap: onTap),
              ]) : messageText,
            ),

            if(!stacked) ...[
              const SizedBox(width: Dimensions.paddingSizeSmall),
              _AllowButton(onTap: onTap),
            ],

            InkWell(
              onTap: closeOnTap,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                child: Icon(Icons.close_rounded, color: t.text, size: 16),
              ),
            ),

          ]),
        );
      }),
    );
  }
}

class _AllowButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AllowButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    // A compact green pill; the padding around it is extra tap area.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Container(
          padding: const EdgeInsets.only(left: 14, right: 8, top: 6, bottom: 6),
          decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('allow'.tr, maxLines: 1, style: robotoMedium.copyWith(fontSize: 13, color: Colors.white)),
            const Icon(Icons.chevron_right_rounded, size: 17, color: Colors.white),
          ]),
        ),
      ),
    );
  }
}
