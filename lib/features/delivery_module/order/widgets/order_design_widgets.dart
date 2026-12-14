import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/order_card_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/screens/order_status.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// Small building blocks shared by the order pages (My Orders, the order cards, Order Details, the request list and the
/// location cards), so they all wear the same look as the Vendor app: white rounded cards with a thin border, a status-coloured
/// gradient header with a white status pill, tinted action buttons and a sliding two-tab switch.

/// Little helpers for texts that several order widgets need.
class OrderUi {
  const OrderUi._();

  /// The words of an order status ("Picked up", "Delivered" ...).
  static String statusText(String? status) => status == null ? '' : getOrderStatus(status);

  /// How the order is paid, as the delivery man should read it. [detailed] also names the wallet and offline payments.
  static String paymentText(String? method, {bool detailed = false}) {
    if(method == 'cash_on_delivery') {
      return 'cod'.tr;
    }
    if(method == 'partial_payment') {
      return 'partially_pay'.tr;
    }
    if(detailed && method == 'wallet') {
      return 'wallet'.tr;
    }
    if(detailed && method == 'offline_payment') {
      return 'offline_payment'.tr;
    }
    return 'digitally_paid'.tr;
  }

  /// A date from the server as "27 Nov 2026  8:28 AM"; empty when the server sent nothing usable (never throws).
  static String dateText(String? stamp) {
    if(stamp == null || stamp.isEmpty) {
      return '';
    }
    try {
      return DateConverterHelper.dateTimeStringToDateTime(stamp);
    } catch (_) {
      return '';
    }
  }

  /// Bottom-row shadow of the cards that sit on the grey page.
  static List<BoxShadow> cardShadow(ProfileTokens t) => t.dark ? const [] : const [
    BoxShadow(color: Color(0x0D101814), blurRadius: 14, offset: Offset(0, 4)),
  ];
}

/// Which kind of order this is - food, grocery, pharmacy, e-commerce store or parcel - so the delivery man can tell at a glance
/// what he is carrying. [type] is the order's module type (or "parcel" for a parcel order).
class OrderModuleKind {
  final IconData icon;
  final String label;
  const OrderModuleKind._(this.icon, this.label);

  static OrderModuleKind of(String? orderType, String? moduleType, {bool prescription = false}) {
    if(orderType == 'parcel' || moduleType == 'parcel') {
      return OrderModuleKind._(Icons.inventory_2_outlined, 'parcel'.tr);
    }
    switch(moduleType) {
      case 'food':
        return OrderModuleKind._(Icons.restaurant_rounded, 'food'.tr);
      case 'grocery':
        return OrderModuleKind._(Icons.shopping_basket_outlined, 'grocery'.tr);
      case 'pharmacy':
        return OrderModuleKind._(prescription ? Icons.description_outlined : Icons.medical_services_outlined, 'pharmacy'.tr);
      case 'ecommerce':
        return OrderModuleKind._(Icons.shopping_bag_outlined, 'e_commerce'.tr);
      default:
        return OrderModuleKind._(Icons.storefront_outlined, (moduleType == null || moduleType.isEmpty) ? 'store'.tr : moduleType.replaceAll('_', ' '));
    }
  }
}

/// A small outlined pill with the order's kind: icon and name ("Food", "Grocery" ...).
class OrderKindPill extends StatelessWidget {
  final OrderModuleKind kind;
  const OrderKindPill({super.key, required this.kind});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.tileBorder)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(kind.icon, size: 14, color: t.brandDark),
        const SizedBox(width: 5),
        Flexible(child: Text(kind.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 12.5, color: t.brandDark))),
      ]),
    );
  }
}

/// The bottom edge of a [curved] order header: flat on the left, then it sweeps up on the right, under the status pill.
class _HeaderCurveClipper extends CustomClipper<Path> {
  const _HeaderCurveClipper();

  @override
  Path getClip(Size size) {
    final double w = size.width, h = size.height;
    final double lift = (h * 0.22).clamp(8.0, 16.0);
    return Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h - lift)
      ..cubicTo(w - 22, h - lift, w * 0.80, h - 2, w * 0.66, h)
      ..lineTo(0, h)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// The status as a white pill with a coloured dot (it sits on the gradient header).
class OrderStatusPill extends StatelessWidget {
  final String? status;
  final OrderStatusStyle style;
  final double maxWidth;
  const OrderStatusPill({super.key, required this.status, required this.style, this.maxWidth = 150});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(height: 6, width: 6, decoration: BoxDecoration(color: style.badgeText, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Flexible(child: Text(
            OrderUi.statusText(status), maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 12, color: style.badgeText),
          )),
        ]),
      ),
    );
  }
}

/// The coloured top of an order card: title on the left, the status pill on the right, an optional line under the title.
/// With [curved] the bottom edge sweeps up on the right, and [titleIcon] / [subtitleIcon] put a small icon before each line.
class OrderCardHeader extends StatelessWidget {
  final String title;
  final String? status;
  final String? subtitle;
  final bool curved;
  final IconData? titleIcon;
  final IconData? subtitleIcon;
  const OrderCardHeader({super.key, required this.title, required this.status, this.subtitle, this.curved = false, this.titleIcon, this.subtitleIcon});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final OrderStatusStyle style = OrderStatusStyle.of(status, dark: t.dark);

    final Widget header = Container(
      padding: EdgeInsets.fromLTRB(16, 14, 16, curved ? 22 : 14),
      decoration: BoxDecoration(gradient: style.gradient),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          if(titleIcon != null) ...[Icon(titleIcon, size: 20, color: Colors.white), const SizedBox(width: 8)],
          Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: Colors.white))),
          const SizedBox(width: 10),
          OrderStatusPill(status: status, style: style),
        ]),
        if(subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            if(subtitleIcon != null) ...[Icon(subtitleIcon, size: 15, color: style.subtle), const SizedBox(width: 6)],
            Expanded(child: Text(subtitle!, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.3, color: style.subtle))),
          ]),
        ],
      ]),
    );

    return curved ? ClipPath(clipper: const _HeaderCurveClipper(), child: header) : header;
  }
}

/// The big coloured top of the order details page: what the number is called, the number itself, the live status and a few
/// facts (the schedule, the return date) on a soft white strip.
class OrderStatusHeader extends StatelessWidget {
  final String label;
  final String number;
  final String? status;
  final List<({IconData icon, String label, String value})> lines;
  const OrderStatusHeader({super.key, required this.label, required this.number, required this.status, this.lines = const []});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final OrderStatusStyle style = OrderStatusStyle.of(status, dark: t.dark);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400), curve: Curves.easeOut,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        gradient: style.gradient, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: style.to.withValues(alpha: t.dark ? 0.0 : 0.28), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        /// the number and the status side by side; on a very narrow screen the status drops under the number
        SizedBox(width: double.infinity, child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 8, children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, color: style.subtle)),
              const SizedBox(height: 2),
              Text(number, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 22, height: 1.15, color: Colors.white)),
            ]),
          ),
          OrderStatusPill(status: status, style: style, maxWidth: 170),
        ])),

        if(lines.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              for(int i = 0; i < lines.length; i++) ...[
                if(i > 0) const SizedBox(height: 8),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(lines[i].icon, size: 17, color: Colors.white),
                  const SizedBox(width: 8),
                  Flexible(flex: 4, child: Text(lines[i].label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13, height: 1.25, color: Colors.white))),
                  const SizedBox(width: 10),
                  Flexible(flex: 5, child: Text(
                    lines[i].value, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end,
                    style: robotoBold.copyWith(fontSize: 13, height: 1.25, color: Colors.white),
                  )),
                ]),
              ],
            ]),
          ),
        ],

      ]),
    );
  }
}

/// A white rounded card of the order pages: a small tinted icon, a bold title (and an optional widget on the right), then the content.
class OrderSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;
  /// The order's status colours: the small icon tile follows them, so the whole page shares the header's hue.
  final OrderStatusStyle? tone;
  const OrderSectionCard({
    super.key, required this.icon, required this.title, required this.child, this.subtitle, this.trailing, this.tone,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 16),
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder),
        boxShadow: OrderUi.cardShadow(t),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 0),
          child: Row(children: [
            OrderIconTile(icon: icon, tone: tone),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
              if(subtitle != null) Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),
            ])),
            if(trailing != null) ...[const SizedBox(width: 8), trailing!],
          ]),
        ),

        Padding(padding: padding, child: child),

      ]),
    );
  }
}

/// The rounded square with an icon in it: soft green, or the order status' own tint when [tone] is given.
class OrderIconTile extends StatelessWidget {
  final IconData icon;
  final OrderStatusStyle? tone;
  final double size;
  const OrderIconTile({super.key, required this.icon, this.tone, this.size = 34});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: size, width: size,
      decoration: BoxDecoration(
        color: tone?.buttonBackground ?? t.tileBg, borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: tone?.buttonBorder ?? t.tileBorder),
      ),
      child: Icon(icon, size: size * 0.55, color: tone?.buttonText ?? t.brandDark),
    );
  }
}

/// "Label ............ value": one line of an info card, with an optional small icon chip on the left.
class OrderInfoLine extends StatelessWidget {
  final String label;
  final String? value;
  final Widget? valueWidget;
  final Color? valueColor;
  final IconData? icon;
  final OrderStatusStyle? tone;
  const OrderInfoLine({super.key, required this.label, this.value, this.valueWidget, this.valueColor, this.icon, this.tone});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        if(icon != null) ...[
          Container(
            height: 30, width: 30,
            decoration: BoxDecoration(color: tone?.buttonBackground ?? t.neutralTileBg, borderRadius: BorderRadius.circular(9)),
            child: Icon(icon, size: 16, color: tone?.buttonText ?? t.neutralIcon),
          ),
          const SizedBox(width: 10),
        ],
        Flexible(flex: 4, child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13.5, color: t.textMuted))),
        const SizedBox(width: 12),
        Expanded(flex: 5, child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: valueWidget ?? Text(
            value ?? '', textAlign: TextAlign.end, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 13.5, height: 1.25, color: valueColor ?? t.text),
          ),
        )),
      ]),
    );
  }
}

/// A thin line between rows.
class OrderHairline extends StatelessWidget {
  final double height;
  const OrderHairline({super.key, this.height = 1});

  @override
  Widget build(BuildContext context) => Divider(height: height, thickness: 1, color: ProfileTokens.of(context).divider);
}

/// One money line of the bill: label on the left, amount on the right.
class OrderBillLine extends StatelessWidget {
  final String label;
  final String amount;
  final bool strong;
  final Color? amountColor;
  const OrderBillLine({super.key, required this.label, required this.amount, this.strong = false, this.amountColor});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: (strong ? robotoBold : robotoRegular).copyWith(fontSize: 14, color: strong ? t.text : t.textMuted))),
        const SizedBox(width: 10),
        Flexible(child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(amount, maxLines: 1, textDirection: TextDirection.ltr, style: (strong ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: amountColor ?? t.text)),
          ),
        )),
      ]),
    );
  }
}

/// A soft grey box for a piece of text (a note, a reason, an instruction).
class OrderSoftBox extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  const OrderSoftBox({super.key, required this.child, this.color, this.padding = const EdgeInsets.all(12)});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity, padding: padding,
      decoration: BoxDecoration(color: color ?? t.neutralTileBg, borderRadius: BorderRadius.circular(14)),
      child: child,
    );
  }
}

/// A note the delivery man should read (instructions, change to bring): an icon, a small title and the text, on a tinted box.
class OrderNoteBox extends StatelessWidget {
  final String? title;
  final String text;
  final IconData icon;
  final Color? accent;
  const OrderNoteBox({super.key, this.title, required this.text, required this.icon, this.accent});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color color = accent ?? t.textMuted;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent != null ? accent!.withValues(alpha: t.dark ? 0.16 : 0.09) : t.neutralTileBg,
        borderRadius: BorderRadius.circular(14),
        border: accent != null ? Border.all(color: accent!.withValues(alpha: 0.3)) : null,
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: Icon(icon, size: 18, color: color)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if(title != null) ...[
            Text(title!, style: robotoBold.copyWith(fontSize: 12.5, color: color)),
            const SizedBox(height: 3),
          ],
          Text(text, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.text)),
        ])),
      ]),
    );
  }
}

/// A labelled button (Details, Direction): 46 high, radius 14. With a [style] it is a soft tint of the order's status colour,
/// without one it is a plain white button with a thin outline.
class OrderActionButton extends StatelessWidget {
  final IconData? icon;
  final String label;
  final VoidCallback onTap;
  final OrderStatusStyle? style;
  const OrderActionButton({super.key, this.icon, required this.label, required this.onTap, this.style});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color bg = style?.buttonBackground ?? t.card;
    final Color border = style?.buttonBorder ?? t.neutralTileBorder;
    final Color fg = style?.buttonText ?? t.text;
    final BorderRadius r = BorderRadius.circular(14);

    return Material(
      color: bg, borderRadius: r,
      child: InkWell(
        onTap: onTap, borderRadius: r,
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(borderRadius: r, border: Border.all(color: border, width: 1.3)),
          child: Center(child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if(icon != null) ...[Icon(icon, size: 19, color: fg), const SizedBox(width: 7)],
              Text(label, maxLines: 1, style: robotoBold.copyWith(fontSize: 14.5, color: fg)),
            ]),
          )),
        ),
      ),
    );
  }
}

/// A round-cornered square button with an icon (call, chat).
class OrderIconAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  const OrderIconAction({super.key, required this.icon, required this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: t.tileBg, borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap, borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 40, width: 40,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
            child: Icon(icon, size: 20, color: t.brandDark),
          ),
        ),
      ),
    );
  }
}

/// The tab switch of "My Orders" (Running orders / My orders): a soft track with a raised green chip that slides to the chosen side.
class OrderTabSwitch extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  const OrderTabSwitch({super.key, required this.labels, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final int n = labels.length;

    return Container(
      height: 52, padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.segmentTrack, borderRadius: BorderRadius.circular(18)),
      child: Stack(children: [

        /// the chip under the chosen label
        AnimatedAlign(
          duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic,
          alignment: Alignment(n < 2 ? 0 : -1 + 2 * selected / (n - 1), 0),
          child: FractionallySizedBox(
            widthFactor: 1 / n, heightFactor: 1,
            child: Container(
              decoration: BoxDecoration(color: t.brand, borderRadius: BorderRadius.circular(14), boxShadow: t.segmentChipShadow),
            ),
          ),
        ),

        Row(children: [
          for(int i = 0; i < n; i++)
            Expanded(child: Semantics(
              button: true, selected: selected == i, label: labels[i],
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Center(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 220),
                    style: (selected == i ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: selected == i ? Colors.white : t.textSecondary),
                    child: Text(labels[i], maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                )),
              ),
            )),
        ]),

      ]),
    );
  }
}

/// A soft green pill with a small icon and one line of text (a distance, a time).
class OrderFactPill extends StatelessWidget {
  final IconData icon;
  final String text;
  const OrderFactPill({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 17, color: t.brandDark),
        const SizedBox(width: 7),
        Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 13, color: t.brandDark))),
      ]),
    );
  }
}

/// The two big answers to a new order request: "Ignore" (plain, with a thin outline) and "Accept" (solid app green).
class OrderDecisionButtons extends StatelessWidget {
  final VoidCallback onIgnore;
  final VoidCallback onAccept;
  const OrderDecisionButtons({super.key, required this.onIgnore, required this.onAccept});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius r = BorderRadius.circular(14);

    return Row(children: [
      Expanded(child: Material(
        color: t.card, borderRadius: r,
        child: InkWell(
          onTap: onIgnore, borderRadius: r,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48), alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(borderRadius: r, border: Border.all(color: t.neutralTileBorder, width: 1.3)),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text('ignore'.tr, maxLines: 1, style: robotoBold.copyWith(fontSize: 15, color: t.text))),
          ),
        ),
      )),
      const SizedBox(width: 10),
      Expanded(child: Container(
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2A9849), Color(0xFF1B7A3F)]),
          boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x401F7A45), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onAccept, borderRadius: r,
            child: Container(
              constraints: const BoxConstraints(minHeight: 48), alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: FittedBox(fit: BoxFit.scaleDown, child: Text('accept'.tr, maxLines: 1, style: robotoBold.copyWith(fontSize: 15, color: Colors.white))),
            ),
          ),
        ),
      )),
    ]);
  }
}

/// The strip under a request: what the delivery man earns (when the app shows it) on the left - a small label over the amount -
/// and how the customer pays as a pill at the right edge.
class OrderEarningStrip extends StatelessWidget {
  final String? earning;
  final String? payment;
  const OrderEarningStrip({super.key, this.earning, this.payment});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    if(earning == null && payment == null) {
      return const SizedBox();
    }

    /// the payment may arrive wrapped in brackets, "(COD)"; the pill does not need them
    final String? pay = payment?.replaceAll(RegExp(r'^\(|\)$'), '').trim();
    final bool cash = pay != null && pay == 'cod'.tr;

    final Widget? payPill = pay == null ? null : Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: cash ? (t.dark ? const Color(0xFFFFD66B).withValues(alpha: 0.16) : const Color(0xFFFFF1CC)) : t.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cash ? (t.dark ? const Color(0xFFFFD66B).withValues(alpha: 0.5) : const Color(0xFFF1D58A)) : t.neutralTileBorder),
      ),
      child: Text(pay, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(
        fontSize: 13, color: cash ? (t.dark ? const Color(0xFFFFD66B) : const Color(0xFF8A5A00)) : t.text,
      )),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.tileBorder)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

        if(earning != null) Expanded(child: Row(children: [
          const OrderIconTile(icon: Icons.payments_outlined, size: 40),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('earning'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13, height: 1.2, color: t.brandDark)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
              child: Text(earning!, maxLines: 1, textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 22, height: 1.1, color: t.brandDark)),
            ),
          ])),
        ])),

        if(earning != null && payPill != null) const SizedBox(width: 10),
        if(payPill != null) payPill,

        if(earning == null && payPill != null) const Spacer(),

      ]),
    );
  }
}

/// The card that floats over the map of a new order request (and slides up from the bottom of it): how far the pick-up is from
/// the delivery man, how far the trip is, the earning and payment, and the Ignore / Accept buttons. It scrolls by itself when
/// the screen is too short for it, so it never overflows.
class OrderMapRequestPanel extends StatelessWidget {
  final String distanceText;
  final String distanceLabel;
  final String tripText;
  final String tripLabel;
  final String timeText;
  final String? earning;
  final String? payment;
  final VoidCallback onIgnore;
  final VoidCallback onAccept;
  /// A bottom sheet (flat bottom, drag handle on top) instead of a floating card.
  final bool asSheet;
  const OrderMapRequestPanel({
    super.key, required this.distanceText, required this.distanceLabel, required this.tripText, required this.tripLabel,
    required this.timeText, this.earning, this.payment, required this.onIgnore, required this.onAccept, this.asSheet = false,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = asSheet ? const BorderRadius.vertical(top: Radius.circular(24)) : BorderRadius.circular(20);

    Widget fact(IconData icon, String value, String label, {String? trailing}) => Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      OrderIconTile(icon: icon, size: 42),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, height: 1.2, color: t.text)),
        const SizedBox(height: 2),
        Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13, height: 1.3, color: t.textMuted)),
      ])),
      if(trailing != null) ...[
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 96),
          child: Text(trailing, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end, style: robotoBold.copyWith(fontSize: 12.5, height: 1.25, color: t.brandDark)),
        ),
      ],
    ]);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.62, maxWidth: 600),
      child: Container(
        decoration: BoxDecoration(
          color: t.card, borderRadius: radius, border: Border.all(color: t.cardBorder),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: t.dark ? 0.4 : 0.14), blurRadius: 18, offset: const Offset(0, 4))],
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, asSheet ? 10 : 16, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            if(asSheet) const Padding(padding: EdgeInsets.only(bottom: 12), child: FlowSheetHandle()),

            fact(Icons.near_me_rounded, distanceText, distanceLabel, trailing: timeText),
            const SizedBox(height: 12),
            fact(Icons.route_rounded, tripText, tripLabel),
            const SizedBox(height: 14),

            OrderEarningStrip(earning: earning, payment: payment),
            if(earning != null || payment != null) const SizedBox(height: 14),

            OrderDecisionButtons(onIgnore: onIgnore, onAccept: onAccept),

          ]),
        ),
      ),
    );
  }
}
