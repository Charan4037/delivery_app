import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';

/// The full list of earnings the admin put into the wallet: one white card with a row per item and its status.
class WalletProvidedHistoryScreen extends StatefulWidget {
  const WalletProvidedHistoryScreen({super.key});

  @override
  State<WalletProvidedHistoryScreen> createState() => _WalletProvidedHistoryScreenState();
}

class _WalletProvidedHistoryScreenState extends State<WalletProvidedHistoryScreen> {

  @override
  void initState() {
    Get.find<MyAccountController>().getWalletProvidedEarningList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'wallet_provided_earning_history'.tr),

      body: GetBuilder<MyAccountController>(builder: (myAccountController) {
        return myAccountController.walletProvidedTransactions != null ? myAccountController.walletProvidedTransactions!.isNotEmpty ? WalletPageWidth(
          child: ListView(
            // Body-level list: the card holds every row.
            padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + MediaQuery.paddingOf(context).bottom),
            physics: const BouncingScrollPhysics(),
            children: [
              WalletListCard(children: [
                for(int index = 0; index < myAccountController.walletProvidedTransactions!.length; index++)
                  WalletTxnRow(
                    amount: PriceConverterHelper.convertPrice(myAccountController.walletProvidedTransactions![index].amount),
                    subtitle: '${'wallet'.tr} ${myAccountController.walletProvidedTransactions![index].method?.replaceAll('_', ' ').capitalize??''}',
                    date: myAccountController.walletProvidedTransactions![index].paymentTime.toString(),
                    status: myAccountController.walletProvidedTransactions![index].status,
                    icon: Icons.account_balance_wallet_outlined,
                    tone: WalletTone.green,
                    showDivider: index != myAccountController.walletProvidedTransactions!.length - 1,
                  ),
              ]),
            ],
          ),
        ) : Center(child: WalletEmpty(text: 'no_transaction_found'.tr)) : const Center(child: CircularProgressIndicator());
      }),
    );
  }
}
