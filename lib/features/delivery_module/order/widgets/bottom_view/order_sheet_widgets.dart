import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// Small building blocks shared by the action panel at the bottom of the order page and by the sheets / dialogs it opens
/// (verify delivery, collect money, cancellation, return date), so all of them look the same: white (black in dark mode) rounded
/// surfaces with a thin border, a soft green badge, bold titles and muted secondary text.

/// The rounded bottom sheet of the order flow: drag handle, optional title with a close button, a scrolling body and an optional
/// footer (the buttons) that stays in view. Never wider than 520 and never taller than the room it is given, so it works on a
/// small phone, in landscape and on a tablet.
///
/// The keyboard is NOT handled here: sheets opened with Get.bottomSheet / showCustomBottomSheet are already lifted above it by
/// GetX, and the body scrolls inside the room that is left.
class OrderSheetFrame extends StatelessWidget {
  final Widget body;
  final Widget? footer;
  final String? title;
  final VoidCallback? onClose;
  final bool showHandle;
  const OrderSheetFrame({super.key, required this.body, this.footer, this.title, this.onClose, this.showHandle = true});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Align(
      alignment: Alignment.bottomCenter, heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: t.cardBorder)),
          ),
          child: SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

              /// the small grey bar on top
              if(showHandle) Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
                child: Center(child: Container(
                  height: 4, width: 40,
                  decoration: BoxDecoration(color: t.dark ? Colors.white.withValues(alpha: 0.25) : const Color(0xFFCBD3CE), borderRadius: BorderRadius.circular(2)),
                )),
              ),

              /// title and close button
              if(title != null || onClose != null) Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 8, 0),
                child: Row(children: [
                  Expanded(child: Text(
                    title ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: robotoBold.copyWith(fontSize: 18, height: 1.25, color: t.text),
                  )),
                  if(onClose != null) IconButton(
                    onPressed: onClose, visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.close_rounded, size: 22, color: t.textMuted),
                  ),
                ]),
              ),

              /// the body scrolls when it does not fit
              Flexible(child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: body,
              )),

              /// the buttons, always in view, with a thin line above them
              if(footer != null) Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: t.divider))),
                child: footer,
              ),

            ]),
          ),
        ),
      ),
    );
  }
}

/// The panel at the bottom of the order page that holds the swipe button / main buttons: the card surface, rounded top, a thin
/// border and a soft shadow above it. The content is centred and never wider than 520.
class OrderActionPanel extends StatelessWidget {
  final Widget child;
  const OrderActionPanel({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 14, 16, 14 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: t.cardBorder)),
        boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x1A14201A), blurRadius: 16, offset: Offset(0, -4))],
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: child),
      ),
    );
  }
}

/// A 52 px soft button: [danger] = pale red with red text and a red outline (Cancel), otherwise a neutral grey one. The label
/// shrinks instead of overflowing.
class OrderSoftButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool danger;
  const OrderSoftButton({super.key, required this.label, required this.onTap, this.danger = true});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(14);
    final Color background = danger ? (t.dark ? t.danger.withValues(alpha: 0.14) : const Color(0xFFFEF2F2)) : t.neutralTileBg;
    final Color border = danger ? (t.dark ? t.danger.withValues(alpha: 0.5) : t.dangerBorder) : t.neutralTileBorder;

    return Material(
      color: background, borderRadius: radius,
      child: InkWell(
        onTap: onTap, borderRadius: radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: border, width: 1.4)),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, maxLines: 1, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 16, color: danger ? t.danger : t.text)),
          ),
        ),
      ),
    );
  }
}

/// A plain note inside the action panel, e.g. "waiting for the order to be processed": soft grey rounded box, icon and text.
class OrderPanelNote extends StatelessWidget {
  final String text;
  final IconData icon;
  const OrderPanelNote({super.key, required this.text, this.icon = Icons.hourglass_top_rounded});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: t.neutralTileBg, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.neutralTileBorder.withValues(alpha: 0.6)),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 20, color: t.textSecondary),
        const SizedBox(width: 10),
        Flexible(child: Text(
          text, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: 14.5, height: 1.3, color: t.textSecondary),
        )),
      ]),
    );
  }
}

/// "Amount to collect from the customer ... 120": a soft green tile with a picture on the left, the label (and an optional
/// second line) in the middle and the amount on the right.
class OrderCollectTile extends StatelessWidget {
  final String? image;
  final String label;
  final String? subLabel;
  final String amount;
  const OrderCollectTile({super.key, this.image, required this.label, this.subLabel, required this.amount});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: t.tileBg, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.tileBorder),
      ),
      child: Row(children: [
        if(image != null) ...[
          Image.asset(image!, width: 22, height: 22),
          const SizedBox(width: 10),
        ],
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13.5, height: 1.3, color: t.text)),
          if(subLabel != null) Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(subLabel!, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12, height: 1.3, color: t.textMuted)),
          ),
        ])),
        const SizedBox(width: 10),
        /// the amount keeps its own width (up to 150) and shrinks only when it is really long; the label gets the rest
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 150),
          child: FittedBox(
            fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd,
            child: Text(amount, maxLines: 1, style: robotoBold.copyWith(fontSize: 17, color: t.brandDark)),
          ),
        ),
      ]),
    );
  }
}

/// The top of a confirmation sheet: round badge with a picture or icon, bold title and a softer description.
class OrderSheetHero extends StatelessWidget {
  final String? image;
  final IconData? icon;
  final AppDialogTone tone;
  final String title;
  final String? description;
  const OrderSheetHero({super.key, this.image, this.icon, this.tone = AppDialogTone.info, required this.title, this.description});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(mainAxisSize: MainAxisSize.min, children: [
      AppDialogIconBubble(image: image, icon: icon, size: 84, tone: tone),
      const SizedBox(height: 16),
      Text(title, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text)),
      if(description != null && description!.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(description!, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: t.textMuted)),
      ],
    ]);
  }
}

/// "Order amount: 120": a label on the left and the amount in green on the right, in a soft rounded tile.
class OrderAmountTile extends StatelessWidget {
  final String label;
  final String amount;
  const OrderAmountTile({super.key, required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: t.tileBg, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.tileBorder),
      ),
      child: Row(children: [
        Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14.5, height: 1.3, color: t.textSecondary))),
        const SizedBox(width: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 170),
          child: FittedBox(
            fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd,
            child: Text(amount, maxLines: 1, style: robotoBold.copyWith(fontSize: 20, color: t.brandDark)),
          ),
        ),
      ]),
    );
  }
}

/// A quiet text button under the main button ("continue delivery", "cancel delivery").
class OrderTextLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool danger;
  const OrderTextLink({super.key, required this.label, required this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity, constraints: const BoxConstraints(minHeight: 44),
        alignment: Alignment.center, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          label, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: 15, color: danger ? t.danger : t.textSecondary),
        ),
      ),
    );
  }
}

/// The four boxes for a one-time code. The boxes shrink on a narrow phone so they always fit, and are never bigger than 56.
class OrderOtpField extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final int length;
  const OrderOtpField({super.key, required this.onChanged, this.length = 4});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    const double gap = 10;

    return LayoutBuilder(builder: (context, box) {
      final double available = box.maxWidth.isFinite ? box.maxWidth : 280;
      final double size = ((available - gap * (length - 1)) / length).clamp(36.0, 56.0);
      final Color fill = t.dark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF6F8F7);

      return Center(
        child: SizedBox(
          width: size * length + gap * (length - 1),
          child: PinCodeTextField(
            length: length,
            appContext: context,
            keyboardType: TextInputType.number,
            animationType: AnimationType.slide,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            cursorColor: t.brand,
            textStyle: robotoBold.copyWith(fontSize: 22, color: t.text),
            pinTheme: PinTheme(
              shape: PinCodeFieldShape.box,
              fieldHeight: size * 1.08,
              fieldWidth: size,
              borderWidth: 1.2,
              activeBorderWidth: 1.2,
              selectedBorderWidth: 2,
              inactiveBorderWidth: 1.2,
              borderRadius: BorderRadius.circular(14),
              selectedColor: t.brand,
              inactiveColor: t.neutralTileBorder,
              activeColor: t.brand.withValues(alpha: 0.7),
              selectedFillColor: t.card,
              inactiveFillColor: fill,
              activeFillColor: fill,
            ),
            animationDuration: const Duration(milliseconds: 300),
            backgroundColor: Colors.transparent,
            enableActiveFill: true,
            onChanged: onChanged,
            beforeTextPaste: (text) => true,
          ),
        ),
      );
    });
  }
}
