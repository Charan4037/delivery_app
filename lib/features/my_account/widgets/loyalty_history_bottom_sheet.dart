import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/my_account/domain/models/loyalty_report_model.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';

/// The details of one loyalty point conversion: the money it became, the transaction id and date, and "N points -> amount".
class LoyaltyHistoryBottomSheet extends StatelessWidget {
  final LoyalityPoints? loyalityPoints;
  const LoyaltyHistoryBottomSheet({super.key, this.loyalityPoints});

  @override
  Widget build(BuildContext context) {

    return WalletDetailSheet(
      header: WalletSheetHeader(
        title: 'earning'.tr,
        amount: PriceConverterHelper.convertPrice(loyalityPoints?.convertedAmount??0),
        icon: Icons.stars_rounded,
        lines: [
          '${'transaction_id'.tr}: #${loyalityPoints?.transactionId??''}',
          DateConverterHelper.utcToDateTime(loyalityPoints!.createdAt!),
        ],
      ),
      rows: [
        WalletDetailRow(
          label: '${loyalityPoints?.point??0} ${'point'.tr}', bold: true,
          value: PriceConverterHelper.convertPrice(loyalityPoints?.convertedAmount??0),
        ),
      ],
    );
  }
}
