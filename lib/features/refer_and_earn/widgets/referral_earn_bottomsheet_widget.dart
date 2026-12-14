import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/styles.dart';


/// "How the referrer earns": a sheet with a round close button, a bold title, a short line, and a soft card with the four rules,
/// each with a small green dot.
class ReferralEarnBottomSheetWidget extends StatelessWidget {
  const ReferralEarnBottomSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    var config = Get.find<SplashController>().configModel;
    bool isRideActive = AppConstants.appMode == AppMode.ride;
    double referralAmount = isRideActive ? (config?.riderReferralData?.referalAmount ?? 0) :  (config?.dmReferralData?.referalAmount ?? 0);

    final TextStyle ruleStyle = robotoRegular.copyWith(fontSize: 14, height: 1.5, color: t.textSecondary);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      child: FlowSheet(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + MediaQuery.of(context).padding.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: InkWell(
                onTap: ()=> Get.back(),
                customBorder: const CircleBorder(),
                child: Container(
                  height: 34, width: 34,
                  decoration: BoxDecoration(color: t.neutralTileBg, shape: BoxShape.circle, border: Border.all(color: t.neutralTileBorder)),
                  child: Icon(Icons.close_rounded, size: 18, color: t.neutralIcon),
                ),
              ),
            ),

            Text('how_referrer_earn_work'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text)),
            const SizedBox(height: 8),

            Text('following_you_will_know'.tr, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: t.textMuted)),
            const SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(
                color: t.dark ? t.brand.withValues(alpha: 0.10) : const Color(0xFFF1F9F4),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: t.tileBorder),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                _Rule(child: Text('share_your_referral'.tr, style: ruleStyle)),

                _Rule(child: Text('when_your_friend_or_family'.tr, style: ruleStyle)),

                _Rule(child: Text.rich(TextSpan(
                  text: '${'you_will_receive_a'.tr} ',
                  style: ruleStyle,
                  children: [
                    TextSpan(text: '${PriceConverterHelper.convertPrice(referralAmount)} ', style: robotoBold.copyWith(fontSize: 14, height: 1.5, color: t.text)),
                    TextSpan(text: '${'when_your_friend_complete'.tr} '),
                  ],
                ))),

                _Rule(last: true, child: Text('your_friend_will'.tr, style: ruleStyle)),

              ]),
            ),

          ]),
        ),
      ),
    );
  }
}

/// One rule: a small green dot, then the text.
class _Rule extends StatelessWidget {
  final Widget child;
  final bool last;
  const _Rule({required this.child, this.last = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Container(height: 7, width: 7, decoration: BoxDecoration(color: t.brand, shape: BoxShape.circle)),
        ),
        const SizedBox(width: 12),
        Expanded(child: child),
      ]),
    );
  }
}
