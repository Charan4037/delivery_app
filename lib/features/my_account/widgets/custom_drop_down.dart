import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_dropdown_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// A soft rounded drop-down box (thin outline, white / black fill): shows [title] until something is chosen, and a list on tap.
class CustomDropDown extends StatelessWidget {
  final Function(int, int)? onChange;
  final List<DropdownItem<int>> itemList;
  final String title;
  const CustomDropDown({super.key, this.onChange, required this.itemList, required this.title});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: t.card,
        border: Border.all(color: t.neutralTileBorder),
      ),
      child: CustomDropdown<int>(
        onChange: onChange,
        dropdownButtonStyle: DropdownButtonStyle(
          height: 52,
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          primaryColor: t.text,
        ),
        dropdownStyle: DropdownStyle(
          elevation: 10,
          color: t.card,
          borderRadius: BorderRadius.circular(14),
          padding: const EdgeInsets.all(6),
        ),
        items: itemList,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 15, color: t.textMuted)),
        ),
      ),
    );
  }
}
