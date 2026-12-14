import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/reports/earning_report_card.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
class LoyaltyViewWidget extends StatelessWidget {
  final MyAccountController myAccountController;
  const LoyaltyViewWidget({super.key, required this.myAccountController});

  @override
  Widget build(BuildContext context) {
    // Returns a sliver (hosted inside my_earning_screen's CustomScrollView) so the paginated,
    // growing loyalty list builds lazily instead of eagerly via shrinkWrap.
    return myAccountController.loyalityPointsReport != null ? myAccountController.loyalityPointsReport!.isNotEmpty ? SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return EarningReportCard(
            index: index,
            myAccountController: myAccountController,
            earning: null,
            refrealEarnings: null,
            loyalityPoints: myAccountController.loyalityPointsReport![index],
            createdAt: myAccountController.loyalityPointsReport![index].createdAt!,
            showDivider: index != myAccountController.loyalityPointsReport!.length - 1,
          );
        },
        childCount: myAccountController.loyalityPointsReport!.length,
      ),
    ) : SliverToBoxAdapter(child: WalletEmpty(text: 'no_earning_found'.tr)) : const SliverToBoxAdapter(child: WalletLoader(top: 24));
  }
}
