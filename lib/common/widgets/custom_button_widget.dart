import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The big action button: 52 high, radius 14, app green. The label shrinks instead of overflowing when it is long or the phone's
/// text is large.
class CustomButtonWidget extends StatelessWidget {
  final Function? onPressed;
  final String buttonText;
  final bool transparent;
  final EdgeInsets? margin;
  final double? height;
  final double? width;
  final double? fontSize;
  final double radius;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? fontColor;
  final bool isLoading;
  final bool isBold;
  final bool isBorder;
  final Color? disabledColor;
  final Color? disabledFontColor;
  final double borderWidth;
  final Color? borderColor;
  final Color? textColor;
  const CustomButtonWidget({super.key, this.onPressed, required this.buttonText, this.transparent = false, this.margin, this.width, this.height,
    this.fontSize, this.radius = 14, this.icon, this.backgroundColor, this.fontColor, this.isLoading = false, this.isBold = true, this.isBorder = false, this.disabledColor, this.disabledFontColor, this.borderColor, this.borderWidth = 1, this.textColor
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool dark = theme.brightness == Brightness.dark;
    final bool disabled = onPressed == null && !isLoading;
    final Color active = textColor ?? fontColor ?? (transparent ? theme.primaryColor : Colors.white);
    final Color bg = disabled ? (disabledColor ?? theme.disabledColor.withValues(alpha: dark ? 0.35 : 0.45)) : transparent ? Colors.transparent : backgroundColor ?? theme.primaryColor;
    final Color fg = disabled ? (disabledFontColor ?? (dark ? Colors.white.withValues(alpha: 0.55) : Colors.white)) : active;
    final BorderRadius r = BorderRadius.circular(radius);
    final double h = height ?? 52;

    final Widget content = isLoading ? Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        height: 16, width: 16,
        child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(active), strokeWidth: 2),
      ),
      const SizedBox(width: Dimensions.paddingSizeSmall),
      Text('loading'.tr, style: robotoMedium.copyWith(color: active)),
    ]) : Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
      if(icon != null) ...[
        Icon(icon, size: 20, color: fg),
        const SizedBox(width: 8),
      ],
      Text(buttonText, maxLines: 1, textAlign: TextAlign.center, style: (isBold ? robotoBold : robotoRegular).copyWith(color: fg, fontSize: fontSize ?? Dimensions.fontSizeLarge)),
    ]);

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: SizedBox(
        width: width ?? double.infinity,
        child: Material(
          color: bg, borderRadius: r,
          child: InkWell(
            onTap: isLoading ? null : onPressed as void Function()?,
            borderRadius: r,
            child: Container(
              constraints: BoxConstraints(minHeight: h),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: isBorder ? BoxDecoration(
                borderRadius: r,
                border: Border.all(color: borderColor ?? theme.disabledColor.withValues(alpha: 0.5), width: borderWidth),
              ) : null,
              child: FittedBox(fit: BoxFit.scaleDown, child: content),
            ),
          ),
        ),
      ),
    );
  }
}
