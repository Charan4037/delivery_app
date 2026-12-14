import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_icons.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The profile card at the top of the Profile tab, centred top to bottom:
///
///   green banner with two faint circles
///        ( round photo, half on the banner, small camera badge )
///        Name
///        4.8 star (Reviews 12)        [ level pill ]
///   [ [child]: the online / offline panel ]
///   --------------------------------------------------
///   phone / e-mail lines (icon, then text)
class ProfileHeroCardWidget extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String phone;
  final String email;
  /// "4.8" and the review text next to the star; both empty = no rating line (delivery orders have none).
  final String rating;
  final String ratingNote;
  /// The delivery man's level (shown as a small amber pill, tap to see the details); empty = hidden.
  final String levelName;
  final VoidCallback? onLevelTap;
  /// Placed under the name (the online / offline panel).
  final Widget? child;
  const ProfileHeroCardWidget({
    super.key, required this.imageUrl, required this.name, this.phone = '', this.email = '', this.rating = '', this.ratingNote = '',
    this.levelName = '', this.onLevelTap, this.child,
  });

  static const double _bannerHeight = 96;
  static const double _avatarSize = 88;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final List<({String icon, String text})> details = [
      if(phone.trim().isNotEmpty) (icon: ProfileIcons.phone, text: phone.trim()),
      if(email.trim().isNotEmpty) (icon: ProfileIcons.mail, text: email.trim()),
    ];

    return Container(
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        /// the banner, with the round photo centred on its lower edge
        Stack(alignment: Alignment.topCenter, children: [
          const Positioned(left: 0, right: 0, top: 0, height: _bannerHeight, child: _Banner()),

          Padding(
            padding: const EdgeInsets.only(top: _bannerHeight - _avatarSize / 2),
            child: _Avatar(t: t, size: _avatarSize, imageUrl: imageUrl),
          ),
        ]),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            Text(
              name, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
              style: robotoBold.copyWith(fontSize: 22, height: 1.2, color: t.text),
            ),

            if(rating.isNotEmpty || levelName.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 8, children: [

                if(rating.isNotEmpty) Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(rating, style: robotoBold.copyWith(fontSize: 14, color: t.text)),
                  const SizedBox(width: 3),
                  const Icon(Icons.star_rounded, color: Color(0xFFF5A524), size: 18),
                  if(ratingNote.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Text(ratingNote, style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted)),
                  ],
                ]),

                if(levelName.isNotEmpty) _LevelPill(t: t, name: levelName, onTap: onLevelTap),

              ]),
            ],

            if(child != null) ...[
              const SizedBox(height: 18),
              child!,
            ],

            /// phone and e-mail: one icon column, one text column
            if(details.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.only(top: 6),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: t.divider))),
                child: Column(children: [
                  for(int i = 0; i < details.length; i++) ...[
                    if(i != 0) const SizedBox(height: 4),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Row(children: [
                        SizedBox(width: 22, child: Center(child: StrokeIconWidget(details[i].icon, size: 18, color: t.neutralIcon))),
                        const SizedBox(width: 12),
                        Expanded(child: Text(
                          details[i].text, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: robotoMedium.copyWith(fontSize: 14, height: 1.3, color: t.text),
                        )),
                      ]),
                    ),
                  ],
                ]),
              ),
            ],

          ]),
        ),

      ]),
    );
  }
}

/// Green banner with two faint circles (white at 6 %).
class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    /// a deeper green in the dark theme, where the bright brand green would glare
    final Color color = t.dark ? Color.lerp(t.brand, Colors.black, 0.45)! : t.brand;
    return CustomPaint(painter: _BannerPainter(color));
  }
}

class _BannerPainter extends CustomPainter {
  final Color color;
  _BannerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    final Paint circle = Paint()..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(Offset(size.width - 36, 12), 66, circle);
    canvas.drawCircle(Offset(24, size.height - 6), 44, circle);
  }

  @override
  bool shouldRepaint(_BannerPainter old) => old.color != color;
}

/// Round photo with a ring in the card colour and a soft shadow; the camera badge on its edge opens the edit-profile page.
class _Avatar extends StatelessWidget {
  final ProfileTokens t;
  final double size;
  final String imageUrl;
  const _Avatar({required this.t, required this.size, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size, width: size,
      child: Stack(children: [

        Container(
          height: size, width: size,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.card, shape: BoxShape.circle,
            boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x2214201A), blurRadius: 10, offset: Offset(0, 3))],
          ),
          child: ClipOval(child: CustomImageWidget(image: imageUrl, height: size - 8, width: size - 8, fit: BoxFit.cover)),
        ),

        Positioned(
          right: 2, bottom: 2,
          child: Semantics(
            button: true, label: 'edit_profile'.tr,
            child: InkWell(
              onTap: () => Get.toNamed(RouteHelper.getUpdateProfileRoute()),
              customBorder: const CircleBorder(),
              child: Container(
                height: 28, width: 28,
                decoration: BoxDecoration(
                  color: t.dark ? const Color(0xFF2A332E) : const Color(0xFF14201A), shape: BoxShape.circle,
                  border: Border.all(color: t.card, width: 2),
                ),
                child: const Center(child: StrokeIconWidget(ProfileIcons.camera, size: 13, color: Colors.white)),
              ),
            ),
          ),
        ),

      ]),
    );
  }
}

/// The level name in a soft amber pill with a small medal; a tap opens the level details.
class _LevelPill extends StatelessWidget {
  final ProfileTokens t;
  final String name;
  final VoidCallback? onTap;
  const _LevelPill({required this.t, required this.name, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null, label: name,
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220, minHeight: 32),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: t.badgeWarnBg, borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              StrokeIconWidget(ProfileIcons.award, size: 16, color: t.badgeWarnText, strokeWidth: 2),
              const SizedBox(width: 6),
              Flexible(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 13, color: t.badgeWarnText))),
            ]),
          ),
        ),
      ),
    );
  }
}
