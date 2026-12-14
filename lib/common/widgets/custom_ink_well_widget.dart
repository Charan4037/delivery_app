import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';

class CustomInkWellWidget extends StatelessWidget {
  final double? radius;
  final Widget child;
  final VoidCallback onTap;
  final Color? highlightColor;
  const CustomInkWellWidget({super.key, this.radius,required this.child,required this.onTap, this.highlightColor});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    // A soft green wash on press / hover (white wash in dark mode), instead of the old heavy grey.
    final Color wash = t.dark ? Colors.white : t.brand;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius ?? 0.0),
        highlightColor: highlightColor ?? wash.withValues(alpha: t.dark ? 0.08 : 0.08),
        hoverColor: wash.withValues(alpha: t.dark ? 0.06 : 0.05),
        splashColor: wash.withValues(alpha: t.dark ? 0.1 : 0.12),
        child: child,
      ),
    );
  }
}
