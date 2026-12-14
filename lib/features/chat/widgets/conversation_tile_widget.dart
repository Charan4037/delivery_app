import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// One chat of the conversation list as its own white card: a round picture, the name with the time on the same line, the latest
/// message in one line and - when something is new - a green count on the right. A chat with something new gets a soft green card
/// and a green ring around the picture.
class ConversationTile extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final String preview;
  final String timeLabel;
  /// Soft green card with a green ring (an unread message from the other side).
  final bool unread;
  /// The number of new messages shown as a green pill; 0 = no pill.
  final int unreadCount;
  final VoidCallback onTap;
  const ConversationTile({
    super.key, required this.name, required this.imageUrl, required this.preview, required this.timeLabel,
    required this.unread, required this.unreadCount, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(22);
    final Color cardColor = unread ? (t.dark ? t.brand.withValues(alpha: 0.12) : const Color(0xFFF1F9F4)) : t.card;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: cardColor, borderRadius: radius,
        child: InkWell(
          onTap: onTap, borderRadius: radius,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
            decoration: BoxDecoration(
              color: cardColor, borderRadius: radius,
              border: Border.all(color: unread ? t.brand.withValues(alpha: 0.35) : t.cardBorder),
              boxShadow: unread ? null : t.cardShadow,
            ),
            child: Row(children: [

              _Avatar(imageUrl: imageUrl, ring: unread),
              const SizedBox(width: 12),

              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                /// name and time
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  Expanded(child: Text(
                    name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoBold.copyWith(fontSize: 16, height: 1.2, color: t.text),
                  )),
                  const SizedBox(width: 8),
                  Text(timeLabel, maxLines: 1, style: robotoMedium.copyWith(fontSize: 12, color: unread ? t.brand : t.textMuted)),
                ]),
                const SizedBox(height: 6),

                /// the latest message, and the count of new ones
                Row(children: [
                  Expanded(child: Text(
                    preview.isNotEmpty ? preview : ' ', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: (unread ? robotoMedium : robotoRegular).copyWith(fontSize: 14, height: 1.25, color: unread ? t.text : t.textMuted),
                  )),
                  if(unreadCount > 0) ...[
                    const SizedBox(width: 10),
                    Container(
                      constraints: const BoxConstraints(minWidth: 24),
                      height: 24, padding: const EdgeInsets.symmetric(horizontal: 7),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: t.brand, borderRadius: BorderRadius.circular(12)),
                      child: Text(unreadCount > 99 ? '99+' : '$unreadCount', style: robotoBold.copyWith(fontSize: 12.5, height: 1.1, color: Colors.white)),
                    ),
                  ],
                ]),

              ])),

            ]),
          ),
        ),
      ),
    );
  }
}

/// Round picture with a thin ring (a green one when there is something new).
class _Avatar extends StatelessWidget {
  final String? imageUrl;
  final bool ring;
  const _Avatar({required this.imageUrl, required this.ring});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      height: 56, width: 56, padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ring ? t.brand : t.tileBorder, width: ring ? 2 : 1.2)),
      child: ClipOval(child: CustomImageWidget(image: imageUrl ?? '', height: 50, width: 50, fit: BoxFit.cover)),
    );
  }
}
