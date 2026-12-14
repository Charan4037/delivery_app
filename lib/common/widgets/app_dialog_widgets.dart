import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// Colours of the dialogs, in the same language as the Home page cards: white (black in dark mode) rounded sheet with a thin
/// border, a soft grey for inputs and the quiet button, the app green for the main action, red for danger.
class AppDialogColors {
  final bool dark;
  final Color text;
  final Color muted;
  final Color sheet;
  final Color surface;   // input background, quiet button
  final Color line;      // thin borders
  final Color green;
  final Color red;
  final Color redSoft;   // tinted circle behind a warning icon, quiet danger button

  const AppDialogColors._({
    required this.dark, required this.text, required this.muted, required this.sheet, required this.surface,
    required this.line, required this.green, required this.red, required this.redSoft,
  });

  factory AppDialogColors.of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if(theme.brightness == Brightness.dark) {
      final Color text = theme.textTheme.bodyLarge?.color ?? Colors.white;
      return AppDialogColors._(
        dark: true, text: text, muted: text.withValues(alpha: 0.7), sheet: theme.cardColor, surface: Colors.white.withValues(alpha: 0.08),
        line: Colors.white.withValues(alpha: 0.12), green: theme.primaryColor, red: const Color(0xFFFF7A6E),
        redSoft: const Color(0xFFFF7A6E).withValues(alpha: 0.16),
      );
    }
    return const AppDialogColors._(
      dark: false, text: Color(0xFF0F1A14), muted: Color(0xFF5B6B62), sheet: Color(0xFFFFFFFF), surface: Color(0xFFF1F4F2),
      line: Color(0xFFE3E9E5), green: Color(0xFF1F7A45), red: Color(0xFFB42318), redSoft: Color(0xFFFEF2F2),
    );
  }
}

/// The sheet every dialog sits on: rounded 24, thin border, soft shadow, never wider than [maxWidth].
class AppDialogShell extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;
  const AppDialogShell({super.key, required this.child, this.maxWidth = 420, this.padding = const EdgeInsets.fromLTRB(22, 26, 22, 22)});

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);
    return Dialog(
      backgroundColor: c.sheet,
      surfaceTintColor: Colors.transparent,
      elevation: c.dark ? 0 : 12,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: c.line)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: Padding(padding: padding, child: child)),
    );
  }
}

/// The round tinted badge on top of a dialog, with the dialog's picture ([image], an asset) or an [icon] inside.
class AppDialogIconBubble extends StatelessWidget {
  final String? image;
  final IconData? icon;
  final double size;
  final AppDialogTone tone;
  const AppDialogIconBubble({super.key, this.image, this.icon, this.size = 76, this.tone = AppDialogTone.danger});

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);
    final bool info = tone == AppDialogTone.info;
    final Color tint = info ? (c.dark ? c.green.withValues(alpha: 0.18) : const Color(0xFFE3F1E8)) : (c.dark ? c.redSoft : const Color(0xFFFFEFEA));
    final Color iconColor = info ? c.green : c.red;
    return Container(
      width: size, height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
      child: image != null
          ? Image.asset(image!, width: size * 0.46, height: size * 0.46)
          : Icon(icon ?? Icons.priority_high_rounded, size: size * 0.46, color: iconColor),
    );
  }
}

/// [danger] = pale red badge (warnings, log out, delete), [info] = soft green badge (notices, permissions, success).
enum AppDialogTone { danger, info }

/// Title and text under the badge: bold title in the normal text colour, softer description.
class AppDialogTexts extends StatelessWidget {
  final String? title;
  final String description;
  final String? note;
  const AppDialogTexts({super.key, this.title, required this.description, this.note});

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if(title != null && title!.isNotEmpty) ...[
        Text(title!, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: c.text)),
        const SizedBox(height: 8),
      ],
      Text(description, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: c.muted)),
      if(note != null && note!.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text('[$note]', textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 13, height: 1.4, color: c.muted)),
      ],
    ]);
  }
}

enum AppDialogButtonKind { primary, quiet, danger, dangerQuiet }

/// 46 px high, radius 14 - the same buttons as the order cards. primary = app green, quiet = soft grey, danger = red,
/// dangerQuiet = pale red with red text.
class AppDialogButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final AppDialogButtonKind kind;
  const AppDialogButton({super.key, required this.label, required this.onTap, this.kind = AppDialogButtonKind.primary});

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);
    final BorderRadius radius = BorderRadius.circular(14);
    final Color background;
    final Color foreground;
    Border? border;
    List<BoxShadow>? shadow;
    switch(kind) {
      case AppDialogButtonKind.primary:
        background = c.green; foreground = Colors.white;
        shadow = c.dark ? null : [BoxShadow(color: c.green.withValues(alpha: 0.28), blurRadius: 10, offset: const Offset(0, 4))];
        break;
      case AppDialogButtonKind.danger:
        background = c.dark ? const Color(0xFFD64545) : c.red; foreground = Colors.white;
        shadow = c.dark ? null : [BoxShadow(color: c.red.withValues(alpha: 0.28), blurRadius: 10, offset: const Offset(0, 4))];
        break;
      case AppDialogButtonKind.dangerQuiet:
        background = c.redSoft; foreground = c.red; border = Border.all(color: c.red.withValues(alpha: 0.35), width: 1.2);
        break;
      case AppDialogButtonKind.quiet:
        background = c.surface; foreground = c.text; border = Border.all(color: c.line);
        break;
    }

    /// Container draws the box, the transparent Material + InkWell inside it show the tap ripple.
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      decoration: BoxDecoration(color: background, borderRadius: radius, border: border, boxShadow: shadow),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: const BoxConstraints(minHeight: 46),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 15, color: foreground)),
            ),
          ),
        ),
      ),
    );
  }
}

/// A spinner in the green of the app, shown in place of the buttons while something is being saved.
class AppDialogBusy extends StatelessWidget {
  const AppDialogBusy({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: Center(child: SizedBox(
        height: 26, width: 26,
        child: CircularProgressIndicator(strokeWidth: 3, color: AppDialogColors.of(context).green),
      )),
    );
  }
}
