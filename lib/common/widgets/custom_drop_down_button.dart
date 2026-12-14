import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

class CustomDropdownButton extends StatefulWidget {
  final List<String>? items;
  final bool showTitle;
  final bool isBorder;
  final String? hintText;
  final double? borderRadius;
  final Color? backgroundColor;
  final Function(String?)? onChanged;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final FontWeight? titleFontWeight;
  final String? selectedValue;
  final List<DropdownMenuItem<String>>? dropdownMenuItems;
  final List<Widget> Function(BuildContext)? selectedItemBuilder;
  final double? maxHeight;

  const CustomDropdownButton({
    super.key,
    this.items,
    this.showTitle = true,
    this.isBorder = true,
    this.hintText,
    this.borderRadius,
    this.backgroundColor,
    this.onChanged,
    this.validator,
    this.onSaved,
    this.titleFontWeight,
    this.selectedValue,
    this.dropdownMenuItems,
    this.selectedItemBuilder,
    this.maxHeight,
  });

  @override
  State<CustomDropdownButton> createState() => _CustomDropdownButtonState();
}

class _CustomDropdownButtonState extends State<CustomDropdownButton> {

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final double radius = widget.borderRadius ?? 14;

    final List<DropdownMenuItem<String>> menuItems = (widget.dropdownMenuItems ?? widget.items?.map((item) => DropdownMenuItem<String>(
      value: item,
      child: Text(
        item.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: robotoRegular.copyWith(color: t.text, fontSize: Dimensions.fontSizeDefault),
      ),
    )).toList()) ?? [
      DropdownMenuItem<String>(
        value: null,
        child: Text(
          'no_data_available'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: robotoRegular.copyWith(color: t.textMuted, fontSize: Dimensions.fontSizeDefault),
        ),
      )
    ];

    return Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: DropdownButtonFormField2<String>(
        isExpanded: true,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          focusedBorder: _border(_lineColor(t, focused: true), 1.6, radius),
          enabledBorder: _border(_lineColor(t), 1, radius),
          disabledBorder: _border(_lineColor(t), 1, radius),
          focusedErrorBorder: _border(_errorColor(), 1.6, radius),
          errorBorder: _border(_errorColor(), 1.2, radius),
          errorStyle: robotoRegular.copyWith(color: Theme.of(context).colorScheme.error, fontSize: Dimensions.fontSizeSmall),
        ),
        hint: Text(
          widget.hintText ?? 'select_an_option'.tr,
          maxLines: 1, overflow: TextOverflow.ellipsis,
          style: robotoRegular.copyWith(color: t.textMuted, fontSize: Dimensions.fontSizeDefault),
        ),
        value: widget.selectedValue,
        items: menuItems,
        validator: widget.validator ?? (value) {
          if (value == null) {
            return 'please_select_an_option'.tr;
          }
          return null;
        },
        onChanged: widget.onChanged,
        onSaved: widget.onSaved,
        // The chosen value stays on one line and ends with "..." when it is too long.
        selectedItemBuilder: widget.selectedItemBuilder ?? (context) => menuItems.map((item) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: DefaultTextStyle.merge(maxLines: 1, overflow: TextOverflow.ellipsis, child: item.child),
        )).toList(),
        buttonStyleData: ButtonStyleData(
          padding: EdgeInsets.zero,
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) return t.brand.withValues(alpha: 0.1);
            if (states.contains(WidgetState.hovered)) return t.brand.withValues(alpha: 0.05);
            return null;
          }),
        ),
        iconStyleData: IconStyleData(
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: t.textMuted),
          openMenuIcon: Icon(Icons.keyboard_arrow_up_rounded, color: t.brand),
        ),
        dropdownStyleData: DropdownStyleData(
          // never taller than about half the screen, so the list always fits on any device
          maxHeight: (widget.maxHeight ?? 300).clamp(0.0, MediaQuery.of(context).size.height * 0.55).toDouble(),
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.cardBorder),
            boxShadow: t.dark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 16, offset: const Offset(0, 6))],
          ),
        ),
        menuItemStyleData: MenuItemStyleData(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) return t.brand.withValues(alpha: 0.14);
            if (states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) return t.brand.withValues(alpha: 0.08);
            return null;
          }),
          // the option that is chosen right now gets the soft green fill
          selectedMenuItemBuilder: (context, child) => ColoredBox(color: t.tileBg, child: child),
        ),
      ),
    );
  }

  Color _lineColor(ProfileTokens t, {bool focused = false}) {
    if (!widget.isBorder) return Colors.transparent;
    if (focused) return t.brand;
    return t.dark ? Colors.white.withValues(alpha: 0.18) : const Color(0xFFCBD3CE);
  }

  Color _errorColor() => widget.isBorder ? Theme.of(context).colorScheme.error : Colors.transparent;

  OutlineInputBorder _border(Color color, double width, double radius) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      borderSide: BorderSide(width: width, color: color),
    );
  }
}
