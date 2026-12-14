import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';

/// The switch between the three money lists (withdraw history, payment history, wallet earning): a soft pill with a sliding green chip.
class TabSectionWidget extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabChanged;

  const TabSectionWidget({super.key, required this.selectedIndex, required this.onTabChanged});

  @override
  Widget build(BuildContext context) {
    return WalletSegmented(
      labels: ['withdraw_history'.tr, 'payment_history'.tr, 'wallet_earning'.tr],
      selected: selectedIndex,
      onChanged: onTabChanged,
    );
  }

}
