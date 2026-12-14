import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_icons.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The delivery man's own referral code on a soft green card, with a round copy button on the right. A tap on the button puts the
/// code on the clipboard and says "Copied".
class ReferralCodeBox extends StatelessWidget {
  const ReferralCodeBox({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final String code = Get.find<ProfileController>().profileModel?.refCode ?? '';

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
      decoration: BoxDecoration(
        color: t.tileBg, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.tileBorder, width: 1.5),
      ),
      child: Row(children: [

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('referral_code'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted)),
          const SizedBox(height: 3),
          Text(
            code, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 21, letterSpacing: 1.2, height: 1.2, color: t.text),
          ),
        ])),
        const SizedBox(width: 10),

        Semantics(
          button: true, label: 'copied'.tr,
          child: InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: code)).then((_){
                showCustomSnackBar('copied'.tr, isError: false);
              });
            },
            customBorder: const CircleBorder(),
            child: Container(
              height: 46, width: 46,
              decoration: BoxDecoration(color: t.card, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
              child: Center(child: StrokeIconWidget(ProfileIcons.copy, size: 21, color: t.brandDark, strokeWidth: 2)),
            ),
          ),
        ),

      ]),
    );
  }
}

/// Opens the phone's share sheet with the invitation text and the delivery man's referral code.
Future<void> shareReferralInvite() async {
  await SharePlus.instance.share(
    ShareParams(
      text: 'Greetings, \n${Get.find<SplashController>().configModel?.businessName} is the best delivery platform in the country. Use my referral code "${Get.find<ProfileController>().profileModel?.refCode ?? ''}" while sign-up and get a discount on your first ride/order!',
    ),
  );
}
