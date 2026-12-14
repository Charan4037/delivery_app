import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/notification/domain/models/notification_model.dart';
import 'package:sixam_mart_delivery/features/notification/widgets/notification_widgets.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// A notification opened in full: a green icon tile and a round cross on top, its picture (if it has one), the title, how long ago it
/// came, the whole text, and an "Ok" button. Scrolls when the text is long and never gets wider than a phone-sized sheet.
class NotificationDialogWidget extends StatelessWidget {
  final NotificationModel notificationModel;
  const NotificationDialogWidget({super.key, required this.notificationModel});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool hasImage = notificationModel.imageFullUrl != null && notificationModel.imageFullUrl!.isNotEmpty;
    final String timeAgo = notificationTimeAgo(notificationModel);

    return AppDialogShell(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

          Row(children: [
            Container(
              height: 40, width: 40,
              decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(13), border: Border.all(color: t.tileBorder)),
              child: Icon(notificationIcon(notificationModel), size: 21, color: t.brandDark),
            ),
            const Spacer(),
            InkWell(
              onTap: () => Navigator.of(context).pop(), borderRadius: BorderRadius.circular(20),
              child: Container(
                height: 36, width: 36,
                decoration: BoxDecoration(color: t.neutralTileBg, shape: BoxShape.circle),
                child: Icon(Icons.close_rounded, size: 19, color: t.neutralIcon),
              ),
            ),
          ]),
          const SizedBox(height: 14),

          if(hasImage) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CustomImageWidget(isNotification: true, image: '${notificationModel.imageFullUrl}', height: 170, width: double.infinity, fit: BoxFit.cover),
            ),
            const SizedBox(height: 16),
          ],

          Text(notificationModel.title ?? '', style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text)),

          if(timeAgo.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(timeAgo, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),
          ],
          const SizedBox(height: 12),

          Text(notificationModel.description ?? '', style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: t.textSecondary)),
          const SizedBox(height: 20),

          AppDialogButton(label: 'ok'.tr, kind: AppDialogButtonKind.quiet, onTap: () => Navigator.of(context).pop()),

        ]),
      ),
    );
  }
}
