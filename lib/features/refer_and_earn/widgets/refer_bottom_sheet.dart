import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/widgets/referral_code_box_widget.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The quick invite sheet opened from the Home card: the sharing picture, "Invite a friend and get rewards", the offer, the code
/// with its copy button and the Invite button. It scrolls when the screen is short.
class ReferBottomSheet extends StatefulWidget {
  const ReferBottomSheet({super.key});

  @override
  State<ReferBottomSheet> createState() => _ReferBottomSheetState();
}

class _ReferBottomSheetState extends State<ReferBottomSheet> {
  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    var config = Get.find<SplashController>().configModel;
    bool isRideActive = AppConstants.appMode == AppMode.ride;
    double referralAmount = isRideActive ? (config?.riderReferralData?.referalAmount ?? 0) :  (config?.dmReferralData?.referalAmount ?? 0);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
      child: FlowSheet(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.of(context).padding.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            Center(child: Image.asset(Images.shareImage, width: 130)),
            const SizedBox(height: 14),

            Text('invite_friend_getRewards'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 19, height: 1.25, color: t.text)),
            const SizedBox(height: 8),

            Text.rich(
              TextSpan(
                text: 'referral_bottom_sheet_note'.tr,
                style: robotoRegular.copyWith(fontSize: 14, height: 1.5, color: t.textMuted),
                children: [
                  TextSpan(text: '  ${PriceConverterHelper.convertPrice(referralAmount)}  ', style: robotoBold.copyWith(fontSize: 14.5, color: t.text)),
                  TextSpan(text: 'wallet_balance'.tr),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 22),

            const ReferralCodeBox(),
            const SizedBox(height: 18),

            CustomButtonWidget(
              onPressed: () async{
                await shareReferralInvite();
              },
              icon: Icons.share_rounded,
              buttonText: 'invite_friends'.tr,
            ),
          ]),
        ),
      ),
    );
  }
}
