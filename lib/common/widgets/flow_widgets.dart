import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// Small building blocks shared by the sign-in, registration, password, language, business-plan and subscription pages and
/// sheets, so they all have the look of the Home / Reports / Wallet pages: white rounded cards with a thin border and a light
/// shadow on the soft green-grey page, soft green icon tiles, soft pills and tidy bottom sheets.

/// A white rounded card (radius 18, thin border, light shadow). Pass [onTap] to make the whole card tappable.
class FlowCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final bool shadow;
  final VoidCallback? onTap;
  const FlowCard({
    super.key, required this.child, this.padding = const EdgeInsets.all(16), this.margin, this.radius = 18,
    this.color, this.borderColor, this.borderWidth = 1, this.shadow = true, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius r = BorderRadius.circular(radius);
    final Widget box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? t.card, borderRadius: r,
        border: Border.all(color: borderColor ?? t.cardBorder, width: borderWidth),
        boxShadow: shadow ? t.cardShadow : null,
      ),
      child: child,
    );

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: onTap == null ? box : Material(
        color: color ?? t.card, borderRadius: r,
        child: InkWell(onTap: onTap, borderRadius: r, child: box),
      ),
    );
  }
}

/// The rounded square with a soft green tint and an icon in it.
class FlowIconTile extends StatelessWidget {
  final IconData icon;
  final double size;
  final bool round;
  const FlowIconTile({super.key, required this.icon, this.size = 44, this.round = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Container(
      height: size, width: size,
      decoration: BoxDecoration(
        color: t.tileBg, border: Border.all(color: t.tileBorder),
        shape: round ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: round ? null : BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size * 0.5, color: t.brandDark),
    );
  }
}

enum FlowTone { green, amber, red, blue, neutral }

/// A soft rounded pill for a status or a count.
class FlowPill extends StatelessWidget {
  final String label;
  final FlowTone tone;
  const FlowPill({super.key, required this.label, this.tone = FlowTone.green});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color bg;
    final Color fg;
    switch(tone) {
      case FlowTone.green:
        bg = t.tileBg; fg = t.brandDark;
        break;
      case FlowTone.amber:
        bg = t.badgeWarnBg; fg = t.badgeWarnText;
        break;
      case FlowTone.red:
        bg = t.danger.withValues(alpha: t.dark ? 0.18 : 0.1); fg = t.danger;
        break;
      case FlowTone.blue:
        bg = t.dark ? const Color(0xFF4C6EF5).withValues(alpha: 0.2) : const Color(0xFFEAF0FD);
        fg = t.dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9);
        break;
      case FlowTone.neutral:
        bg = t.neutralTileBg; fg = t.textSecondary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 12.5, color: fg)),
    );
  }
}

/// The small grey bar at the top of a bottom sheet.
class FlowSheetHandle extends StatelessWidget {
  const FlowSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Center(child: Container(
      height: 4, width: 40,
      decoration: BoxDecoration(color: t.dark ? Colors.white.withValues(alpha: 0.25) : const Color(0xFFCBD3CE), borderRadius: BorderRadius.circular(4)),
    ));
  }
}

/// The body of a bottom sheet: rounded top (24), the drag handle, then [child]. The sheet size follows [child]; scrolling is up
/// to the child.
class FlowSheet extends StatelessWidget {
  final Widget child;
  final bool handle;
  const FlowSheet({super.key, required this.child, this.handle = true});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: t.cardBorder)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if(handle) const Padding(padding: EdgeInsets.only(top: 12, bottom: 4), child: FlowSheetHandle()),
        Flexible(child: child),
      ]),
    );
  }
}

/// The strip at the bottom of a page or sheet that holds the main button(s): same surface as the cards, a thin line on top.
class FlowActionBar extends StatelessWidget {
  final Widget child;
  const FlowActionBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Container(
      decoration: BoxDecoration(color: t.card, border: Border(top: BorderSide(color: t.cardBorder))),
      child: SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: child)),
    );
  }
}

/// A round radio mark: empty ring, or a green disc with a tick when [selected].
class FlowRadio extends StatelessWidget {
  final bool selected;
  final double size;
  const FlowRadio({super.key, required this.selected, this.size = 22});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: size, width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle, color: selected ? t.brand : Colors.transparent,
        border: Border.all(color: selected ? t.brand : t.neutralTileBorder, width: 1.6),
      ),
      child: selected ? Icon(Icons.check_rounded, size: size * 0.7, color: Colors.white) : null,
    );
  }
}

/// A choice in a list (a payment method, a plan): radio mark on the left, [child] in the middle, optional [trailing] on the right.
/// The chosen one gets a soft green fill and a green border.
class FlowChoiceTile extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  const FlowChoiceTile({
    super.key, required this.selected, required this.onTap, required this.child, this.trailing,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius r = BorderRadius.circular(16);
    final Color bg = selected ? (t.dark ? t.brand.withValues(alpha: 0.12) : const Color(0xFFF1F9F4)) : t.card;

    return Semantics(
      button: true, selected: selected,
      child: Material(
        color: bg, borderRadius: r,
        child: InkWell(
          onTap: onTap, borderRadius: r,
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: bg, borderRadius: r,
              border: Border.all(color: selected ? t.brand : t.cardBorder, width: selected ? 1.6 : 1),
            ),
            child: Row(children: [
              FlowRadio(selected: selected),
              const SizedBox(width: 12),
              Expanded(child: child),
              if(trailing != null) ...[const SizedBox(width: 10), trailing!],
            ]),
          ),
        ),
      ),
    );
  }
}

/// A bold section title, with an optional [trailing] widget on the right (a tooltip icon, a pill).
class FlowSectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  const FlowSectionTitle({super.key, required this.text, this.trailing, this.padding = const EdgeInsets.only(bottom: 10)});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Padding(
      padding: padding,
      child: Row(children: [
        Flexible(child: Text(text, style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text))),
        if(trailing != null) ...[const SizedBox(width: 8), trailing!],
      ]),
    );
  }
}

/// A "label ... value" line, used for the details of a transaction or a bill.
class FlowInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const FlowInfoRow({super.key, required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Flexible(flex: 4, child: Text(label, style: robotoRegular.copyWith(fontSize: 14, height: 1.3, color: t.textMuted))),
      const SizedBox(width: 12),
      Expanded(flex: 5, child: Text(
        value, textAlign: TextAlign.end,
        style: (bold ? robotoBold : robotoMedium).copyWith(fontSize: 14, height: 1.3, color: t.text),
      )),
    ]);
  }
}

/// The big button (52 high, radius 14, app green) with a label that shrinks instead of overflowing when it is long or the phone's
/// text size is large. Same look as CustomButtonWidget; use it where the label can be a whole sentence.
class FlowButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? textColor;
  final bool bordered;
  final Color? borderColor;
  final double fontSize;
  const FlowButton({super.key, required this.label, required this.onPressed, this.color, this.textColor, this.bordered = false, this.borderColor, this.fontSize = 16});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final BorderRadius r = BorderRadius.circular(14);
    final Color bg = onPressed == null ? theme.disabledColor.withValues(alpha: 0.6) : (color ?? theme.primaryColor);

    return Material(
      color: bg, borderRadius: r,
      child: InkWell(
        onTap: onPressed, borderRadius: r,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: bordered ? BoxDecoration(borderRadius: r, border: Border.all(color: borderColor ?? theme.disabledColor.withValues(alpha: 0.5))) : null,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, maxLines: 1, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: fontSize, color: textColor ?? theme.cardColor)),
          ),
        ),
      ),
    );
  }
}
