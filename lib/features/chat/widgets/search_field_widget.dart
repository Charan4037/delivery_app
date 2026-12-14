import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The search box of the conversation list: a white rounded field with a thin border and a light shadow, the search (or clear)
/// button at its end, and a green outline while typing.
class SearchFieldWidget extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData suffixIcon;
  final Function iconPressed;
  final Function? onSubmit;
  final Function? onChanged;
  const SearchFieldWidget({super.key, required this.controller, required this.hint, required this.suffixIcon,
    required this.iconPressed, this.onSubmit, this.onChanged});

  @override
  State<SearchFieldWidget> createState() => _SearchFieldWidgetState();
}

class _SearchFieldWidgetState extends State<SearchFieldWidget> {
  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(14);

    return Container(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: t.cardShadow),
      child: TextField(
        controller: widget.controller,
        textInputAction: TextInputAction.search,
        style: robotoRegular.copyWith(color: t.text),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: t.textMuted),
          border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: t.cardBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: t.cardBorder)),
          focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: t.brand, width: 1.4)),
          filled: true, fillColor: t.card,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixIcon: IconButton(
            onPressed: widget.iconPressed as void Function()?,
            icon: Icon(widget.suffixIcon, color: t.textMuted, size: 22, textDirection: TextDirection.ltr),
          ),
        ),
        onSubmitted: widget.onSubmit as void Function(String)?,
        onChanged: widget.onChanged as void Function(String)?,
      ),
    );
  }
}
