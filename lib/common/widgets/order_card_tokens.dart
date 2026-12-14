import 'package:flutter/material.dart';

/// Colours of the order card, taken from the "Order card A – refined" design. Light theme uses the design's
/// exact values; the dark theme keeps the same structure with tones that read on a dark background.
class OrderCardColors {
  final bool dark;
  final Color text;        // titles, prices
  final Color muted;       // "Placed today ...", "7 items ..."
  final Color mutedSoft;   // "1 × ₹180"
  final Color card;
  final Color header;      // the tinted band on top
  final Color headerLine;
  final Color border;
  final Color dash;        // dashed line above the total
  final Color green;       // main button, "+2 more items"
  final Color red;         // Cancel
  final Color cancelBorder;
  final Color chip;        // COD / PAID ONLINE
  final Color chipText;
  final Color badgeBorder; // the ×2 badge on a photo
  final Color moreBackground;
  final Color veg;
  final Color nonVeg;

  const OrderCardColors._({
    required this.dark, required this.text, required this.muted, required this.mutedSoft, required this.card,
    required this.header, required this.headerLine, required this.border, required this.dash, required this.green,
    required this.red, required this.cancelBorder, required this.chip, required this.chipText,
    required this.badgeBorder, required this.moreBackground, required this.veg, required this.nonVeg,
  });

  factory OrderCardColors.of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if(theme.brightness == Brightness.dark) {
      final Color text = theme.textTheme.bodyLarge?.color ?? Colors.white;
      return OrderCardColors._(
        dark: true, text: text, muted: text.withValues(alpha: 0.65), mutedSoft: text.withValues(alpha: 0.55),
        card: theme.cardColor, header: Colors.white.withValues(alpha: 0.04), headerLine: Colors.white.withValues(alpha: 0.08),
        border: Colors.white.withValues(alpha: 0.1), dash: Colors.white.withValues(alpha: 0.18),
        green: theme.primaryColor, red: const Color(0xFFFF7A6E), cancelBorder: const Color(0xFFFF7A6E).withValues(alpha: 0.5),
        chip: Colors.white.withValues(alpha: 0.1), chipText: text.withValues(alpha: 0.9),
        badgeBorder: Colors.white.withValues(alpha: 0.25), moreBackground: Colors.white.withValues(alpha: 0.05),
        veg: const Color(0xFF4CC26B), nonVeg: const Color(0xFFFF7A6E),
      );
    }
    return const OrderCardColors._(
      dark: false, text: Color(0xFF0F1A14), muted: Color(0xFF5B6B62), mutedSoft: Color(0xFF6B7A72), card: Color(0xFFFFFFFF),
      header: Color(0xFFF8FAF9), headerLine: Color(0xFFEEF2EF), border: Color(0xFFDAE3DD), dash: Color(0xFFDFE6E1),
      green: Color(0xFF1F7A45), red: Color(0xFFB42318), cancelBorder: Color(0xFFE6C6C1),
      chip: Color(0xFFEEF2EF), chipText: Color(0xFF26332C), badgeBorder: Color(0xFFDCE3DF), moreBackground: Color(0xFFFAFBFA),
      veg: Color(0xFF2E8B3E), nonVeg: Color(0xFFB5341E),
    );
  }

  /// The card's shadow (design: 0 1px 2px + 0 12px 32px).
  List<BoxShadow> get shadow => dark ? const [] : const [
    BoxShadow(color: Color(0x14101814), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x1A101814), blurRadius: 28, offset: Offset(0, 10)),
  ];
}

/// The colours of one order status, from the design "Order cards - final status colours":
///  - the card header is a diagonal gradient ([from] -> [to]) with white text, and a white badge with [badgeText];
///  - the main button is a soft tint of the same hue: [buttonBackground], [buttonBorder] and dark [buttonText];
///  - [subtle] is the softer line under the order number.
class OrderStatusStyle {
  final Color from;
  final Color to;
  final Color badgeText;
  final Color subtle;
  final Color buttonBackground;
  final Color buttonBorder;
  final Color buttonText;
  const OrderStatusStyle({
    required this.from, required this.to, required this.badgeText, required this.subtle,
    required this.buttonBackground, required this.buttonBorder, required this.buttonText,
  });

  LinearGradient get gradient => LinearGradient(colors: [from, to], begin: Alignment.topLeft, end: Alignment.bottomRight);

  static const OrderStatusStyle pending = OrderStatusStyle(
    from: Color(0xFFF59E0B), to: Color(0xFFD97706), badgeText: Color(0xFFB45309), subtle: Color(0xFFFFF3D6),
    /// the Accept order button: a light ORANGE (a tint of the header's own orange) so it matches the header - the file's pale cream looked yellow next to it
    buttonBackground: Color(0xFFFDE7C0), buttonBorder: Color(0xFFF9BE63), buttonText: Color(0xFF92400E));
  static const OrderStatusStyle confirmed = OrderStatusStyle(
    from: Color(0xFF3B82F6), to: Color(0xFF1D4ED8), badgeText: Color(0xFF1D4ED8), subtle: Color(0xFFDCE8FF),
    buttonBackground: Color(0xFFDBEAFE), buttonBorder: Color(0xFFB7D0FB), buttonText: Color(0xFF1E40AF));
  static const OrderStatusStyle cooking = OrderStatusStyle(
    from: Color(0xFFF97316), to: Color(0xFFC2410C), badgeText: Color(0xFFC2410C), subtle: Color(0xFFFFE4D1),
    buttonBackground: Color(0xFFFFEDD5), buttonBorder: Color(0xFFFDC9A0), buttonText: Color(0xFF9A3412));
  static const OrderStatusStyle handover = OrderStatusStyle(
    from: Color(0xFF8B5CF6), to: Color(0xFF6D28D9), badgeText: Color(0xFF6D28D9), subtle: Color(0xFFEDE5FF),
    buttonBackground: Color(0xFFEDE9FE), buttonBorder: Color(0xFFD3C6FB), buttonText: Color(0xFF5B21B6));
  static const OrderStatusStyle delivered = OrderStatusStyle(
    from: Color(0xFF22C55E), to: Color(0xFF15803D), badgeText: Color(0xFF15803D), subtle: Color(0xFFDCF7E5),
    buttonBackground: Color(0xFFDCFCE7), buttonBorder: Color(0xFFB4EAC6), buttonText: Color(0xFF166534));
  /// Not in the design: on the way (sky blue) and anything else, e.g. cancelled / failed (red), follow the same recipe.
  static const OrderStatusStyle onTheWay = OrderStatusStyle(
    from: Color(0xFF0EA5E9), to: Color(0xFF0369A1), badgeText: Color(0xFF0369A1), subtle: Color(0xFFDDF3FF),
    buttonBackground: Color(0xFFE0F2FE), buttonBorder: Color(0xFFB6E0F7), buttonText: Color(0xFF075985));
  static const OrderStatusStyle other = OrderStatusStyle(
    from: Color(0xFFEF4444), to: Color(0xFFB42318), badgeText: Color(0xFFB42318), subtle: Color(0xFFFFE3E0),
    buttonBackground: Color(0xFFFEF2F2), buttonBorder: Color(0xFFF5C2C0), buttonText: Color(0xFFB42318));

  static OrderStatusStyle of(String? status, {bool dark = false}) {
    final OrderStatusStyle light;
    switch(status) {
      case 'pending':
        light = pending;
        break;
      case 'confirmed':
      case 'accepted':
        light = confirmed;
        break;
      case 'processing':
      case 'cooking':               // the tab's own name on Home
        light = cooking;
        break;
      case 'handover':
      case 'ready_for_handover':    // the tab's own name on Home
        light = handover;
        break;
      case 'picked_up':
      case 'food_on_the_way':       // the tab's own name on Home
        light = onTheWay;
        break;
      case 'delivered':
        light = delivered;
        break;
      default:
        light = other;
    }
    if(!dark) {
      return light;
    }
    /// dark theme: the same gradient a little deeper; the soft button becomes a deep tint of the hue with light text
    return OrderStatusStyle(
      from: Color.lerp(light.from, Colors.black, 0.22)!,
      to: Color.lerp(light.to, Colors.black, 0.22)!,
      badgeText: light.badgeText,
      subtle: light.subtle,
      buttonBackground: light.from.withValues(alpha: 0.22),
      buttonBorder: light.from.withValues(alpha: 0.55),
      buttonText: Color.lerp(light.buttonBorder, Colors.white, 0.35)!,
    );
  }
}
