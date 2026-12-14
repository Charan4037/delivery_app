import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/screens/refer_and_earn_screen.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/widgets/refer_bottom_sheet.dart';
import 'package:sixam_mart_delivery/helper/image_cache_helper.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Invite & get rewards": a soft green card with the title, a line about sharing the code, a green "Invite friends" button and
/// the illustration on the right (hidden on a very narrow card so the text keeps its room).
class ReferralCardWidget extends StatelessWidget {
  const ReferralCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(22);
    const double imageWidth = 96;

    return Material(
      color: t.tileBg, borderRadius: radius,
      child: InkWell(
        onTap: () {
          Get.to(()=> const ReferAndEarnScreen());
        },
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault + 1, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: t.tileBorder)),
          child: LayoutBuilder(builder: (context, constraints) {
            final bool showImage = constraints.maxWidth >= 300;

            return Row(children: [

              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Text('invite_and_get_rewards'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text)),
                  const SizedBox(height: 6),

                  Text(
                    'share_code_with_your_friends'.tr, maxLines: 3, overflow: TextOverflow.ellipsis,
                    style: robotoRegular.copyWith(fontSize: 13, height: 1.35, color: t.textSecondary),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault - 3),

                  // A compact green button; the label shrinks if the phone is very narrow.
                  Material(
                    color: Theme.of(context).primaryColor, borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () {
                        Get.bottomSheet(const ReferBottomSheet(), isScrollControlled: true);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Flexible(child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('invite_friends'.tr, maxLines: 1, style: robotoBold.copyWith(fontSize: 14, color: Colors.white)),
                          )),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded, size: 18, color: Colors.white),
                        ]),
                      ),
                    ),
                  ),

                ]),
              ),

              if(showImage) ...[
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Image.asset(Images.shareImage, width: imageWidth, cacheWidth: context.cacheSize(imageWidth)),
              ],

            ]);
          }),
        ),
      ),
    );
  }
}
