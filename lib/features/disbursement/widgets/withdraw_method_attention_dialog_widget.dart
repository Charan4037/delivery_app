import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The soft red notice that asks the delivery man to set a default withdraw method. It draws its own card; it fills the whole
/// dialog around it, so its corners match the dialog's (radius [Dimensions.radiusDefault]).
class WithdrawMethodAttentionDialogWidget extends StatelessWidget {
  final bool isFromDashboard;
  const WithdrawMethodAttentionDialogWidget({super.key, required this.isFromDashboard});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: context.width * 0.95,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.dark ? Color.alphaBlend(t.danger.withValues(alpha: 0.14), t.card) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: t.dangerBorder),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

        Row(children: [
          Container(
            height: 34, width: 34, alignment: Alignment.center,
            decoration: BoxDecoration(color: t.danger.withValues(alpha: t.dark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(11)),
            child: Image.asset(Images.attentionWarningIcon, width: 20, height: 20),
          ),
          const SizedBox(width: 10),

          Expanded(child: Text('attention_please'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: t.text))),
          const SizedBox(width: 8),

          InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 30, width: 30,
              decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: t.cardBorder)),
              child: Icon(Icons.close_rounded, size: 17, color: t.textMuted),
            ),
          ),
        ]),
        const SizedBox(height: 12),

        RichText(
          text: TextSpan(
            text: '${'withdraw_methods_attention_message'.tr}  ',
            style: robotoRegular.copyWith(fontSize: 13.5, height: 1.45, color: t.textSecondary),
            children: [
              TextSpan(
                recognizer: TapGestureRecognizer()..onTap = () {

                  if(isFromDashboard){
                    Get.back();
                    Get.toNamed(RouteHelper.getWithdrawMethodRoute(isFromDashBoard: isFromDashboard));
                  }else{
                    Get.back();
                  }

                },
                text: 'set_default_withdraw_method'.tr,
                style: robotoBold.copyWith(fontSize: 13.5, height: 1.45, color: t.brandDark, decoration: TextDecoration.underline),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}
