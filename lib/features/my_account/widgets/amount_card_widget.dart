import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// A small white card with a picture, an amount and what it is. The amount shrinks instead of overflowing.
class AmountCardWidget extends StatelessWidget {
  final String title;
  final double amount;
  final String image;
  final Color borderColor;
  const AmountCardWidget({super.key,  required this.title, required this.amount, required this.image, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: 150,
      padding: const EdgeInsets.all(14),
      decoration: walletCardDecoration(t),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Container(
          height: 36, width: 36, alignment: Alignment.center,
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder)),
          child: CustomAssetImageWidget(image: image, height: 20, width: 20, color: t.brandDark),
        ),
        const SizedBox(height: 12),

        FittedBox(
          fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
          child: Text(PriceConverterHelper.convertPrice(amount), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 20, height: 1.15, color: t.text)),
        ),
        const SizedBox(height: 3),

        Text(title.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.25, color: t.textMuted)),

      ]),
    );
  }
}
