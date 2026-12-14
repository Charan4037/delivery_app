import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DetailsCustomCard extends StatelessWidget {
  final Widget? child;
  final double? width;
  final double? height;
  final double? borderRadius;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final bool isBorder;
  const DetailsCustomCard({super.key, this.child, this.width, this.height, this.borderRadius, this.margin, this.padding, this.isBorder = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity, height: height,
      margin: margin, padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(borderRadius ?? 18),
        border: isBorder ? Border.all(color: Get.isDarkMode ? Colors.white.withValues(alpha: 0.12) : const Color(0xFFDCE4DF), width: 1) : null,
        boxShadow: Get.isDarkMode ? null : const [BoxShadow(color: Color(0x0F14201A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: child,
    );
  }
}
