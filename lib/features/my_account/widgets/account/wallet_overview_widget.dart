import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/empty_state_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/payment_method_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/tab_section_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/transaction_section_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_attention_alert_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/withdrawal_bottomsheet.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';

/// The first page of My Account: the balance panel, the money at a glance and the lists (withdraw requests, payments, wallet earnings).
class WalletOverviewWidget extends StatelessWidget {
  const WalletOverviewWidget({super.key});

  /// "Adjust payments": asks first, then settles cash in hand against the balance.
  void _showAdjustmentDialog(BuildContext context) {
    showDialog(context: context, builder: (BuildContext context) {
      return GetBuilder<MyAccountController>(builder: (myAccountController) {
        return AppDialogShell(
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [

              const AppDialogIconBubble(icon: Icons.sync_alt_rounded, tone: AppDialogTone.info),
              const SizedBox(height: 18),

              AppDialogTexts(title: 'cash_adjustment'.tr, description: 'cash_adjustment_description'.tr),
              const SizedBox(height: 24),

              !myAccountController.isLoading ? Row(children: [
                Expanded(child: AppDialogButton(label: 'cancel'.tr, kind: AppDialogButtonKind.quiet, onTap: () => Get.back())),
                const SizedBox(width: 12),
                Expanded(child: AppDialogButton(label: 'ok'.tr, onTap: () => myAccountController.makeWalletAdjustment())),
              ]) : const AppDialogBusy(),

            ]),
          ),
        );
      });
    });
  }

  /// "Pay now": opens the payment methods, or says why it cannot be done yet.
  void _onPayNow(ProfileController profileController) {
    bool isRideActive = AppConstants.appMode == AppMode.ride;
    final config = Get.find<SplashController>().configModel;
    double minimumPayableAmount = isRideActive ? (config?.minAmountToPayRider ?? 0) : (config?.minAmountToPayDm ?? 0);

    if(Get.find<SplashController>().configModel!.activePaymentMethodList!.isEmpty || !Get.find<SplashController>().configModel!.digitalPayment!){
      showCustomBottomSheet(child: EmptyStateBottomSheet(noPaymentMethod: Get.find<SplashController>().configModel!.activePaymentMethodList!.isEmpty || !Get.find<SplashController>().configModel!.digitalPayment!));
    }else if(minimumPayableAmount > profileController.profileModel!.payableBalance!){
      showCustomBottomSheet(child: const EmptyStateBottomSheet());
    }else{
      showCustomBottomSheet(child: const PaymentMethodBottomSheetWidget());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GetBuilder<MyAccountController>(builder: (myAccountController) {
        return GetBuilder<ProfileController>(builder: (profileController) {

          bool isPayable = profileController.profileModel != null && profileController.profileModel!.showPayNowButton == true;
          bool isAdjust = profileController.profileModel != null && profileController.profileModel!.adjustable == true;
          bool isAutomatedDisbursement =  Get.find<SplashController>().configModel?.disbursementType == 'automated';

          if(profileController.profileModel == null || myAccountController.transactions == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final bool showAlert = (profileController.profileModel?.overFlowWarning ?? false) || (profileController.profileModel?.overFlowBlockWarning ?? false);
          final bool adjustMode = isAdjust && !isPayable;

          return Column(children: [

            Expanded(
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [

                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                      /// the balance and what can be done with it
                      WalletHeroCard(
                        label: (adjustMode || isPayable) ? 'pay_able_balance'.tr : 'withdrawable_balance'.tr,
                        hint: adjustMode ? null : (isPayable ? 'you_can_pay_the_amount_to_the_admin'.tr : 'you_can_send_withdraw_request_to_admin'.tr),
                        amount: (adjustMode || isPayable) ? profileController.profileModel!.payableBalance : profileController.profileModel!.withDrawableBalance,
                        actions: [
                          if(adjustMode)
                            WalletHeroButton(label: 'adjust_payments'.tr, icon: Icons.sync_alt_rounded, primary: true, onTap: () => _showAdjustmentDialog(context))
                          else if(isPayable)
                            WalletHeroButton(label: 'pay_now'.tr, icon: Icons.payments_rounded, primary: true, onTap: () => _onPayNow(profileController))
                          else if(!isAutomatedDisbursement)
                            WalletHeroButton(
                              label: 'withdraw'.tr, icon: Icons.north_east_rounded, primary: true,
                              onTap: () => showCustomBottomSheet(child: WithdrawBottomSheet(withdrawAmount: profileController.profileModel?.withDrawableBalance ?? 0)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      /// the money at a glance (each pair is as tall as its taller tile)
                      if(adjustMode) ...[
                        WalletStatTile(label: 'withdrawable_balance'.tr, value: profileController.profileModel!.withDrawableBalance, icon: Icons.account_balance_wallet_outlined, tone: WalletTone.green, wide: true),
                        const SizedBox(height: 12),
                      ],
                      WalletTilePair(
                        left: WalletStatTile(label: 'pending_withdraw'.tr, value: profileController.profileModel?.pendingWithdraw ?? 0, icon: Icons.hourglass_top_rounded, tone: WalletTone.blue),
                        right: WalletStatTile(label: 'total_withdrawn'.tr, value: profileController.profileModel?.totalWithdrawn ?? 0, icon: Icons.check_circle_outline_rounded, tone: WalletTone.purple),
                      ),
                      const SizedBox(height: 12),
                      WalletStatTile(label: 'cash_in_hand'.tr, value: profileController.profileModel?.cashInHands ?? 0, icon: Icons.payments_outlined, tone: WalletTone.amber, wide: true),
                      const SizedBox(height: 22),

                      TabSectionWidget(
                        selectedIndex: myAccountController.selectedIndex,
                        onTabChanged: (index) {
                          if (myAccountController.selectedIndex != index) {
                            myAccountController.setIndex(index);
                          }
                        },
                      ),

                    ])),
                  ),

                  TransactionSectionWidget(myAccountController: myAccountController),

                  SliverToBoxAdapter(child: SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom * (showAlert ? 0 : 1))),
                ],
              ),
            ),

            if(showAlert) WalletAttentionAlertWidget(
              isOverFlowBlockWarning: profileController.profileModel?.overFlowBlockWarning ?? false,
            ),

          ]);
        });
      }),
    );
  }
}
