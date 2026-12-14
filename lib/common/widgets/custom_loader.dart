import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';

/// The small rounded box with a green spinner, shown over a page or inside a dialog while something loads.
class CustomLoaderWidget extends StatelessWidget {
  const CustomLoaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    return Center(child: Container(
      height: 88, width: 88,
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.cardBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: t.dark ? 0.35 : 0.12), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      alignment: Alignment.center,
      child: SizedBox(
        height: 30, width: 30,
        child: CircularProgressIndicator(strokeWidth: 3, color: t.brand),
      ),
    ));
  }
}
