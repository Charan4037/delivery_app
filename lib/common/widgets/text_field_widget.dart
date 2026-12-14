import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// A field with its title above it (bold) and a soft filled box that gets a green outline while you type.
class TextFieldWidget extends StatefulWidget {
  final String? hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final TextInputType inputType;
  final TextInputAction inputAction;
  final int maxLines;
  final bool isPassword;
  final Function? onTap;
  final Function? onChanged;
  final Function? onSubmit;
  final bool isEnabled;
  final TextCapitalization capitalization;
  final Color? fillColor;
  final String? titleName;
  final bool title;
  final bool isRequired;

  const TextFieldWidget({
    super.key,
    this.hintText = '',
    this.controller,
    this.focusNode,
    this.nextFocus,
    this.isEnabled = true,
    this.inputType = TextInputType.text,
    this.inputAction = TextInputAction.next,
    this.maxLines = 1,
    this.onSubmit,
    this.onChanged,
    this.capitalization = TextCapitalization.none,
    this.onTap,
    this.fillColor,
    this.isPassword = false,
    this.titleName,
    this.title = true,
    this.isRequired = false,
  });

  @override
  TextFieldWidgetState createState() => TextFieldWidgetState();
}

class TextFieldWidgetState extends State<TextFieldWidget> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color fill = widget.fillColor ?? (widget.isEnabled
        ? (t.dark ? Colors.white.withValues(alpha: 0.07) : const Color(0xFFF3F6F4))
        : (t.dark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFEDF0EE)));

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: color, width: width),
    );
    final Color line = t.dark ? Colors.white.withValues(alpha: 0.10) : const Color(0xFFE3E9E5);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      widget.title ? Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 2),
        child: Row(children: [
          Flexible(child: Text(
            widget.titleName ?? widget.hintText!, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 13.5, color: t.textSecondary),
          )),
          const SizedBox(width: Dimensions.paddingSizeExtraSmall),

          widget.isEnabled ? const SizedBox() : Flexible(child: Text('(${'non_changeable'.tr})', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeExtraSmall, color: Theme.of(context).colorScheme.error,
          ))),

          widget.isRequired ? Text(' *', style: robotoBold.copyWith(fontSize: 13.5, color: Theme.of(context).colorScheme.error)) : const SizedBox(),
        ]),
      ) : const SizedBox(),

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
          hintText: widget.hintText,
          isDense: true,
          filled: true,
          fillColor: fill,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: widget.maxLines > 1 ? 14 : 15),
          border: border(line, 1),
          enabledBorder: border(line, 1),
          disabledBorder: border(line, 1),
          focusedBorder: border(t.brand, 1.6),
          hintStyle: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault + 1, color: t.dark ? Colors.white.withValues(alpha: 0.4) : Theme.of(context).hintColor),
          suffixIcon: widget.isPassword ? IconButton(
            icon: Icon(_obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: t.textMuted),
            onPressed: _toggle,
          ) : null,
        ),
        onTap: widget.onTap as void Function()?,
        onSubmitted: (text) => widget.nextFocus != null ? FocusScope.of(context).requestFocus(widget.nextFocus)
            : widget.onSubmit != null ? widget.onSubmit!(text) : null,
        onChanged: widget.onChanged as void Function(String)?,
      ),

    ]);
  }

  void _toggle() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }
}
