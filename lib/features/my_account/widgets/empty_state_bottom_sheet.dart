import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Payment cannot be done yet": a sheet that says why (no payment method, or the balance is below the minimum).
class EmptyStateBottomSheet extends StatelessWidget {
  final bool noPaymentMethod;
  const EmptyStateBottomSheet({super.key, this.noPaymentMethod = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    bool isRideActive = AppConstants.appMode == AppMode.ride;
    final config = Get.find<SplashController>().configModel;
    double minimumPayableAmount = isRideActive ? (config?.minAmountToPayRider ?? 0) : (config?.minAmountToPayDm ?? 0);

    return FlowSheet(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + MediaQuery.paddingOf(context).bottom),
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(mainAxisSize: MainAxisSize.min, children: [

          Text(
            noPaymentMethod ? 'payment_method'.tr : 'insufficient_balance'.tr,
            textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 19, color: t.text),
          ),
          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.neutralTileBorder)),
            child: Column(children: [

              const AppDialogIconBubble(image: Images.emptyPaymentIcon, size: 72, tone: AppDialogTone.info),
              const SizedBox(height: 14),

              Text(
                noPaymentMethod ? 'no_payment_method_is_available'.tr : '${'you_do_not_have_sufficient_balance_to_pay_the_minimum_payable_balance_is'.tr} ${PriceConverterHelper.convertPrice(minimumPayableAmount)}',
                style: robotoMedium.copyWith(fontSize: 14.5, height: 1.45, color: t.textSecondary),
                textAlign: TextAlign.center,
              ),

              if(noPaymentMethod) ...[
                const SizedBox(height: 6),
                Text(
                  'please_contact_the_admin'.tr,
                  style: robotoRegular.copyWith(fontSize: 13, height: 1.4, color: t.textMuted),
                  textAlign: TextAlign.center,
                ),
              ],

            ]),
          ),

        ]))),
      ),
    );
  }
}
