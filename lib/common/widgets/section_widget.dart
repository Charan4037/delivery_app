import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

class SectionWidget extends StatelessWidget {
  final String title;
  final Widget child;
  const SectionWidget({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text)),
      const SizedBox(height: 10),

      Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: t.card,
          border: Border.all(color: t.cardBorder),
          boxShadow: t.cardShadow,
        ),
        padding: const EdgeInsets.all(14),
        child: child,
      ),
    ]);
  }
}
