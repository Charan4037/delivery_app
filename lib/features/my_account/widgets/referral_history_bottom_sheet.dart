import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/my_account/domain/models/referral_report_model.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';

/// The details of one referral earning: the amount on top, the transaction id and date, and what it was for.
class ReferralHistoryBottomSheet extends StatelessWidget {
  final RefrealEarnings? refrealEarnings;
  const ReferralHistoryBottomSheet({super.key, this.refrealEarnings});

  @override
  Widget build(BuildContext context) {

    return WalletDetailSheet(
      header: WalletSheetHeader(
        title: 'earning'.tr,
        amount: PriceConverterHelper.convertPrice(refrealEarnings?.amount??0),
        icon: Icons.group_add_rounded,
        lines: [
          '${'transaction_id'.tr}: #${refrealEarnings?.transactionId??''}',
          DateConverterHelper.utcToDateTime(refrealEarnings!.createdAt!),
        ],
      ),
      rows: [
        WalletDetailRow(label: 'refer_and_earn'.tr, bold: true, value: PriceConverterHelper.convertPrice(refrealEarnings?.amount??0)),
      ],
    );
  }
}
