import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/domain/models/earning_report_model.dart';
import 'package:sixam_mart_delivery/features/my_account/domain/models/loyalty_report_model.dart';
import 'package:sixam_mart_delivery/features/my_account/domain/models/referral_report_model.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/earning_history_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/loyalty_history_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/referral_history_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';

/// One row of the earning report (an order earning, a referral earning or a loyalty point earning): icon, amount and what it was
/// for on the left, the date on the right. Tapping it opens its details.
class EarningReportCard extends StatelessWidget {
  final int index;
  final MyAccountController myAccountController;
  final Data? earning;
  final String createdAt;
  final bool showDivider;
  final RefrealEarnings? refrealEarnings;
  final LoyalityPoints? loyalityPoints;
  const EarningReportCard({
    super.key, required this.index, required this.myAccountController, required this.earning,
    required this.createdAt, required this.showDivider, required this.refrealEarnings, required this.loyalityPoints,
  });

  @override
  Widget build(BuildContext context) {
    double amount = 0;
    if(earning != null) {
      amount = (earning!.dmTips ?? 0) + (earning!.originalDeliveryCharge ?? 0);
    } else if(refrealEarnings != null) {
      amount = refrealEarnings!.amount ?? 0;
    } else if(loyalityPoints != null) {
      amount = loyalityPoints!.convertedAmount??0;
    }

    /// the lines under the amount
    String subtitle = '';
    if (earning != null) {
      final List<String> parts = [
        if (earning?.originalDeliveryCharge != 0) 'delivery_fee'.tr,
        if (earning?.dmTips != 0) 'delivery_tips'.tr,
      ];
      subtitle = [
        if (earning!.order?.id != null) '${'order'.tr} #${earning!.order?.id}',
        if (parts.isNotEmpty) parts.join(', '),
      ].join('\n');
    } else if(refrealEarnings != null) {
      subtitle = '${'transaction_id'.tr} #${refrealEarnings!.transactionId}';
    } else if(loyalityPoints != null) {
      subtitle = '${'transaction_id'.tr} #${loyalityPoints!.transactionId}\n${loyalityPoints!.transactionType!.tr}';
    }

    return WalletTxnRow(
      amount: PriceConverterHelper.convertPrice(amount),
      subtitle: subtitle,
      date: DateConverterHelper.utcToDateTime(createdAt),
      icon: earning != null ? Icons.local_shipping_outlined : refrealEarnings != null ? Icons.group_add_rounded : Icons.stars_rounded,
      tone: earning != null ? WalletTone.green : refrealEarnings != null ? WalletTone.purple : WalletTone.amber,
      showDivider: showDivider,
      onTap: () {
        if(earning != null) {
          showCustomBottomSheet(child: EarningHistoryBottomSheet(data: earning));
        } else if(refrealEarnings != null) {
          showCustomBottomSheet(child: ReferralHistoryBottomSheet(refrealEarnings: refrealEarnings));
        } else if(loyalityPoints != null) {
          showCustomBottomSheet(child: LoyaltyHistoryBottomSheet(loyalityPoints: loyalityPoints));
        }
      },
    );
  }
}
