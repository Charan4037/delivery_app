import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_section_widget.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// A single tappable card (icon tile, label, arrow - or a switch when [isButtonActive] is given). The profile page itself uses
/// the grouped rows of ProfileSectionWidget; this one is for a lone row that needs its own card.
class ProfileButtonWidget extends StatelessWidget {
  final IconData? icon;
  final String? iconImage;
  final String title;
  final bool? isButtonActive;
  final Function onTap;
  const ProfileButtonWidget({
    super.key, this.icon, required this.title, required this.onTap,
    this.isButtonActive, this.iconImage,
  }) : assert (icon != null || iconImage != null, 'Either icon or iconImage must be provided');

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(18);

    return Container(
      decoration: BoxDecoration(color: t.card, borderRadius: radius, border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap as void Function()?,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(children: [

                Container(
                  height: 36, width: 36,
                  decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(11), border: Border.all(color: t.tileBorder, width: 1.5)),
                  child: Center(child: iconImage != null
                      ? Image.asset(iconImage!, height: 19, width: 19, color: t.brandDark)
                      : Icon(icon, size: 19, color: t.brandDark)),
                ),
                const SizedBox(width: 14),

                Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: t.text))),
                const SizedBox(width: 8),

                isButtonActive != null
                    ? ProfileSwitch(value: isButtonActive!, onChanged: () => onTap())
                    : const ProfileChevron(),

              ]),
            ),
          ),
        ),
      ),
    );
  }
}
