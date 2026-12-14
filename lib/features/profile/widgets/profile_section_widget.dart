import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_delivery/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_icons.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// An optional small heading in capitals, then a white rounded card that holds the rows (icon tile, label, switch or arrow),
/// with a thin line between the rows.
class ProfileSectionWidget extends StatelessWidget {
  final String? title;
  final List<Widget> rows;
  const ProfileSectionWidget({super.key, this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      if(title != null && title!.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            title!.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 13, letterSpacing: 0.4, color: t.textSecondary),
          ),
        ),
        const SizedBox(height: 8),
      ],

      Container(
        decoration: BoxDecoration(
          color: t.card, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for(int i = 0; i < rows.length; i++) ...[
            rows[i],
            if(i != rows.length - 1)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 66),
                child: Container(height: 1, color: t.divider),
              ),
          ],
        ]),
      ),

    ]);
  }
}

/// One row of a section: green icon tile on the left, the label (two lines at most), and [trailing] on the right.
/// [danger] gives the red tile and red label used for "Delete account".
class ProfileRowWidget extends StatelessWidget {
  final String icon;
  final String title;
  final Widget trailing;
  final VoidCallback onTap;
  final bool danger;
  const ProfileRowWidget({super.key, required this.icon, required this.title, required this.trailing, required this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Semantics(
      button: true, label: title,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: [

              Container(
                height: 36, width: 36,
                decoration: BoxDecoration(
                  color: danger ? t.danger.withValues(alpha: t.dark ? 0.16 : 0.08) : t.tileBg, borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: danger ? t.dangerBorder : t.tileBorder, width: 1.5),
                ),
                child: Center(child: StrokeIconWidget(icon, size: 19, color: danger ? t.danger : t.brandDark, strokeWidth: 2.1)),
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: danger ? t.danger : t.text)),
              ),
              const SizedBox(width: 8),

              trailing,

            ]),
          ),
        ),
      ),
    );
  }
}

/// The small arrow at the end of a row that opens something. It turns around in right-to-left languages.
class ProfileChevron extends StatelessWidget {
  const ProfileChevron({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Widget arrow = StrokeIconWidget(ProfileIcons.chevron, size: 18, color: t.chevron, strokeWidth: 2.2);
    return Directionality.of(context) == TextDirection.rtl ? Transform.flip(flipX: true, child: arrow) : arrow;
  }
}

/// A round-cornered on / off switch in the app green (the knob moves when [value] changes).
class ProfileSwitch extends StatelessWidget {
  final bool value;
  final VoidCallback onChanged;
  const ProfileSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Transform.scale(
      scale: 0.85,
      child: CupertinoSwitch(
        value: value,
        activeTrackColor: t.brand,
        inactiveTrackColor: t.switchOff,
        onChanged: (_) => onChanged(),
      ),
    );
  }
}

/// The language that is in use, shown on the right of the Language row as a small soft pill with a chevron.
class ProfileLanguagePill extends StatelessWidget {
  const ProfileLanguagePill({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    /// On a very narrow phone only the arrow stays, so the label of the row keeps its room.
    final bool compact = MediaQuery.sizeOf(context).width < 360;

    return GetBuilder<LocalizationController>(builder: (localization) {
      String name = '';
      for(final language in AppConstants.languages) {
        if(language.languageCode == localization.locale.languageCode) {
          name = language.languageName ?? '';
        }
      }

      return Row(mainAxisSize: MainAxisSize.min, children: [
        if(name.isNotEmpty && !compact) ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 110),
          child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: t.textSecondary)),
        ),
        if(!compact) const SizedBox(width: 6),
        const ProfileChevron(),
      ]);
    });
  }
}

/// The quiet "Logout" button (white, red outline) with the app version under it.
class ProfileLogoutWidget extends StatelessWidget {
  final VoidCallback onLogout;
  const ProfileLogoutWidget({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(children: [

      Semantics(
        button: true, label: 'logout'.tr,
        child: Container(
          height: 52, width: double.infinity,
          decoration: BoxDecoration(
            color: t.card, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.dangerBorder), boxShadow: t.cardShadow,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onLogout,
              borderRadius: BorderRadius.circular(16),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                StrokeIconWidget(ProfileIcons.logout, size: 18, color: t.danger, strokeWidth: 1.9),
                const SizedBox(width: 10),
                Flexible(child: Text('logout'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: t.danger))),
              ]),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),

      Text('${'version'.tr}: ${AppConstants.appVersion}', style: robotoRegular.copyWith(fontSize: 12, color: t.versionText)),

    ]);
  }
}
