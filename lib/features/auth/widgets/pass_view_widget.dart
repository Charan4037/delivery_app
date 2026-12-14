import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The password rules under the password field: each one turns green with a tick once it is met, and stays red with a cross until then.
class PassViewWidget extends StatelessWidget {
  const PassViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (authController) {
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Wrap(spacing: 12, runSpacing: 4, children: [

            _View(title: '8_or_more_character'.tr, done: authController.lengthCheck),

            _View(title: '1_number'.tr, done: authController.numberCheck),

            _View(title: '1_upper_case'.tr, done: authController.uppercaseCheck),

            _View(title: '1_lower_case'.tr, done: authController.lowercaseCheck),

            _View(title: '1_special_character'.tr, done: authController.spatialCheck),

          ]),
        );
      }
    );
  }

}

class _View extends StatelessWidget {
  final String title;
  final bool done;
  const _View({required this.title, required this.done});

  @override
  Widget build(BuildContext context){
    final ProfileTokens t = ProfileTokens.of(context);
    final Color color = done ? t.brand : t.danger;

    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(done ? Icons.check_circle_rounded : Icons.cancel_rounded, color: color, size: 14),
      const SizedBox(width: 4),
      Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(color: color, fontSize: 12))),
    ]);
  }
}
