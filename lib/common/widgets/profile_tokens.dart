import 'package:flutter/material.dart';

/// Colours and sizes of the profile page, taken from the design file (light theme exactly;
/// the dark theme gets matching values derived from the app's dark theme).
class ProfileTokens {
  final bool dark;
  final Color brand;
  final Color page;
  final Color card;
  final Color cardBorder;
  final Color text;
  final Color textSecondary;
  final Color textMuted;
  final Color brandDark;       // icon / label colour on green tiles and chips
  final Color tileBg;
  final Color tileBorder;
  final Color neutralTileBg;
  final Color neutralTileBorder;
  final Color neutralIcon;
  final Color chevron;
  final Color divider;
  final Color statusOpenBg;
  final Color statusOpenDot;
  final Color statusClosedBg;
  final Color statusClosedDot;
  final Color switchOff;
  final Color planCard;
  final Color planSubtitle;
  final Color planAccent;
  final Color danger;
  final Color dangerBorder;
  final Color versionText;
  final Color badgeWarnBg;
  final Color badgeWarnText;

  const ProfileTokens._({
    required this.dark, required this.brand, required this.page, required this.card, required this.cardBorder, required this.text,
    required this.textSecondary, required this.textMuted, required this.brandDark, required this.tileBg, required this.tileBorder,
    required this.neutralTileBg, required this.neutralTileBorder, required this.neutralIcon, required this.chevron, required this.divider,
    required this.statusOpenBg, required this.statusOpenDot, required this.statusClosedBg, required this.statusClosedDot,
    required this.switchOff, required this.planCard, required this.planSubtitle, required this.planAccent, required this.danger,
    required this.dangerBorder, required this.versionText, required this.badgeWarnBg, required this.badgeWarnText,
  });

  static ProfileTokens of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if(theme.brightness == Brightness.dark) {
      final Color brand = theme.primaryColor;
      return ProfileTokens._(
        dark: true, brand: brand, page: theme.scaffoldBackgroundColor, card: theme.cardColor,
        cardBorder: Colors.white.withValues(alpha: 0.12), text: Colors.white, textSecondary: Colors.white.withValues(alpha: 0.78),
        textMuted: Colors.white.withValues(alpha: 0.6), brandDark: brand, tileBg: brand.withValues(alpha: 0.16),
        tileBorder: brand.withValues(alpha: 0.4), neutralTileBg: Colors.white.withValues(alpha: 0.08),
        neutralTileBorder: Colors.white.withValues(alpha: 0.18), neutralIcon: Colors.white.withValues(alpha: 0.85),
        chevron: Colors.white.withValues(alpha: 0.5), divider: Colors.white.withValues(alpha: 0.1),
        statusOpenBg: brand.withValues(alpha: 0.14), statusOpenDot: brand, statusClosedBg: Colors.white.withValues(alpha: 0.06),
        statusClosedDot: const Color(0xFF8A948E), switchOff: const Color(0xFF4A524D), planCard: const Color(0xFF1E2822),
        planSubtitle: const Color(0xFFC9D3CD), planAccent: const Color(0xFFF5C451), danger: const Color(0xFFFF7A6E),
        dangerBorder: const Color(0xFFFF7A6E).withValues(alpha: 0.4), versionText: Colors.white.withValues(alpha: 0.5),
        badgeWarnBg: const Color(0xFF4A3414), badgeWarnText: const Color(0xFFF5C451),
      );
    }
    return const ProfileTokens._(
      dark: false, brand: Color(0xFF1F7A45), page: Color(0xFFF3F6F4), card: Color(0xFFFFFFFF), cardBorder: Color(0xFFDCE4DF),
      text: Color(0xFF0F1A14), textSecondary: Color(0xFF3D4B43), textMuted: Color(0xFF5B6B62), brandDark: Color(0xFF176B3A),
      tileBg: Color(0xFFE3F1E8), tileBorder: Color(0xFFBFDCC9), neutralTileBg: Color(0xFFEEF1EF), neutralTileBorder: Color(0xFFCBD3CE),
      neutralIcon: Color(0xFF26332C), chevron: Color(0xFF6F7E76), divider: Color(0xFFE2E8E4), statusOpenBg: Color(0xFFEEF7F1),
      statusOpenDot: Color(0xFF1F9D55), statusClosedBg: Color(0xFFF4F4F2), statusClosedDot: Color(0xFF8A948E), switchOff: Color(0xFFC5CCC8),
      planCard: Color(0xFF14201A), planSubtitle: Color(0xFFC9D3CD), planAccent: Color(0xFFF5C451), danger: Color(0xFFB42318),
      dangerBorder: Color(0xFFF1C9C4), versionText: Color(0xFF6B7A72), badgeWarnBg: Color(0xFFFDEBD3), badgeWarnText: Color(0xFF9A4A06),
    );
  }

  /// The track of a tab switch (sliding segments): a soft fill with no outline; the chosen chip is solid green.
  Color get segmentTrack => dark ? Colors.white.withValues(alpha: 0.09) : const Color(0xFFE7ECE9);
  List<BoxShadow> get segmentChipShadow => dark ? const [] : const [BoxShadow(color: Color(0x401F7A45), blurRadius: 8, offset: Offset(0, 3))];

  /// Card shadow: 0 1px 3px rgba(20,32,26,0.06)
  List<BoxShadow> get cardShadow => dark ? const [] : const [BoxShadow(color: Color(0x0F14201A), blurRadius: 3, offset: Offset(0, 1))];
}
