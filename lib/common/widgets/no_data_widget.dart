import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Nothing here yet": a soft round badge with the picture, and a quiet line under it. Scrolls if the space is tiny, so it never overflows.
class NoDataWidget extends StatelessWidget {
  final String? title;
  const NoDataWidget({super.key, this.title});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [

          Container(
            height: 104, width: 104,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
            child: Image.asset(
              title == 'no_review_found' || title == 'no_review_saved_yet' ? Images.noReview : Images.noDataFound,
              width: 54, height: 54, fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 16),

          Text(
            title != null ? title!.tr : 'no_data_found'.tr,
            style: robotoMedium.copyWith(color: t.textMuted, fontSize: 15, height: 1.35),
            textAlign: TextAlign.center,
          ),

        ]),
      ),
    );
  }
}
