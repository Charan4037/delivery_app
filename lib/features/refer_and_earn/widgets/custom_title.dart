import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// A bold section title with an optional small picture after it and an optional figure at the far end.
class CustomTitle extends StatelessWidget {
  final String title;
  final Color? color;
  final String? icon;
  final String? count;
  final double? fontSize;
  const CustomTitle({super.key, required this.title, this.color, this.icon, this.count,this.fontSize});
  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(padding: const EdgeInsets.fromLTRB(0, Dimensions.paddingSizeDefault, 0, 0),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [

        Expanded(child: Row(children: [
          Flexible(child: Text(
            title.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: fontSize ?? 17, height: 1.25, color: color ?? t.text),
          )),

          if(icon!=null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Image.asset(icon!,height: 15,width: 15),
            ),
        ])),

        if(count!=null) ...[
          const SizedBox(width: 8),
          Text(
            count.toString(),
            style: robotoBold.copyWith(fontSize: 16, color: t.textMuted),
          ),
        ],
      ],
      ),
    );
  }
}
