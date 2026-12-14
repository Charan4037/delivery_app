import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/domain/models/refer_and_earn_model.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// One referral payment in the history: a white card with a soft green gift tile, the amount in bold, the transaction number
/// under it and the date on the right.
class EarningCartWidget extends StatelessWidget {
  final RefrealEarnings transaction;
  const EarningCartWidget({super.key,required this.transaction});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return FlowCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Row(children: [

        const FlowIconTile(icon: Icons.card_giftcard_rounded, size: 44),
        const SizedBox(width: 12),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            PriceConverterHelper.convertPrice(transaction.amount ?? 0),
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 16, color: t.text),
          ),
          const SizedBox(height: 3),
          Text(
            '${'trnx'.tr} : ${transaction.transactionId}', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: 13, color: t.textMuted),
          ),
        ])),
        const SizedBox(width: 10),

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 110),
          child: Text(
            DateConverterHelper.isoStringToDateTimeString(transaction.createdAt ?? '2024-07-13T04:59:40.000000Z'),
            maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end,
            style: robotoRegular.copyWith(fontSize: 12, height: 1.3, color: t.textMuted),
          ),
        ),

      ]),
    );
  }
}
