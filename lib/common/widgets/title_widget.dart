import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A section heading with an optional count and a green "See all" on the right.
class TitleWidget extends StatelessWidget {
  final String title;
  final Function? onTap;
  final bool showOrderCount;
  final int? orderCount;
  const TitleWidget({super.key, required this.title, this.onTap, this.showOrderCount = false, this.orderCount});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

      Expanded(child: Row(children: [

        /// a small green bar before the heading
        Container(height: 18, width: 4, decoration: BoxDecoration(color: t.brand, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 9),

        Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 18, height: 1.25, color: t.text))),
        if(showOrderCount) Container(
          margin: const EdgeInsetsDirectional.only(start: 8),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: t.tileBorder)),
          child: Text('$orderCount', style: robotoBold.copyWith(fontSize: 12.5, color: t.brandDark)),
        ),

      ])),

      onTap != null ? InkWell(
        onTap: onTap as void Function()?,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 2, 6),
          child: Text('see_all'.tr, style: robotoBold.copyWith(fontSize: 13.5, color: t.brand)),
        ),
      ) : const SizedBox(),
    ]);
  }
}
