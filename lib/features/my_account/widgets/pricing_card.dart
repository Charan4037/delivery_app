import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// One income total (total earning, tips, ride income...): a soft green icon tile, the amount and its name, on a white card.
class PricingCard extends StatelessWidget {
  final String image;
  final String title;
  final double amount;
  const PricingCard({super.key, required this.image, required this.title, required this.amount});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: walletCardDecoration(t),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [

        Container(
          height: 40, width: 40, padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(13), border: Border.all(color: t.tileBorder)),
          child: Image.asset(image, fit: BoxFit.contain),
        ),
        const SizedBox(height: 12),

        FittedBox(
          fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
          child: Text(PriceConverterHelper.convertPrice(amount), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 20, height: 1.15, color: t.text)),
        ),
        const SizedBox(height: 3),

        Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, height: 1.25, color: t.textMuted)),

      ]),
    );
  }
}
