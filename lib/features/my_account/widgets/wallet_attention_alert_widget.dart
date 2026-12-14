import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/payment_method_bottom_sheet_widget.dart';

/// The soft red notice at the bottom of the wallet page: the cash in hand is high, with a "pay the due" link when it is blocking.
class WalletAttentionAlertWidget extends StatelessWidget {
  final bool isOverFlowBlockWarning;
  const WalletAttentionAlertWidget({super.key, required this.isOverFlowBlockWarning});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder: (profileController) {
        final ProfileTokens t = ProfileTokens.of(context);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          margin: EdgeInsets.fromLTRB(16, 4, 16, 14 + MediaQuery.paddingOf(context).bottom),
          decoration: BoxDecoration(
            color: t.dark ? Color.alphaBlend(t.danger.withValues(alpha: 0.14), t.card) : const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.dangerBorder),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

            Row(children: [

              Container(
                height: 30, width: 30,
                decoration: BoxDecoration(color: t.danger.withValues(alpha: t.dark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.warning_amber_rounded, size: 18, color: t.danger),
              ),
              const SizedBox(width: 10),

              Expanded(child: Text('attention_please'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: t.text))),

            ]),
            const SizedBox(height: 8),

            isOverFlowBlockWarning ? RichText(
              text: TextSpan(
                text: '${'over_flow_block_warning_message'.tr}  ',
                style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.textSecondary),
                children: [
                  TextSpan(
                    recognizer: TapGestureRecognizer()..onTap = () {

                      bool isRideActive = AppConstants.appMode == AppMode.ride;
                      final config = Get.find<SplashController>().configModel;
                      double minimumPayableAmount = isRideActive ? (config?.minAmountToPayRider ?? 0) : (config?.minAmountToPayDm ?? 0);


                      if(profileController.profileModel!.showPayNowButton!) {
                        showCustomBottomSheet(child: const PaymentMethodBottomSheetWidget(), useGetX: false, maxHeight: MediaQuery.of(context).size.height * 0.8);
                      } else {
                        if(Get.find<SplashController>().configModel!.activePaymentMethodList!.isEmpty || !Get.find<SplashController>().configModel!.digitalPayment!){
                          showCustomSnackBar('currently_there_are_no_payment_options_available_please_contact_admin_regarding_any_payment_process_or_queries'.tr);
                        }else if(minimumPayableAmount > profileController.profileModel!.payableBalance!){
                          showCustomSnackBar('${'you_do_not_have_sufficient_balance_to_pay_the_minimum_payable_balance_is'.tr} ${PriceConverterHelper.convertPrice(minimumPayableAmount)}');
                        }
                      }
                    },
                    text: 'pay_the_due'.tr,
                    style: robotoBold.copyWith(fontSize: 13.5, height: 1.4, color: t.danger, decoration: TextDecoration.underline, decorationColor: t.danger),
                  ),
                ],
              ),
            ) : Text('over_flow_warning_message'.tr, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.textSecondary)),
          ]),
        );
      }
    );
  }
}
