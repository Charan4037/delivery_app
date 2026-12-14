import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// Building blocks of the My Account / Wallet / Earning pages, so every page of the money area has the same look as the Home and
/// Reports pages: soft green-grey page, white rounded cards with a thin border, a green balance panel, soft coloured icon tiles,
/// a sliding tab switch and tidy "label ... amount" rows.

/// Soft colour families of the small icon tiles (background, border, icon).
enum WalletTone { green, amber, blue, purple, red }

class WalletToneColors {
  final Color bg;
  final Color border;
  final Color fg;
  const WalletToneColors(this.bg, this.border, this.fg);

  static WalletToneColors of(WalletTone tone, bool dark) {
    switch(tone) {
      case WalletTone.green:
        return dark ? WalletToneColors(const Color(0xFF1F7A45).withValues(alpha: 0.18), const Color(0xFF1F7A45).withValues(alpha: 0.45), const Color(0xFF5FD08D))
            : const WalletToneColors(Color(0xFFE9F5EE), Color(0xFFC3E0CE), Color(0xFF1F7A45));
      case WalletTone.amber:
        return dark ? WalletToneColors(const Color(0xFFF5C451).withValues(alpha: 0.15), const Color(0xFFF5C451).withValues(alpha: 0.4), const Color(0xFFF5C451))
            : const WalletToneColors(Color(0xFFFFF3DC), Color(0xFFF4DCA8), Color(0xFFB86A00));
      case WalletTone.blue:
        return dark ? WalletToneColors(const Color(0xFF4C6EF5).withValues(alpha: 0.18), const Color(0xFF4C6EF5).withValues(alpha: 0.45), const Color(0xFF9DB1FF))
            : const WalletToneColors(Color(0xFFEAF0FD), Color(0xFFC9D7F7), Color(0xFF3556C9));
      case WalletTone.purple:
        return dark ? WalletToneColors(const Color(0xFF8B5CF6).withValues(alpha: 0.2), const Color(0xFF8B5CF6).withValues(alpha: 0.5), const Color(0xFFC4B0FF))
            : const WalletToneColors(Color(0xFFEDE9FE), Color(0xFFD3C6FB), Color(0xFF5B21B6));
      case WalletTone.red:
        return dark ? WalletToneColors(const Color(0xFFFF7A6E).withValues(alpha: 0.16), const Color(0xFFFF7A6E).withValues(alpha: 0.4), const Color(0xFFFF7A6E))
            : const WalletToneColors(Color(0xFFFEF2F2), Color(0xFFF1C9C4), Color(0xFFB42318));
    }
  }
}

/// The colour of a request / payment status word (approved = green, denied = red, anything else = amber).
Color walletStatusColor(ProfileTokens t, String? status) {
  final String s = (status ?? '').toLowerCase();
  if(s == 'approved' || s == 'completed' || s == 'success') {
    return t.dark ? const Color(0xFF5FD08D) : const Color(0xFF1F7A45);
  } else if(s == 'denied' || s == 'canceled' || s == 'cancelled' || s == 'failed') {
    return t.danger;
  }
  return t.dark ? const Color(0xFFF5C451) : const Color(0xFFB86A00);
}

/// The look of a white card, as a decoration (used by the cards and by the sliver lists that sit inside a card).
BoxDecoration walletCardDecoration(ProfileTokens t, {double radius = 18}) => BoxDecoration(
  color: t.card, borderRadius: BorderRadius.circular(radius), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
);

/// Keeps a page's content to a comfortable width on tablets / web and centres it.
class WalletPageWidth extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const WalletPageWidth({super.key, required this.child, this.maxWidth = 560});

  @override
  Widget build(BuildContext context) {
    return Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child));
  }
}

/// The big green card at the top: what the balance is, the amount, and the one or two things the delivery man can do about it.
class WalletHeroCard extends StatelessWidget {
  final String label;
  final String? hint;
  final double? amount;
  final String? amountText;
  final IconData icon;
  final List<Widget> actions;
  const WalletHeroCard({super.key, required this.label, this.amount, this.amountText, this.hint, this.icon = Icons.account_balance_wallet_rounded, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF135B33), Color(0xFF2A9849)]),
        boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x4D14603A), blurRadius: 22, offset: Offset(0, 10))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [

        /// soft decoration
        Positioned(right: -40, top: -50, child: Container(height: 170, width: 170, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
        Positioned(right: 50, bottom: -60, child: Container(height: 120, width: 120, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.05)))),

        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Row(children: [
              Container(
                height: 36, width: 36,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, size: 20, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: Colors.white.withValues(alpha: 0.88)))),
            ]),
            const SizedBox(height: 14),

            FittedBox(
              fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
              child: Text(amountText ?? PriceConverterHelper.convertPrice(amount ?? 0), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 36, height: 1.1, color: Colors.white)),
            ),

            if(hint != null && hint!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(hint!, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.35, color: Colors.white.withValues(alpha: 0.8))),
            ],

            if(actions.isNotEmpty) ...[
              const SizedBox(height: 18),
              Row(children: [
                for(int i = 0; i < actions.length; i++) ...[
                  if(i > 0) const SizedBox(width: 10),
                  Expanded(child: actions[i]),
                ],
              ]),
            ],

          ]),
        ),

      ]),
    );
  }
}

/// A button on the green card. [primary] is white with green text; the others are see-through white.
class WalletHeroButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  final bool loading;
  const WalletHeroButton({super.key, required this.label, required this.icon, required this.onTap, this.primary = false, this.loading = false});

  @override
  Widget build(BuildContext context) {
    final Color fg = primary ? const Color(0xFF14603A) : Colors.white;
    final BorderRadius r = BorderRadius.circular(14);

    return Material(
      color: primary ? Colors.white : Colors.white.withValues(alpha: 0.2),
      borderRadius: r,
      child: InkWell(
        onTap: loading ? null : onTap, borderRadius: r,
        child: Container(
          height: 46, padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(borderRadius: r, border: primary ? null : Border.all(color: Colors.white.withValues(alpha: 0.35))),
          child: Center(child: loading ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg)) : FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 7),
              Text(label, maxLines: 1, style: robotoBold.copyWith(fontSize: 14, color: fg)),
            ]),
          )),
        ),
      ),
    );
  }
}

/// A small money tile: icon chip, the amount, and what it is. A [wide] tile lays icon, label and amount out in one row.
class WalletStatTile extends StatelessWidget {
  final String label;
  final double? value;
  final IconData icon;
  final WalletTone tone;
  final bool wide;
  final String? valueText;
  const WalletStatTile({super.key, required this.label, required this.value, required this.icon, required this.tone, this.wide = false, this.valueText});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final WalletToneColors c = WalletToneColors.of(tone, t.dark);

    final Widget chip = Container(
      height: 36, width: 36,
      decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
      child: Icon(icon, size: 19, color: c.fg),
    );
    final Widget amount = FittedBox(
      fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
      child: Text(valueText ?? PriceConverterHelper.convertPrice(value ?? 0), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: wide ? 22 : 20, height: 1.15, color: t.text)),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: walletCardDecoration(t),
      child: wide ? Row(children: [
        chip,
        const SizedBox(width: 12),
        Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: t.textSecondary))),
        const SizedBox(width: 10),
        Flexible(child: amount),
      ]) : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        chip,
        const SizedBox(height: 12),
        amount,
        const SizedBox(height: 3),
        Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.25, color: t.textMuted)),
      ]),
    );
  }
}

/// Two tiles side by side that are as tall as the taller one.
class WalletTilePair extends StatelessWidget {
  final Widget left;
  final Widget right;
  const WalletTilePair({super.key, required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(child: left),
      const SizedBox(width: 12),
      Expanded(child: right),
    ]));
  }
}

/// Switch between lists in a soft pill: the green chip slides to the chosen side.
class WalletSegmented extends StatelessWidget {
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  const WalletSegmented({super.key, required this.labels, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final int n = labels.length;

    return Container(
      height: 50, padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.segmentTrack, borderRadius: BorderRadius.circular(16)),
      child: Stack(children: [

        /// the chip that slides under the chosen label
        AnimatedAlign(
          duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic,
          alignment: Alignment(n < 2 ? 0 : -1 + 2 * selected / (n - 1), 0),
          child: FractionallySizedBox(
            widthFactor: 1 / n, heightFactor: 1,
            child: Container(
              decoration: BoxDecoration(color: t.brand, borderRadius: BorderRadius.circular(12), boxShadow: t.segmentChipShadow),
            ),
          ),
        ),

        Row(children: [
          for(int i = 0; i < n; i++)
            Expanded(child: Semantics(
              button: true, selected: i == selected, label: labels[i],
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: Center(child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  style: (i == selected ? robotoBold : robotoMedium).copyWith(fontSize: 13, color: i == selected ? Colors.white : t.textSecondary),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(labels[i], maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
                  ),
                )),
              ),
            )),
        ]),

      ]),
    );
  }
}

/// The white card the money rows sit in.
class WalletListCard extends StatelessWidget {
  final List<Widget> children;
  const WalletListCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      decoration: walletCardDecoration(t),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

/// One line of a money list: icon tile, amount and what it was for on the left, date (and status) on the right.
class WalletTxnRow extends StatelessWidget {
  final String amount;
  final String subtitle;
  final String date;
  final String? status;
  final String? caption;
  final bool moneyOut;
  final IconData? icon;
  final WalletTone? tone;
  final Color? amountColor;
  final bool showDivider;
  final VoidCallback? onTap;
  const WalletTxnRow({
    super.key, required this.amount, required this.subtitle, required this.date, this.status, this.caption, this.moneyOut = false, this.icon, this.tone,
    this.amountColor, this.showDivider = true, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final WalletToneColors c = WalletToneColors.of(tone ?? (moneyOut ? WalletTone.blue : WalletTone.amber), t.dark);

    return Column(children: [
      /// a see-through Material so the tap ripple shows above the card's white
      Material(type: MaterialType.transparency, child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

            Container(
              height: 42, width: 42,
              decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
              child: Icon(icon ?? (moneyOut ? Icons.north_east_rounded : Icons.south_west_rounded), size: 20, color: c.fg),
            ),
            const SizedBox(width: 12),

            Expanded(flex: 5, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FittedBox(
                fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
                child: Text(amount, textDirection: TextDirection.ltr, maxLines: 1, style: robotoBold.copyWith(fontSize: 16, color: amountColor ?? t.text)),
              ),
              const SizedBox(height: 2),
              Text(subtitle, maxLines: 3, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.25, color: t.textMuted)),
            ])),
            const SizedBox(width: 10),

            Flexible(flex: 4, child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(date, textAlign: TextAlign.end, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12, color: t.textMuted)),
              if(caption != null && caption!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(caption!, textAlign: TextAlign.end, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textSecondary)),
              ],
              if(status != null && status!.isNotEmpty) ...[
                const SizedBox(height: 6),
                WalletStatusPill(status: status!),
              ],
              if(onTap != null && (status == null || status!.isEmpty)) ...[
                const SizedBox(height: 6),
                Icon(Icons.chevron_right_rounded, size: 18, color: t.chevron),
              ],
            ])),

          ]),
        ),
      )),
      if(showDivider) Divider(height: 1, thickness: 1, indent: 14, endIndent: 14, color: t.divider),
    ]);
  }
}

/// A soft pill with a dot and the status word.
class WalletStatusPill extends StatelessWidget {
  final String status;
  const WalletStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color color = walletStatusColor(t, status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: t.dark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(height: 6, width: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Flexible(child: Text(status.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 11.5, color: color))),
      ]),
    );
  }
}

/// "Nothing here yet": a calm empty state.
class WalletEmpty extends StatelessWidget {
  final String text;
  final IconData icon;
  const WalletEmpty({super.key, required this.text, this.icon = Icons.receipt_long_rounded});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          height: 56, width: 56,
          decoration: BoxDecoration(color: t.neutralTileBg, shape: BoxShape.circle, border: Border.all(color: t.neutralTileBorder)),
          child: Icon(icon, size: 26, color: t.neutralIcon),
        ),
        const SizedBox(height: 12),
        Text(text, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 14, color: t.textMuted)),
      ]),
    );
  }
}

/// A centred spinner in the green of the app.
class WalletLoader extends StatelessWidget {
  final double top;
  const WalletLoader({super.key, this.top = 40});

  @override
  Widget build(BuildContext context) {
    return Center(child: Padding(padding: EdgeInsets.only(top: top, bottom: top), child: const CircularProgressIndicator()));
  }
}

/// The soft square button with an icon that sits in an app bar (download, filter...). [dot] shows a small red mark.
class WalletBarButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool dot;
  final bool loading;
  final bool filled;
  const WalletBarButton({super.key, required this.icon, required this.onTap, this.dot = false, this.loading = false, this.filled = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          height: 38, width: 38,
          decoration: BoxDecoration(
            color: filled ? t.brand : t.tileBg, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: dot ? t.brand : t.tileBorder, width: dot ? 1.5 : 1),
          ),
          child: loading ? Padding(
            padding: const EdgeInsets.all(10),
            child: CircularProgressIndicator(strokeWidth: 2.2, color: filled ? Colors.white : t.brandDark),
          ) : Icon(icon, size: 20, color: filled ? Colors.white : t.brandDark),
        ),
        if(dot) Positioned(
          top: -3, right: -3,
          child: Container(height: 12, width: 12, decoration: BoxDecoration(color: t.danger, shape: BoxShape.circle, border: Border.all(color: t.card, width: 1.5))),
        ),
      ]),
    );
  }
}

/// The top of a detail sheet: a green icon tile, the title, and the amount big under it.
class WalletSheetHeader extends StatelessWidget {
  final String title;
  final String? amount;
  final List<String> lines;
  final IconData icon;
  const WalletSheetHeader({super.key, required this.title, this.amount, this.lines = const [], this.icon = Icons.receipt_long_rounded});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(children: [
      Container(
        height: 52, width: 52,
        decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.tileBorder, width: 1.5)),
        child: Icon(icon, size: 26, color: t.brandDark),
      ),
      const SizedBox(height: 12),
      Text(title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 18, color: t.text)),
      if(amount != null) ...[
        const SizedBox(height: 6),
        FittedBox(fit: BoxFit.scaleDown, child: Text(amount!, textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 28, height: 1.15, color: t.brandDark))),
      ],
      for(final String line in lines) ...[
        const SizedBox(height: 4),
        Text(line, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 13, height: 1.3, color: t.textMuted)),
      ],
    ]);
  }
}

/// A sheet that shows the details of one item: [header] on top, then the [rows] inside a soft panel. Scrolls when it does not fit.
class WalletDetailSheet extends StatelessWidget {
  final Widget header;
  final List<Widget> rows;
  final Widget? footer;
  const WalletDetailSheet({super.key, required this.header, required this.rows, this.footer});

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
      child: SafeArea(top: false, child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Padding(padding: EdgeInsets.only(top: 12, bottom: 4), child: _Handle()),
        Flexible(child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
          child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(mainAxisSize: MainAxisSize.min, children: [
            header,
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.neutralTileBorder)),
              child: Column(children: [
                for(int i = 0; i < rows.length; i++) ...[
                  Padding(padding: const EdgeInsets.symmetric(vertical: 11), child: rows[i]),
                  if(i != rows.length - 1) Divider(height: 1, color: t.divider),
                ],
              ]),
            ),
            if(footer != null) ...[const SizedBox(height: 14), footer!],
          ]))),
        )),
      ])),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Container(
      height: 4, width: 40,
      decoration: BoxDecoration(color: t.dark ? Colors.white.withValues(alpha: 0.25) : const Color(0xFFCBD3CE), borderRadius: BorderRadius.circular(4)),
    );
  }
}

/// A "label ... amount" line of a detail panel. [bold] is for a total.
class WalletDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;
  const WalletDetailRow({super.key, required this.label, required this.value, this.bold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(flex: 5, child: Text(label, style: (bold ? robotoBold : robotoMedium).copyWith(fontSize: 14, height: 1.3, color: bold ? t.text : t.textMuted))),
      const SizedBox(width: 12),
      Expanded(flex: 5, child: Text(value, textAlign: TextAlign.end, textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: bold ? 16 : 14, height: 1.3, color: valueColor ?? t.text))),
    ]);
  }
}

/// A short note with a small info icon (used under the details of an income statement).
class WalletNote extends StatelessWidget {
  final String text;
  const WalletNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.info_outline_rounded, size: 18, color: t.dark ? const Color(0xFFF5C451) : const Color(0xFFB86A00)),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.4, color: t.textMuted))),
    ]);
  }
}

/// The small "View all" / link style pill used next to a section title.
class WalletLinkPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const WalletLinkPill({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(999), border: Border.all(color: t.tileBorder)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: robotoBold.copyWith(fontSize: 12.5, color: t.brandDark)),
          const SizedBox(width: 2),
          Icon(Icons.chevron_right_rounded, size: 16, color: t.brandDark),
        ]),
      ),
    );
  }
}

/// A bold section title on the left and (optionally) a small widget pinned to the right end (a filter button, a "view all" pill).
class WalletSectionHeader extends StatelessWidget {
  final String text;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  const WalletSectionHeader({super.key, required this.text, this.trailing, this.padding = const EdgeInsets.only(bottom: 12)});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: padding,
      child: Row(children: [
        Expanded(child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text))),
        if(trailing != null) ...[const SizedBox(width: 10), trailing!],
      ]),
    );
  }
}

/// A soft rounded choice (a date range, a type): green fill when chosen, a thin outline when not.
class WalletChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const WalletChoiceChip({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Semantics(
      button: true, selected: selected,
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? t.brand : t.card, borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? t.brand : t.neutralTileBorder),
          ),
          child: Text(label, style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 13.5, color: selected ? Colors.white : t.textSecondary)),
        ),
      ),
    );
  }
}
