import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The "Congratulations, you reached a new level" dialog: the dialog sheet with a small round close button, the award picture on a
/// soft green disc, a bold title, the reward in green, the level line and an OK button.
class LevelCongratulationsDialogWidget extends StatelessWidget {
  final String levelName;
  final String rewardType;
  final String reward;
  const LevelCongratulationsDialogWidget({
    super.key,
    required this.levelName,
    required this.rewardType,
    required this.reward
  });

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);

    return AppDialogShell(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: InkWell(
              onTap: () => Get.back(),
              customBorder: const CircleBorder(),
              child: Container(
                height: 32, width: 32,
                decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle, border: Border.all(color: c.line)),
                child: Icon(Icons.close_rounded, size: 18, color: c.muted),
              ),
            ),
          ),

          Container(
            height: 104, width: 104,
            decoration: BoxDecoration(
              shape: BoxShape.circle, border: Border.all(color: c.green.withValues(alpha: 0.3), width: 1.5),
              color: c.dark ? c.green.withValues(alpha: 0.18) : const Color(0xFFE3F1E8),
            ),
            child: Center(child: Image.asset(Images.levelUpAwardIcon, height: 64, width: 64)),
          ),
          const SizedBox(height: 16),

          Text('congratulations'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 21, height: 1.25, color: c.text)),
          const SizedBox(height: 10),

          if(rewardType == 'wallet' || rewardType == 'loyalty_points')...[
            Text('${'you_have_earned'.tr} '
                '${rewardType == 'wallet' ?
            PriceConverterHelper.convertPrice(double.tryParse(reward) ?? 0) :
            '${(double.tryParse(reward) ?? 0).toInt()} ${'points'.tr}'}',
              textAlign: TextAlign.center,
              style: robotoBold.copyWith(fontSize: 16, height: 1.35, color: c.green),
            ),
            const SizedBox(height: 8),
          ],

          Text(levelName.isNotEmpty ? '${'level_note'.tr}$levelName' : 'maximum_level_note'.tr,
            style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: c.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),

          SizedBox(width: double.infinity, child: AppDialogButton(label: 'ok'.tr, onTap: () => Get.back())),

        ]),
      ),
    );
  }
}
