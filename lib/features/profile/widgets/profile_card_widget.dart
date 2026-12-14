import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_icons.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// A small number tile of the profile page ("449 / Days Since Joining"): a soft green icon square, the number in bold and what it
/// counts under it. Two of them sit side by side and share the width.
class ProfileCardWidget extends StatelessWidget {
  final String title;
  final String data;
  /// The shapes of the line icon (see ProfileIcons).
  final String icon;
  const ProfileCardWidget({super.key, required this.data, required this.title, this.icon = ProfileIcons.calendar});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    /// On a narrow phone (a 320 dp one) the icon goes above the number instead of beside it, so the words keep their room.
    final bool compact = MediaQuery.sizeOf(context).width < 360;

    return Expanded(child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
      child: Builder(builder: (context) {
        final Widget iconTile = Container(
          height: compact ? 36 : 42, width: compact ? 36 : 42,
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(13), border: Border.all(color: t.tileBorder)),
          child: Center(child: StrokeIconWidget(icon, size: compact ? 18 : 21, color: t.brandDark, strokeWidth: 2.1)),
        );
        final Widget texts = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(
            fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
            child: Text(data, maxLines: 1, style: robotoBold.copyWith(fontSize: 19, height: 1.15, color: t.text)),
          ),
          const SizedBox(height: 2),
          Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.2, color: t.textMuted)),
        ]);

        return compact ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          iconTile,
          const SizedBox(height: 10),
          texts,
        ]) : Row(children: [
          iconTile,
          const SizedBox(width: 12),
          Expanded(child: texts),
        ]);
      }),
    ));
  }
}
