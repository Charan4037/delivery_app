import 'package:country_code_picker/country_code_picker.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sixam_mart_delivery/common/widgets/code_picker_widget.dart';

class CustomTextFieldWidget extends StatefulWidget {
  final String hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final TextInputType inputType;
  final TextInputAction inputAction;
  final bool isPassword;
  final Function? onChanged;
  final Function? onSubmit;
  final bool isEnabled;
  final int maxLines;
  final TextCapitalization capitalization;
  final IconData? prefixIcon;
  final bool divider;
  final bool showTitle;
  final String? prefixImage;
  final double prefixSize;
  final double iconSize;
  final bool isPhone;
  final String? countryDialCode;
  final Function(CountryCode countryCode)? onCountryChanged;
  final bool border;
  final bool isRequired;
  final bool showLabelText;
  final String? labelText;
  final double? labelTextSize;

  const CustomTextFieldWidget({
    super.key,
    this.hintText = 'Write something...',
    this.controller,
    this.focusNode,
    this.nextFocus,
    this.isEnabled = true,
    this.inputType = TextInputType.text,
    this.inputAction = TextInputAction.next,
    this.maxLines = 1,
    this.onSubmit,
    this.onChanged,
    this.prefixIcon,
    this.capitalization = TextCapitalization.none,
    this.isPassword = false,
    this.divider = false,
    this.showTitle = false,
    this.prefixImage,
    this.prefixSize = Dimensions.paddingSizeSmall,
    this.iconSize = 18,
    this.isPhone = false,
    this.countryDialCode,
    this.onCountryChanged,
    this.border = true,
    this.isRequired = false,
    this.showLabelText = true,
    this.labelText,
    this.labelTextSize,
  });

  @override
  CustomTextFieldWidgetState createState() => CustomTextFieldWidgetState();
}

class CustomTextFieldWidgetState extends State<CustomTextFieldWidget> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      widget.showTitle ? Text(widget.hintText, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textMuted)) : const SizedBox(),
      SizedBox(height: widget.showTitle ? Dimensions.paddingSizeExtraSmall : 0),

      TextField(
        maxLines: widget.maxLines,
        controller: widget.controller,
        focusNode: widget.focusNode,
        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.text),
        textInputAction: widget.inputAction,
        keyboardType: widget.inputType,
        cursorColor: Theme.of(context).primaryColor,
        textCapitalization: widget.capitalization,
        enabled: widget.isEnabled,
        autofocus: false,
        obscureText: widget.isPassword ? _obscureText : false,
        inputFormatters: widget.inputType == TextInputType.phone ? <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp('[0-9+]'))] : null,
        decoration: InputDecoration(
          border: _border(context, _lineColor(t), 1),
          enabledBorder: _border(context, _lineColor(t), 1),
          disabledBorder: _border(context, _lineColor(t).withValues(alpha: 0.6), 1),
          focusedBorder: _border(context, widget.border ? t.brand : Colors.transparent, 1.6),
          errorBorder: _border(context, Theme.of(context).colorScheme.error, 1),
          focusedErrorBorder: _border(context, Theme.of(context).colorScheme.error, 1.6),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: widget.maxLines > 1 ? 14 : 15),
          isDense: true,
          hintText: widget.hintText,
          fillColor: widget.isEnabled ? t.card : Color.alphaBlend(Theme.of(context).disabledColor.withValues(alpha: 0.1), t.card),
          hintStyle: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge, color: t.dark ? Colors.white.withValues(alpha: 0.4) : Theme.of(context).hintColor),
          filled: true,
          labelStyle : widget.showLabelText ? robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.textMuted) : null,
          floatingLabelStyle: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.brand),
          label: widget.showLabelText ? Text.rich(TextSpan(children: [
            TextSpan(text: widget.labelText ?? '', style: robotoRegular.copyWith(
              fontSize: widget.labelTextSize ?? Dimensions.fontSizeDefault,
              color: ((widget.focusNode?.hasFocus == true || (widget.controller?.text.isNotEmpty ?? false)) && widget.isEnabled) ? t.textSecondary : t.textMuted,
            )),
            if(widget.isRequired && widget.labelText != null)
              TextSpan(text : ' *', style: robotoRegular.copyWith(color: Theme.of(context).colorScheme.error, fontSize: Dimensions.fontSizeDefault)),
          ])) : null,
          prefixIcon: widget.isPhone ? SizedBox(width: 95, child: Row(children: [
            Container(
              width: 85, height: 50,
              margin: const EdgeInsets.only(right: 0),
              padding: const EdgeInsets.only(left: 5),
              child: Center(
                child: CodePickerWidget(
                  backgroundColor: t.card,
                  dialogBackgroundColor: t.card,
                  flagWidth: 25,
                  padding: EdgeInsets.zero,
                  onChanged: widget.onCountryChanged,
                  initialSelection: widget.countryDialCode,
                  favorite: [widget.countryDialCode!],
                  textStyle: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeDefault, color: t.text,
                  ),
                ),
              ),
            ),

            Container(
              height: 20, width: 1,
              color: t.divider,
            )
          ])) : widget.prefixImage != null && widget.prefixIcon == null ? Padding(
            padding: EdgeInsets.symmetric(horizontal: widget.prefixSize),
            child: Image.asset(widget.prefixImage!, height: 20, width: 20, color: t.textMuted),
          ) : widget.prefixImage == null && widget.prefixIcon != null ? Icon(widget.prefixIcon, size: widget.iconSize, color: t.textMuted) : null,
          suffixIcon: widget.isPassword ? IconButton(
            icon: Icon(_obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: t.textMuted),
            onPressed: _toggle,
          ) : null,
        ),
        onSubmitted: (text) => widget.nextFocus != null ? FocusScope.of(context).requestFocus(widget.nextFocus) : widget.onSubmit != null ? widget.onSubmit!(text) : null,
        onChanged: widget.onChanged as void Function(String)?,
      ),

      widget.divider ? const Padding(padding: EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge), child: Divider()) : const SizedBox(),

    ]);
  }

  Color _lineColor(ProfileTokens t) => t.dark ? Colors.white.withValues(alpha: 0.18) : const Color(0xFFCBD3CE);

  OutlineInputBorder _border(BuildContext context, Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: widget.border ? BorderSide(color: color, width: width) : BorderSide.none,
  );

  void _toggle() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }
}
