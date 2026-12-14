import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';

/// Opens [child] in a rounded bottom sheet that takes the theme's surface colour (white / black) and is never taller than 85 % of the screen.
void showCustomBottomSheet({required Widget child, double? maxHeight, bool useGetX = true}) {
  final BuildContext context = Get.context!;
  final ProfileTokens t = ProfileTokens.of(context);
  const RoundedRectangleBorder shape = RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24)));

  useGetX ? Get.bottomSheet(
    ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight ?? MediaQuery.of(context).size.height * 0.85),
      child: child,
    ),
    isScrollControlled: true, useRootNavigator: true,
    backgroundColor: t.card,
    shape: shape, clipBehavior: Clip.antiAlias,
  ) : showModalBottomSheet(
    isScrollControlled: true, useRootNavigator: true, context: context,
    backgroundColor: t.card,
    shape: shape, clipBehavior: Clip.antiAlias,
    builder: (context) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight ?? MediaQuery.of(context).size.height * 0.85),
        child: child,
      );
    },
  );
}
