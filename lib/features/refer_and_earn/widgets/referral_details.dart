import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/controllers/refer_and_earn_controller.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/widgets/referral_code_box_widget.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/widgets/referral_earn_bottomsheet_widget.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The "how it works" part of Refer & Earn: a green panel with the offer, the three steps, the delivery man's code with a copy
/// button, the big Invite button and a small "How it works" link. When the programme is switched off it says so instead.
class ReferralDetails extends StatelessWidget {
  final bool status;
  const ReferralDetails({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    var config = Get.find<SplashController>().configModel;
    bool isRideActive = AppConstants.appMode == AppMode.ride;
    double referralAmount = isRideActive ? (config?.riderReferralData?.referalAmount ?? 0) :  (config?.dmReferralData?.referalAmount ?? 0);

    return Expanded(
      child: GetBuilder<ReferAndEarnController>(builder: (referAndEarnController){
        var config = Get.find<SplashController>().configModel;
        bool referralStatus = isRideActive ? (config?.riderReferralData?.referalStatus ?? false) : (config?.dmReferralData?.referalStatus ?? false);

        return referralStatus ? SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.of(context).padding.bottom),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            /// the offer, on a green panel
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF135B33), Color(0xFF2A9849)]),
                borderRadius: BorderRadius.circular(26),
                boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x331F7A45), blurRadius: 16, offset: Offset(0, 8))],
              ),
              child: Stack(children: [
                Positioned(top: -40, right: -30, child: Container(height: 130, width: 130, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.08)))),
                Positioned(bottom: -34, left: -20, child: Container(height: 100, width: 100, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                  child: Row(children: [

                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('invite_friend_getRewards'.tr, style: robotoBold.copyWith(fontSize: 20, height: 1.25, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text.rich(
                        TextSpan(
                          text: 'referral_bottom_sheet_note'.tr,
                          style: robotoRegular.copyWith(fontSize: 13.5, height: 1.5, color: Colors.white.withValues(alpha: 0.88)),
                          children: [
                            TextSpan(text: '  ${PriceConverterHelper.convertPrice(referralAmount)}  ', style: robotoBold.copyWith(fontSize: 14.5, color: Colors.white)),
                            TextSpan(text: 'wallet_balance'.tr),
                          ],
                        ),
                      ),
                    ])),
                    const SizedBox(width: 12),

                    Container(
                      height: 72, width: 72,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.18), border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5)),
                      child: Center(child: Image.asset(Images.homeReferralIcon, height: 46, width: 46)),
                    ),

                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 16),

            /// the three steps
            FlowCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: Column(children: [
                _StepRow(number: '1', image: Images.referralIcon1, text: 'invite_or_share_the_code'.tr),
                _StepRow(number: '2', image: Images.referralIcon2, text: 'your_friend_sign_up'.tr),
                _StepRow(number: '3', image: Images.referralIcon3, text: 'both_you_and_friend_will'.tr, last: true),
              ]),
            ),
            const SizedBox(height: 16),

            const ReferralCodeBox(),
            const SizedBox(height: 16),

            CustomButtonWidget(
              onPressed: () async{
                await shareReferralInvite();
              },
              icon: Icons.share_rounded,
              buttonText: 'invite_friends'.tr,
            ),
            const SizedBox(height: 14),

            Center(child: InkWell(
              onTap: () => Get.bottomSheet(const ReferralEarnBottomSheetWidget(),isDismissible: false, isScrollControlled: true),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Flexible(child: Text('how_it_works'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(
                    fontSize: 14.5, color: t.brandDark, decoration: TextDecoration.underline, decorationColor: t.brandDark,
                  ))),
                  const SizedBox(width: 6),
                  Icon(Icons.help_outline_rounded, size: 19, color: t.brandDark),
                ]),
              ),
            )),

          ]),
        ) : SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 24 + MediaQuery.of(context).padding.bottom),
          child: FlowCard(
            padding: const EdgeInsets.fromLTRB(22, 30, 22, 30),
            child: Column(children: [

              Container(
                height: 120, width: 120,
                decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                child: Center(child: Image.asset(Images.homeReferralIcon, height: 70, width: 70)),
              ),
              const SizedBox(height: 18),

              Text('stay_tuned_to_earn_big'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 18, height: 1.25, color: t.text)),
              const SizedBox(height: 8),

              Text(
                'our_refer_and_earn_program_is_temporarily_paused'.tr, textAlign: TextAlign.center,
                style: robotoRegular.copyWith(fontSize: 14.5, height: 1.5, color: t.textMuted),
              ),

            ]),
          ),
        );
      }),
    );
  }
}

/// One step: a green numbered disc, the picture of the step in a soft tile and the sentence. A thin line under it unless [last].
class _StepRow extends StatelessWidget {
  final String number;
  final String image;
  final String text;
  final bool last;
  const _StepRow({required this.number, required this.image, required this.text, this.last = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.only(bottom: 10),
      margin: EdgeInsets.only(bottom: last ? 0 : 10),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: t.divider))),
      child: Row(children: [

        Container(
          height: 28, width: 28, alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: t.brand),
          child: Text(number, style: robotoBold.copyWith(fontSize: 13.5, color: Colors.white)),
        ),
        const SizedBox(width: 12),

        Container(
          height: 42, width: 42,
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(13), border: Border.all(color: t.tileBorder)),
          child: Center(child: Image.asset(image, height: 22, width: 22, color: t.brandDark)),
        ),
        const SizedBox(width: 12),

        Expanded(child: Text(text, style: robotoMedium.copyWith(fontSize: 14, height: 1.35, color: t.textSecondary))),

      ]),
    );
  }
}
