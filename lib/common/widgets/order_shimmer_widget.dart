import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

/// The grey placeholder of an order card while the list loads. Uses only flexible widths, so it fits any screen.
class OrderShimmerWidget extends StatelessWidget {
  final bool isEnabled;
  const OrderShimmerWidget({super.key, required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color bone = t.dark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE9EEEB);

    Widget line(double? width, {double height = 14, double radius = 6}) => Shimmer(
      child: Container(height: height, width: width, decoration: BoxDecoration(color: bone, borderRadius: BorderRadius.circular(radius))),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Row(children: [
          line(110, height: 16),
          const Spacer(),
          line(70, height: 22, radius: 11),
        ]),
        const SizedBox(height: 16),

        Row(children: [
          line(34, height: 34, radius: 11),
          const SizedBox(width: 10),
          Expanded(child: line(null)),
        ]),
        const SizedBox(height: 12),

        Row(children: [
          line(34, height: 34, radius: 11),
          const SizedBox(width: 10),
          Expanded(child: line(null)),
        ]),
        const SizedBox(height: 16),

        line(null, height: 46, radius: 14),

      ]),
    );
  }
}
