import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// One tick-box choice (a cancellation reason): a rounded row with the text on the left and a square tick on the right.
/// The chosen one gets a green outline and a soft green fill.
class CustomCheckBoxWidget extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onClick;
  const CustomCheckBoxWidget({super.key, required this.title, required this.value, required this.onClick});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(14);

    return Semantics(
      button: true, checked: value,
      child: Material(
        color: value ? (t.dark ? t.brand.withValues(alpha: 0.12) : const Color(0xFFF1F9F4)) : t.card,
        borderRadius: radius,
        child: InkWell(
          onTap: () => onClick(!value),
          borderRadius: radius,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: value ? t.brand : t.cardBorder, width: value ? 1.6 : 1),
            ),
            child: Row(children: [
              Expanded(child: Text(
                title, maxLines: 3, overflow: TextOverflow.ellipsis,
                style: (value ? robotoBold : robotoMedium).copyWith(fontSize: 14.5, height: 1.3, color: t.text),
              )),
              const SizedBox(width: 12),

              /// the square tick
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 22, width: 22,
                decoration: BoxDecoration(
                  color: value ? t.brand : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: value ? t.brand : t.neutralTileBorder, width: 1.6),
                ),
                child: value ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
