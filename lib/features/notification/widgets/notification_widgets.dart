import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/notification/domain/models/notification_model.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "5 min ago" for a notification, or an empty text when its time cannot be read.
String notificationTimeAgo(NotificationModel notification) {
  try {
    if(notification.updatedAt == null) {
      return '';
    }
    return DateConverterHelper.beforeTimeFormat(notification.updatedAt!, isWithUTC: true);
  } catch(e) {
    return '';
  }
}

/// The icon of a notification without a picture: a receipt for an order update, a bell for anything else.
IconData notificationIcon(NotificationModel notification) {
  return notification.data?.type == 'order_status' ? Icons.receipt_long_rounded : Icons.notifications_rounded;
}

/// "Today" / "Yesterday" / a date, above the notifications of that day.
class NotificationDayHeader extends StatelessWidget {
  final String label;
  const NotificationDayHeader({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 13.5, letterSpacing: 0.2, color: t.textMuted)),
    );
  }
}

/// One notification: its picture (or a green icon tile), the title, two lines of text and how long ago it came. One not yet opened
/// has a soft green fill, a green border and a green dot; one already opened is a plain white card.
class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final bool unread;
  final VoidCallback onTap;
  const NotificationTile({super.key, required this.notification, required this.unread, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(18);
    final Color fill = unread ? (t.dark ? t.brand.withValues(alpha: 0.12) : const Color(0xFFF1F9F4)) : t.card;
    final bool hasImage = notification.data?.type == 'push_notification' && (notification.imageFullUrl ?? '').isNotEmpty;
    final String timeAgo = notificationTimeAgo(notification);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: fill, borderRadius: radius,
        child: InkWell(
          onTap: onTap, borderRadius: radius,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: fill, borderRadius: radius,
              border: Border.all(color: unread ? t.brand.withValues(alpha: 0.35) : t.cardBorder),
              boxShadow: unread ? null : t.cardShadow,
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

              // The picture, or a green icon tile.
              hasImage ? ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: CustomImageWidget(isNotification: true, image: '${notification.imageFullUrl}', height: 46, width: 46, fit: BoxFit.cover),
              ) : Container(
                height: 46, width: 46,
                decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.tileBorder)),
                child: Icon(notificationIcon(notification), size: 23, color: t.brandDark),
              ),
              const SizedBox(width: 12),

              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Text(
                    notification.title ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: (unread ? robotoBold : robotoMedium).copyWith(fontSize: 15, height: 1.25, color: t.text),
                  )),
                  if(unread) Container(
                    margin: const EdgeInsetsDirectional.only(start: 8, top: 5),
                    height: 9, width: 9, decoration: BoxDecoration(color: t.brand, shape: BoxShape.circle),
                  ),
                ]),

                if((notification.description ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    notification.description!, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: robotoRegular.copyWith(fontSize: 13.5, height: 1.35, color: t.textSecondary),
                  ),
                ],

                if(timeAgo.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.access_time_rounded, size: 13, color: t.textMuted),
                    const SizedBox(width: 4),
                    Flexible(child: Text(timeAgo, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12, color: t.textMuted))),
                  ]),
                ],

              ])),

            ]),
          ),
        ),
      ),
    );
  }
}

/// "No notification found": a calm empty state with a soft round badge and a bell.
class NotificationEmpty extends StatelessWidget {
  const NotificationEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 120, 32, 40),
      child: Column(children: [
        Container(
          height: 84, width: 84,
          decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
          child: Icon(Icons.notifications_none_rounded, size: 40, color: t.brandDark),
        ),
        const SizedBox(height: 18),
        Text('no_notification_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
      ]),
    );
  }
}
