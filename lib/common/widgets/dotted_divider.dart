import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';

class DottedDivider extends StatelessWidget {
  final double height;
  final double dashWidth;
  final double dashHeight;
  /// When left out, a soft grey-green line (white line in dark mode) is used, so it is visible on both themes.
  final Color? color;

  const DottedDivider({
    super.key,
    this.height = 1,
    this.dashWidth = 4,
    this.dashHeight = 1,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color dashColor = color ?? (t.dark ? Colors.white.withValues(alpha: 0.25) : const Color(0xFFCBD3CE));
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // no dashes when the width is not known (avoids an endless row)
          if (!constraints.hasBoundedWidth) return const SizedBox.shrink();
          final boxWidth = constraints.constrainWidth();
          final dashCount = (boxWidth / (2 * dashWidth)).floor();
          return Flex(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            direction: Axis.horizontal,
            children: List.generate(dashCount, (_) {
              return SizedBox(
                width: dashWidth,
                height: dashHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: dashColor),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
