import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Location access needed": a soft green location badge, what the app needs the location for, a tidy list of reasons with green
/// ticks, a note on privacy in a soft green box, and two buttons (Cancel / Next). The whole body scrolls on a short screen and
/// the dialog never gets wider than a phone-sized sheet.
class LocationAccessDialog extends StatelessWidget {
  final Function()? onConfirm;
  const LocationAccessDialog({super.key, this.onConfirm});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AppDialogShell(
      padding: EdgeInsets.zero,
      child: Stack(children: [

        SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            const Center(child: AppDialogIconBubble(icon: Icons.location_on_rounded, tone: AppDialogTone.info)),
            const SizedBox(height: 16),

            Text('location_access_needed'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text)),
            const SizedBox(height: 8),

            Text(
              'to_provide_accurate_delivery_tracking_and_updates_we_need_access_to_your_location'.tr,
              textAlign: TextAlign.center,
              style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: t.textMuted),
            ),
            const SizedBox(height: 18),

            // Why we need it: a grey-green panel with a tick for each reason.
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('why_we_need_it'.tr, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
                const SizedBox(height: 10),

                _BulletPoint(text: 'show_your_live_location_on_the_map'.tr),
                _BulletPoint(text: 'provide_accurate_delivery_ETA'.tr),
                _BulletPoint(text: 'ensure_seamless_tracking_even_in_background_locked_mode'.tr),
                _BulletPoint(text: 'improve_delivery_efficiency_and_accuracy'.tr, isLast: true),
              ]),
            ),
            const SizedBox(height: 12),

            // The privacy note, in a soft green box.
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.tileBorder)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.lock_outline_rounded, size: 17, color: t.brandDark),
                  const SizedBox(width: 6),
                  Expanded(child: Text('note'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14.5, color: t.brandDark))),
                ]),
                const SizedBox(height: 6),

                Text(
                  'your_location_is_only_used_for_delivery_and_never_shared_with_third_parties'.tr,
                  style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.textSecondary),
                ),
              ]),
            ),
            const SizedBox(height: 20),

            Row(children: [
              Expanded(child: AppDialogButton(label: 'cancel'.tr, kind: AppDialogButtonKind.quiet, onTap: () => Navigator.of(context).pop())),
              const SizedBox(width: 12),
              Expanded(child: AppDialogButton(label: 'next'.tr, onTap: () => onConfirm?.call())),
            ]),

          ]),
        ),

        // The small round cross in the top corner.
        Positioned(
          top: 10, right: 10,
          child: InkWell(
            onTap: () => Navigator.of(context).pop(),
            customBorder: const CircleBorder(),
            child: Container(
              height: 30, width: 30,
              decoration: BoxDecoration(shape: BoxShape.circle, color: t.neutralTileBg),
              child: Icon(Icons.close_rounded, size: 16, color: t.neutralIcon),
            ),
          ),
        ),

      ]),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final String text;
  final bool isLast;
  const _BulletPoint({required this.text, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 1, right: 8),
            child: Icon(Icons.check_circle_rounded, size: 17, color: t.brand),
          ),
          Expanded(
            child: Text(text, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.35, color: t.textSecondary)),
          ),
        ],
      ),
    );
  }
}
