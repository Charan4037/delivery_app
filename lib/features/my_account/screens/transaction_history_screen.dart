import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';

/// The full list of payments the delivery man made to the admin: one white card with a row per payment.
class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {

  @override
  void initState() {
    Get.find<MyAccountController>().getWalletPaymentList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'payment_history'.tr),

      body: GetBuilder<MyAccountController>(builder: (myAccountController) {
        return myAccountController.transactions != null ? myAccountController.transactions!.isNotEmpty ? WalletPageWidth(
          child: ListView(
            // Body-level list: the card holds every row (payments are a short list).
            padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + MediaQuery.paddingOf(context).bottom),
            physics: const BouncingScrollPhysics(),
            children: [
              WalletListCard(children: [
                for(int index = 0; index < myAccountController.transactions!.length; index++)
                  WalletTxnRow(
                    amount: PriceConverterHelper.convertPrice(myAccountController.transactions![index].amount),
                    subtitle: '${'paid_via'.tr} ${myAccountController.transactions![index].method?.replaceAll('_', ' ').capitalize??''}',
                    date: myAccountController.transactions![index].paymentTime.toString(),
                    showDivider: index != myAccountController.transactions!.length - 1,
                  ),
              ]),
            ],
          ),
        ) : Center(child: WalletEmpty(text: 'no_transaction_found'.tr)) : const Center(child: CircularProgressIndicator());
      }),
    );
  }
}
