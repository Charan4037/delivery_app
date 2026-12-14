import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/string_extension.dart';

/// The list under the three tabs of the wallet page: a title, then one white card with a row per withdraw request / payment /
/// wallet earning (or a calm "nothing here" card).
class TransactionSectionWidget extends StatelessWidget {
  final MyAccountController myAccountController;

  const TransactionSectionWidget({super.key, required this.myAccountController});

  @override
  Widget build(BuildContext context) {
    // Emits slivers so the (potentially long) transaction list builds lazily inside the host
    // CustomScrollView instead of eagerly via a shrinkWrap ListView.
    return SliverMainAxisGroup(slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
        sliver: SliverToBoxAdapter(child: FlowSectionTitle(
          text: myAccountController.selectedIndex == 0 ? 'withdraw_request'.tr : myAccountController.selectedIndex == 1 ? 'transaction_history'.tr : 'wallet_history'.tr,
          padding: const EdgeInsets.only(bottom: 12),
        )),
      ),

      _buildTransactionContent(context),
    ]);
  }

  Widget _buildTransactionContent(BuildContext context) {
    switch (myAccountController.selectedIndex) {
      case 0:
        return EarningListWidget(
          transactions: myAccountController.withdrawRequestList,
          selectedIndex: myAccountController.selectedIndex,
        );
      case 1:
        return EarningListWidget(
          transactions: myAccountController.transactions,
          selectedIndex: myAccountController.selectedIndex,
        );
      case 2:
        return EarningListWidget(
          transactions: myAccountController.walletProvidedTransactions,
          selectedIndex: myAccountController.selectedIndex,
        );
      default:
        return const SliverToBoxAdapter(child: SizedBox());
    }
  }
}


class EarningListWidget extends StatelessWidget {
  final List<dynamic>? transactions;
  final int selectedIndex;
  const EarningListWidget({super.key, required this.transactions, required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    if (transactions == null) {
      return const SliverToBoxAdapter(child: WalletLoader(top: 60));
    }

    if (transactions!.isEmpty) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverToBoxAdapter(child: WalletListCard(children: [
          WalletEmpty(text: selectedIndex == 0 ? 'no_withdraw_found'.tr : selectedIndex == 1 ? 'no_transaction_found'.tr : 'no_wallet_history'.tr),
        ])),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      // DecoratedSliver keeps the white card look while the rows stay a lazy SliverList.
      sliver: DecoratedSliver(
        decoration: walletCardDecoration(t),
        sliver: SliverList(delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = transactions![index];
            return TransactionItemWidget(
              amount: item.amount,
              method: selectedIndex == 0 ? '${'withdraw_via'.tr} ${item.bankName}' : '${selectedIndex == 1 ? 'paid_via'.tr : 'wallet'.tr} ${item.method}',
              date: selectedIndex == 0 ? DateConverterHelper.utcToDateTime(item.requestedAt) : item.paymentTime.toString(),
              status: item.status,
              fromWalletEarning: selectedIndex == 2,
              moneyOut: selectedIndex == 0,
              showDivider: index != transactions!.length - 1,
            );
          },
          childCount: transactions!.length,
        )),
      ),
    );
  }
}

class TransactionItemWidget extends StatelessWidget {
  final double amount;
  final String method;
  final String date;
  final String status;
  final bool fromWalletEarning;
  final bool moneyOut;
  final bool showDivider;
  const TransactionItemWidget({super.key, required this.amount, required this.method, required this.date, required this.status, required this.fromWalletEarning, this.moneyOut = false, this.showDivider = true});

  @override
  Widget build(BuildContext context) {
    return WalletTxnRow(
      amount: PriceConverterHelper.convertPrice(amount),
      subtitle: method.toTitleCase(),
      date: date,
      status: status,
      moneyOut: moneyOut,
      icon: fromWalletEarning ? Icons.account_balance_wallet_outlined : null,
      tone: fromWalletEarning ? WalletTone.green : null,
      showDivider: showDivider,
    );
  }
}
