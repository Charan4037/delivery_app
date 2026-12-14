import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

class CodePickerWidget extends StatefulWidget {
  final ValueChanged<CountryCode>? onChanged;
  final ValueChanged<CountryCode>? onInit;
  final String? initialSelection;
  final List<String>? favorite;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? padding;
  final bool? showCountryOnly;
  final InputDecoration? searchDecoration;
  final TextStyle? searchStyle;
  final TextStyle? dialogTextStyle;
  final WidgetBuilder? emptySearchBuilder;
  final Function(CountryCode)? builder;
  final bool? enabled;
  final TextOverflow? textOverflow;
  final Icon? closeIcon;
  final Color? barrierColor;
  final Color? backgroundColor;
  final BoxDecoration? boxDecoration;
  final Size? dialogSize;
  final Color? dialogBackgroundColor;
  final List<String>? countryFilter;
  final bool? showOnlyCountryWhenClosed;
  final bool? alignLeft;
  final bool? showFlag;
  final bool? hideMainText;
  final bool? showFlagMain;
  final bool? showFlagDialog;
  final double? flagWidth;
  final Comparator<CountryCode>? comparator;
  final bool? hideSearch;
  final bool? showDropDownButton;
  final Decoration? flagDecoration;
  final List<Map<String, String>>? countryList;

  const CodePickerWidget({
    this.onChanged,
    this.onInit,
    this.initialSelection,
    this.favorite = const [],
    this.textStyle,
    this.padding = const EdgeInsets.all(8.0),
    this.showCountryOnly = false,
    this.searchDecoration = const InputDecoration(),
    this.searchStyle,
    this.dialogTextStyle,
    this.emptySearchBuilder,
    this.showOnlyCountryWhenClosed = false,
    this.alignLeft = false,
    this.showFlag = true,
    this.showFlagDialog,
    this.hideMainText = false,
    this.showFlagMain,
    this.flagDecoration,
    this.builder,
    this.flagWidth = 32.0,
    this.enabled = true,
    this.textOverflow = TextOverflow.ellipsis,
    this.barrierColor,
    this.backgroundColor,
    this.boxDecoration,
    this.comparator,
    this.countryFilter,
    this.hideSearch = false,
    this.showDropDownButton = false,
    this.dialogSize,
    this.dialogBackgroundColor,
    this.closeIcon = const Icon(Icons.close),
    this.countryList = codes,
    super.key,
  });
  @override
  State<CodePickerWidget> createState() => _CodePickerWidgetState();
}

class _CodePickerWidgetState extends State<CodePickerWidget> {

  CountryCode? selectedItem;
  List<CountryCode>? elements = [];
  List<CountryCode>? favoriteElements = [];

  List<CountryCode> getCountryList(){
    List<Map<String, String>> jsonList = widget.countryList != null? widget.countryList! : [];

    List<CountryCode> elements =
    jsonList.map((json) => CountryCode.fromJson(json)).toList();

    if (widget.comparator != null) {
      elements.sort(widget.comparator);
    }

    if (widget.countryFilter != null && widget.countryFilter!.isNotEmpty) {
      final uppercaseCustomList =
      widget.countryFilter!.map((c) => c.toUpperCase()).toList();
      elements = elements
          .where((c) =>
      uppercaseCustomList.contains(c.code) ||
          uppercaseCustomList.contains(c.name) ||
          uppercaseCustomList.contains(c.dialCode))
          .toList();
    }
    return elements;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    elements = elements!.map((e) => e.localize(context)).toList();
    _onInit(selectedItem!);
  }

  @override
  void didUpdateWidget(CodePickerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSelection != widget.initialSelection) {
      if (widget.initialSelection != null) {
        selectedItem = elements!.firstWhere(
                (e) =>
            (e.code!.toUpperCase() ==
                widget.initialSelection!.toUpperCase()) ||
                (e.dialCode == widget.initialSelection) ||
                (e.name!.toUpperCase() ==
                    widget.initialSelection!.toUpperCase()),
            orElse: () => elements![0]);
      } else {
        selectedItem = elements![0];
      }
      _onInit(selectedItem!);
    }
  }

  @override
  void initState() {
    super.initState();
    elements = getCountryList();
    if(widget.countryList != null && widget.countryList!.isNotEmpty){
      if (widget.initialSelection != null) {
        selectedItem = elements!.firstWhere(
                (e) =>
            (e.code!.toUpperCase() == widget.initialSelection!.toUpperCase()) ||
                (e.dialCode == widget.initialSelection) ||
                (e.name!.toUpperCase() == widget.initialSelection!.toUpperCase()),
            orElse: () => elements![0]);
      } else {
        selectedItem = elements![0];
      }

      favoriteElements = elements!.where((e) =>
      widget.favorite!.firstWhereOrNull((f) =>
      e.code!.toUpperCase() == f.toUpperCase() ||
          e.dialCode == f ||
          e.name!.toUpperCase() == f.toUpperCase()) !=
          null)
          .toList();
    }

  }

  /// The search box of the country list, in the same look as the app's other inputs (round corners, thin line, green when typing).
  InputDecoration _searchDecoration(ProfileTokens t) {
    final InputDecoration custom = widget.searchDecoration ?? const InputDecoration();
    // A search box handed in by a screen is respected as it is.
    if (custom != const InputDecoration()) {
      return custom;
    }
    final Color line = t.dark ? Colors.white.withValues(alpha: 0.18) : const Color(0xFFCBD3CE);
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: color, width: width),
    );
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: t.dark ? Colors.white.withValues(alpha: 0.06) : t.page,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      prefixIcon: Icon(Icons.search_rounded, color: t.textMuted),
      hintStyle: robotoRegular.copyWith(color: t.textMuted, fontSize: Dimensions.fontSizeDefault),
      border: border(line, 1),
      enabledBorder: border(line, 1),
      focusedBorder: border(t.brand, 1.6),
    );
  }

  /// Everything the list needs to look right on the card colour, in both light and dark mode.
  Widget _buildSelectionDialog({required ProfileTokens t, Size? size, BoxDecoration? decoration}) {
    return DefaultTextStyle.merge(
      style: TextStyle(color: t.text),
      child: SelectionDialog(
        elements!,
        favoriteElements!,
        showCountryOnly: widget.showCountryOnly,
        emptySearchBuilder: widget.emptySearchBuilder,
        searchDecoration: _searchDecoration(t),
        searchStyle: widget.searchStyle ?? robotoRegular.copyWith(color: t.text, fontSize: Dimensions.fontSizeDefault),
        textStyle: widget.dialogTextStyle ?? robotoRegular.copyWith(color: t.text, fontSize: Dimensions.fontSizeDefault),
        boxDecoration: decoration,
        showFlag: widget.showFlagDialog ?? widget.showFlag,
        flagWidth: widget.flagWidth!,
        size: size,
        backgroundColor: widget.dialogBackgroundColor ?? t.card,
        barrierColor: widget.barrierColor,
        hideSearch: widget.hideSearch!,
        closeIcon: widget.closeIcon != null
            ? Icon(widget.closeIcon!.icon, color: widget.closeIcon!.color ?? t.textMuted)
            : null,
        flagDecoration: widget.flagDecoration,
        hideHeaderText: false,
        headerAlignment: MainAxisAlignment.start,
        headerTextStyle: robotoMedium.copyWith(color: t.text),
        topBarPadding: EdgeInsets.zero,
        searchPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        dialogItemPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
  }

  void showCountryCodePickerDialog() {
    final ProfileTokens t = ProfileTokens.of(context);
    // No fill of its own, so the taps ripple on the dialog's surface instead of being hidden behind it.
    final BoxDecoration decoration = widget.boxDecoration ?? const BoxDecoration();
    final Color surface = widget.dialogBackgroundColor ?? t.card;

    if (!GetPlatform.isAndroid && !GetPlatform.isIOS) {
      showDialog(
        barrierColor: widget.barrierColor ?? Colors.black.withValues(alpha: t.dark ? 0.6 : 0.4),
        context: context,
        builder: (context) => Center(
          child: Container(
            constraints: const BoxConstraints(maxHeight: 500, maxWidth: 400),
            child: Dialog(
              backgroundColor: surface,
              surfaceTintColor: Colors.transparent,
              clipBehavior: Clip.antiAlias,
              insetPadding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: t.cardBorder),
              ),
              child: _buildSelectionDialog(t: t, size: widget.dialogSize, decoration: decoration),
            ),
          ),
        ),
      ).then((e) {
        if (e != null) {
          setState(() {
            selectedItem = e;
          });

          _publishSelection(e);
        }
      });
    } else {
      Get.bottomSheet(
        // The list moves up with the keyboard and stays clear of the phone's bottom bar.
        Builder(builder: (sheetContext) {
          final MediaQueryData mq = MediaQuery.of(sheetContext);
          final double screenHeight = mq.size.height;
          final double wanted = mq.viewInsets.bottom > 0 ? screenHeight * 0.85 : screenHeight * 0.5;
          final double available = screenHeight - mq.viewInsets.bottom - mq.padding.top - mq.padding.bottom - 24;
          return Padding(
            padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
            child: SafeArea(
              top: false,
              child: _buildSelectionDialog(
                t: t, decoration: decoration,
                size: Size(mq.size.width, (wanted < available ? wanted : available).clamp(160.0, double.infinity).toDouble()),
              ),
            ),
          );
        }),
        backgroundColor: surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        clipBehavior: Clip.antiAlias,
        isScrollControlled: true,
      ).then((e) {
        if (e != null) {
          setState(() {
            selectedItem = e;
          });

          _publishSelection(e);
        }
      });
    }
  }

  void _publishSelection(CountryCode e) {
    if (widget.onChanged != null) {
      widget.onChanged!(e);
    }
  }

  void _onInit(CountryCode e) {
    if (widget.onInit != null) {
      widget.onInit!(e);
    }
  }


  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    Widget child;
    if (widget.builder != null) {
      child = InkWell(
        onTap: showCountryCodePickerDialog,
        child: widget.builder!(selectedItem!),
      );
    } else {
      child = InkWell(
        onTap: widget.enabled! ? showCountryCodePickerDialog : null,
        borderRadius: BorderRadius.circular(10),
        child: Flex(
          direction: Axis.horizontal,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (widget.showFlagMain != null ? widget.showFlagMain! : widget.showFlag!)
              Flexible(
                flex: 0,
                fit: widget.alignLeft! ? FlexFit.tight : FlexFit.loose,
                child: Container(
                  clipBehavior: widget.flagDecoration == null
                      ? Clip.none
                      : Clip.hardEdge,
                  decoration: widget.flagDecoration,
                  margin: widget.alignLeft!
                      ? const EdgeInsets.only(right: 0.0, left: 0)
                      : const EdgeInsets.only(right: 0.0, left: 0),
                  child: Image.asset(
                    selectedItem!.flagUri!,
                    package: 'country_code_picker',
                    width: widget.flagWidth,
                  ),
                ),
              ),
            const SizedBox(width: 5),

            if (!widget.hideMainText!)
              Flexible(
                fit: widget.alignLeft! ? FlexFit.tight : FlexFit.loose,
                child: Text(
                  widget.showOnlyCountryWhenClosed!
                      ? selectedItem!.toCountryStringOnly()
                      : selectedItem.toString(),
                  style:
                  widget.textStyle ?? Theme.of(context).textTheme.labelLarge,
                  maxLines: 1,
                  overflow: widget.textOverflow,
                ),
              ),
            if (widget.showDropDownButton!)
              Icon(
                Icons.arrow_drop_down,
                color: t.chevron,
                size: widget.flagWidth,
              ),
          ],
        ),
      );
    }
    return child;
  }
}
