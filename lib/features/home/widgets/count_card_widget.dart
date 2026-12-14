import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/title_widget.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The three accent colours of the count cards (today / this week / total), readable on both the light and the dark card.
class CountCardAccents {
  static const List<Color> light = [Color(0xFF3556C9), Color(0xFFF6A623), Color(0xFF1F9D55)];
  static const List<Color> dark = [Color(0xFF9DB1FF), Color(0xFFF5C451), Color(0xFF54B46B)];

  static List<Color> of(BuildContext context) => ProfileTokens.of(context).dark ? dark : light;
}

/// One number on Home: a tinted card in the colour of what it counts - a solid rounded icon on top, the big number (shrinks when it
/// is long) and what it counts, with a faint copy of the icon in the corner. While [value] is still null (loading) a soft
/// shimmering bar stands in for the number.
class CountCardWidget extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String? value;
  const CountCardWidget({super.key, required this.icon, required this.accent, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(20);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: t.card,
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [accent.withValues(alpha: t.dark ? 0.22 : 0.13), t.card],
          stops: const [0, 0.75],
        ),
        border: Border.all(color: accent.withValues(alpha: t.dark ? 0.4 : 0.28)),
        boxShadow: t.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(children: [

          /// a faint big copy of the icon in the corner
          PositionedDirectional(end: -8, top: -8, child: Icon(icon, size: 58, color: accent.withValues(alpha: t.dark ? 0.14 : 0.1))),

          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [

              Container(
                height: 38, width: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [accent, Color.lerp(accent, Colors.black, 0.22)!]),
                  boxShadow: t.dark ? null : [BoxShadow(color: accent.withValues(alpha: 0.32), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: Icon(icon, size: 20, color: t.dark ? const Color(0xFF0B140F) : Colors.white),
              ),
              const SizedBox(height: 12),

              value != null ? SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
                  child: Text(value!, maxLines: 1, style: robotoBold.copyWith(fontSize: 28, height: 1.1, color: t.text)),
                ),
              ) : Shimmer(
                duration: const Duration(seconds: 2),
                child: Container(
                  height: 28, width: 44,
                  decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 4),

              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.25, color: t.textSecondary)),

            ]),
          ),

        ]),
      ),
    );
  }
}

/// What a [CountSectionWidget] shows for one number.
class CountItem {
  final IconData icon;
  final String title;
  final String? value;
  const CountItem({required this.icon, required this.title, required this.value});
}

/// A titled row of count cards: three side by side on a normal phone, two and one on a very narrow one. All cards of a row are
/// as tall as the tallest.
class CountSectionWidget extends StatelessWidget {
  final String title;
  final List<CountItem> items;
  const CountSectionWidget({super.key, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final List<Color> accents = CountCardAccents.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TitleWidget(title: title),
        const SizedBox(height: Dimensions.paddingSizeSmall + 2),

        LayoutBuilder(builder: (context, constraints) {
          final int columns = constraints.maxWidth >= 330 ? 3 : 2;
          final List<Widget> rows = [];

          for(int start = 0; start < items.length; start += columns) {
            final int end = start + columns < items.length ? start + columns : items.length;
            final List<Widget> cells = [];
            for(int index = start; index < end; index++) {
              if(cells.isNotEmpty) {
                cells.add(const SizedBox(width: Dimensions.paddingSizeSmall));
              }
              cells.add(Expanded(child: CountCardWidget(
                icon: items[index].icon, accent: accents[index % accents.length], title: items[index].title, value: items[index].value,
              )));
            }
            if(rows.isNotEmpty) {
              rows.add(const SizedBox(height: Dimensions.paddingSizeSmall));
            }
            rows.add(IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: cells)));
          }

          return Column(children: rows);
        }),
      ]),
    );
  }
}
