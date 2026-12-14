import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_drop_down_button.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/controllers/refer_and_earn_controller.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:intl/intl.dart';

/// "Filter by": a rounded bottom sheet with a date-range choice (this week / month / year / custom), a tile that opens the
/// calendar for a custom range, and Reset / Filter buttons that stay in view while the body scrolls.
class FilterBottomSheetWidget extends StatefulWidget {
  final Function(String? dateRange, String? startDate, String? endDate)? onApply;
  final VoidCallback? onReset;
  final String? startDate;
  final String? endDate;
  final String? type;

  const FilterBottomSheetWidget({
    super.key,
    this.onApply,
    this.onReset, this.startDate, this.endDate, this.type,
  });

  @override
  State<FilterBottomSheetWidget> createState() => _FilterBottomSheetWidgetState();
}

class _FilterBottomSheetWidgetState extends State<FilterBottomSheetWidget> {
  String? _selectedDateRange;
  DateTimeRange? _customDateRange;

  final List<String> _dateRangeOptions = [
    'custom_date_range',
    'this_week',
    'this_month',
    'this_year',
  ];

  @override
  void initState() {
    super.initState();
    if(widget.startDate != null && widget.endDate != null && widget.startDate!.isNotEmpty && widget.endDate!.isNotEmpty) {
      DateTime start = DateTime.parse(widget.startDate!);
      DateTime end = DateTime.parse(widget.endDate!);
      _customDateRange = DateTimeRange(start: start, end: end);
    }

    if(widget.type == 'custom') {
      _selectedDateRange = 'custom_date_range';
    } else {
      _selectedDateRange = widget.type ?? Get.find<ReferAndEarnController>().dateRange ?? 'custom_date_range';
    }
  }

  Future<void> _selectCustomDateRange() async {
    final DateTimeRange? result = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      currentDate: DateTime.now(),
      saveText: 'done'.tr,
      builder: (context, child) {
        final ThemeData theme = Theme.of(context);
        final bool dark = theme.brightness == Brightness.dark;
        /// the calendar follows the app's light / dark theme
        return Theme(
          data: theme.copyWith(
            colorScheme: dark ? ColorScheme.dark(
              primary: theme.primaryColor,
              onPrimary: Colors.white,
              surface: theme.cardColor,
              onSurface: theme.textTheme.bodyLarge!.color!,
            ) : ColorScheme.light(
              primary: theme.primaryColor,
              onPrimary: Colors.white,
              onSurface: theme.textTheme.bodyLarge!.color!,
            ),
          ),
          child: child!,
        );
      },
    );

    if (result != null) {
      setState(() {
        _customDateRange = result;
      });
    }
  }

  String _formatDateRange(DateTimeRange range) {
    final DateFormat formatter = DateFormat('dd MMM yyyy');
    return '${formatter.format(range.start)} - ${formatter.format(range.end)}';
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    /// a rounded sheet (never wider than 520), the body scrolls when there is little room and the buttons stay in view
    return Align(
      alignment: Alignment.bottomCenter, heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: FlowSheet(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            // Title and close button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 8, 0),
              child: Row(children: [
                Expanded(child: Text(
                  'filter_by'.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 18, height: 1.25, color: t.text),
                )),
                IconButton(
                  icon: Icon(Icons.close_rounded, size: 22, color: t.textMuted),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Get.back(),
                ),
              ]),
            ),

            // Content
            Flexible(child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date Range Dropdown
                  CustomDropdownButton(
                    hintText: 'custom_date_range'.tr,
                    dropdownMenuItems: _dateRangeOptions.map((range) => DropdownMenuItem<String>(
                      value: range,
                      child: Text(
                        range.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: robotoRegular.copyWith(fontSize: 14, color: t.text),
                      ),
                    )).toList(),
                    isBorder: true,
                    backgroundColor: t.card,
                    maxHeight: 100,
                    onChanged: (value) {
                      setState(() {
                        _selectedDateRange = value;
                        if (value != 'custom_date_range') {
                          _customDateRange = null;
                        }
                      });
                    },
                    selectedValue: _selectedDateRange,
                  ),

                  // Custom Date Range Picker
                  if (_selectedDateRange == 'custom_date_range') ...[
                    const SizedBox(height: 16),

                    // Label
                    Text('custom_date_range'.tr, style: robotoMedium.copyWith(fontSize: 13, color: t.textMuted)),
                    const SizedBox(height: 8),

                    // Date Range Input: a rounded tile that opens the calendar
                    Material(
                      color: t.card, borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: _selectCustomDateRange,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: t.cardBorder),
                          ),
                          child: Row(children: [
                            Expanded(child: Text(
                              _customDateRange != null ? _formatDateRange(_customDateRange!) : 'select_date_range'.tr,
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: robotoRegular.copyWith(fontSize: 15, color: _customDateRange != null ? t.text : t.textMuted),
                            )),
                            const SizedBox(width: 10),
                            Icon(Icons.calendar_month_rounded, color: t.brandDark, size: 20),
                          ]),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            )),

            // Bottom Buttons: Reset (quiet) and Filter (green)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: t.divider))),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Reset Button
                    Expanded(
                      child: CustomButtonWidget(
                        buttonText: 'reset'.tr,
                        isBorder: true,
                        fontColor: t.text,
                        backgroundColor: t.neutralTileBg,
                        borderColor: t.neutralTileBorder,
                        onPressed: () {
                          setState(() {
                            _selectedDateRange = 'custom_date_range';
                            _customDateRange = null;
                          });
                          widget.onReset?.call();
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Filter Button
                    Expanded(
                      child: CustomButtonWidget(
                        buttonText: 'filter'.tr,
                        onPressed: () {
                          if(_selectedDateRange == 'custom_date_range') {
                            _selectedDateRange = 'custom';
                          }
                          widget.onApply?.call(_selectedDateRange, _customDateRange?.start.toString(), _customDateRange?.end.toString());
                          Get.back(result: {
                            'dateRange': _selectedDateRange,
                            'customRange': _customDateRange,
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
