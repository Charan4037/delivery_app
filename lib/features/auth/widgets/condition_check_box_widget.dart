import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "I agree with the Terms & Conditions": a tick box (on the sign-up page) or just the sentence, with the green tappable link.
class ConditionCheckBoxWidget extends StatelessWidget {
  final AuthController authController;
  final bool fromSignUp;
  const ConditionCheckBoxWidget({super.key, required this.authController, this.fromSignUp = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Row(mainAxisAlignment: fromSignUp ? MainAxisAlignment.start : MainAxisAlignment.center, children: [

      fromSignUp ? Checkbox(
        activeColor: Theme.of(context).primaryColor,
        visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
        value: authController.acceptTerms,
        onChanged: (bool? isChecked) => authController.toggleTerms(),
      ) : const SizedBox(),

      fromSignUp ? const SizedBox(width: 8) : Text('*', style: robotoRegular.copyWith(color: t.textMuted)),

      Flexible(
        child: RichText(
          textAlign: fromSignUp ? TextAlign.start : TextAlign.center,
          text: TextSpan(children: [
            TextSpan(
              text: 'by_login_i_agree_with_all_the'.tr,
              style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: fromSignUp ? t.textSecondary : t.textMuted),
            ),
            const TextSpan(text: ' '),
            TextSpan(
              recognizer: TapGestureRecognizer()..onTap = () => Get.toNamed(RouteHelper.getTermsRoute()),
              text: 'terms_conditions'.tr,
              style: robotoBold.copyWith(fontSize: 13.5, height: 1.4, color: t.brand),
            ),
          ]),
        ),
      ),

    ]);
  }
}
