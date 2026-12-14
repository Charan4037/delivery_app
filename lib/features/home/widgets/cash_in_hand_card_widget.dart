import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Cash in your hand": a white card with the money icon, the amount, a red "limit exceeded" pill when he is over the limit,
/// and (when he can pay) a full-width green "Pay now" button.
class CashInHandCardWidget extends StatelessWidget {
  final ProfileController profileController;
  const CashInHandCardWidget({super.key, required this.profileController});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    bool isPayable = profileController.profileModel != null && profileController.profileModel?.showPayNowButton == true;

    bool limitExceeded = (profileController.profileModel!.dmMaxMyAccount != null) && (profileController.profileModel!.dmMaxMyAccount! > 0)
        && (profileController.profileModel!.cashInHands! > profileController.profileModel!.dmMaxMyAccount!);

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
      child: FlowCard(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault + 1),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

          Row(children: [

            Container(
              height: 56, width: 56,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.tileBorder)),
              child: Image.asset(Images.payMoney, fit: BoxFit.contain),
            ),
            const SizedBox(width: Dimensions.paddingSizeDefault),

            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                Text('cash_in_your_hand'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.25, color: t.textMuted)),
                const SizedBox(height: 2),

                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      PriceConverterHelper.convertPrice(profileController.profileModel!.cashInHands),
                      maxLines: 1, textDirection: TextDirection.ltr,
                      style: robotoBold.copyWith(fontSize: 26, height: 1.2, color: t.text),
                    ),
                  ),
                ),

                if(limitExceeded) ...[
                  const SizedBox(height: 6),
                  FlowPill(label: 'limit_exceeded'.tr, tone: FlowTone.red),
                ],

              ]),
            ),

          ]),

          if(isPayable) ...[
            const SizedBox(height: Dimensions.paddingSizeDefault),
            FlowButton(label: 'pay_now'.tr, onPressed: () => Get.toNamed(RouteHelper.getMyAccountRoute())),
          ],

        ]),
      ),
    );
  }
}
