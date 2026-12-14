import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// One total of the earning report (earnings / commission / net income): a white card with a soft coloured icon tile, the amount
/// in that colour, and - when there is a breakdown - small chips under it. [cardColor] is the soft tile colour, [iconColor] the strong
/// one. A [compact] card (two side by side on a phone) puts the icon above the amount instead of beside it.
class EarningCardWidget extends StatelessWidget {
  final Color cardColor;
  final String icon;
  final Color iconColor;
  final String title;
  final double amount;
  final List<Map<String,dynamic>>? data;
  final String? profitText;
  final bool compact;
  const EarningCardWidget({super.key, required this.cardColor, required this.icon, required this.iconColor, required this.title, this.data, this.profitText, required this.amount, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    /// the strong colour is lifted a little on the dark theme so it stays readable
    final Color strong = t.dark ? Color.lerp(iconColor, Colors.white, 0.45)! : iconColor;

    final Widget iconTile = _IconWidget(icon: icon, color: strong, background: cardColor);
    final Widget texts = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: robotoMedium.copyWith(color: t.textMuted, fontSize: 13, height: 1.3)),
      const SizedBox(height: 4),

      FittedBox(
        fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
        child: Text(PriceConverterHelper.convertPrice(amount), textDirection: TextDirection.ltr, style: robotoBold.copyWith(color: strong, fontSize: 24, height: 1.15)),
      ),

    ]);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.cardBorder),
        boxShadow: t.cardShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        compact ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          iconTile,
          const SizedBox(height: 12),
          texts,
        ]) : Row(children: [
          Expanded(child: texts),
          const SizedBox(width: 10),
          iconTile,
        ]),

        if(data != null) ...[
          const SizedBox(height: 14),
          // the breakdown chips wrap onto the next line on a narrow phone instead of scrolling
          Wrap(spacing: 10, runSpacing: 10, children: [
            for(int index = 0; index < data!.length; index++) Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: t.neutralTileBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: t.neutralTileBorder),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [

                Flexible(
                  child: Text(
                    '${data![index]['label']}'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(color: t.textMuted, fontSize: 12.5),
                  ),
                ),
                const SizedBox(width: 10),

                (data![index]['value'] is double || data![index]['value'] is int) ?
                Text(
                  PriceConverterHelper.convertPrice(data![index]['value'].toDouble()), textDirection: TextDirection.ltr,
                  style: robotoBold.copyWith(fontSize: 13.5, color: t.text),
                ) : Text(
                  "${Get.find<SplashController>().configModel!.currencySymbol!} ${ data![index]['value']?.toString()}", textDirection: TextDirection.ltr,
                  style: robotoBold.copyWith(fontSize: 13.5, color: t.text),
                ),

              ]),
            ),
          ]),
        ],

        if(profitText != null) ...[
          const SizedBox(height: 14),
          Container(
            height: 46,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: t.neutralTileBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: t.neutralTileBorder),
            ),
            child: Row(
              children: [
                CustomAssetImageWidget(image: Images.noteIcon, height: 14, width: 14, color: strong),
                const SizedBox(width: 8),

                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Text(
                      profitText!,
                      maxLines: 1,
                      style: robotoMedium.copyWith(color: t.textMuted, fontSize: 12.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

      ]),
    );
  }
}

class _IconWidget extends StatelessWidget {
  final String icon;
  final Color color;
  final Color background;
  const _IconWidget({required this.icon, required this.color, required this.background});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48, width: 48, alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
      ),
      child: CustomAssetImageWidget(
        image: icon,
        height: 22,
        width: 22,
        color: color,
      ),
    );
  }
}
