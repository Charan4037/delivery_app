import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/controllers/refer_and_earn_controller.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:intl/intl.dart';

/// "Filter by": the transaction type (optional) and the date range as soft choice chips, a date box for a custom range, and
/// Reset / Filter buttons at the bottom. Used by the point history and by the earning report.
class PointFilterBottomSheetWidget extends StatefulWidget {
  final Function(String? dateRange, String? startDate, String? endDate)? onApply;
  final VoidCallback? onReset;
  final String? startDate;
  final String? endDate;
  final String? type;
  final bool showTransactionType;

  const PointFilterBottomSheetWidget({
    super.key,
    this.onApply,
    this.onReset, this.startDate, this.endDate, this.type, this.showTransactionType = true,
  });

  @override
  State<PointFilterBottomSheetWidget> createState() => _PointFilterBottomSheetWidgetState();
}

class _PointFilterBottomSheetWidgetState extends State<PointFilterBottomSheetWidget> {
  String? _selectedDateRange;
  DateTimeRange? _customDateRange;

  final List<String> _dateRangeOptions = [
    'custom_date_range', 'this_week', 'this_month', 'this_year',
  ];

  final List<String> _transactionTypeOptions = [
    'both', 'debit', 'credit',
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
    final ProfileTokens t = ProfileTokens.of(context);
    final DateTimeRange? result = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      currentDate: DateTime.now(),
      saveText: 'done'.tr,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: t.dark ? ColorScheme.dark(
              primary: Theme.of(context).primaryColor,
              onPrimary: Colors.white,
              surface: t.card,
              onSurface: Colors.white,
            ) : ColorScheme.light(
              primary: Theme.of(context).primaryColor,
              onPrimary: Colors.white,
              onSurface: Theme.of(context).textTheme.bodyLarge!.color!,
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

    return GetBuilder<MyAccountController>(builder: (myAccountController) {
      return FlowSheet(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          /// title and close button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 16, 0),
            child: Row(children: [
              Expanded(child: Text('filter_by'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 19, color: t.text))),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => Get.back(),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 34, width: 34,
                  decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.neutralTileBorder)),
                  child: Icon(Icons.close_rounded, size: 19, color: t.textMuted),
                ),
              ),
            ]),
          ),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                if(widget.showTransactionType) ...[
                  Text('transaction_type'.tr, style: robotoBold.copyWith(fontSize: 14, color: t.textSecondary)),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for(final String type in _transactionTypeOptions) WalletChoiceChip(
                      label: type.tr,
                      selected: (myAccountController.selectedTransactionType ?? 'both') == type,
                      onTap: () => myAccountController.setSelectedTransactionType(type),
                    ),
                  ]),
                  const SizedBox(height: 20),
                ],

                Text('select_date_range'.tr, style: robotoBold.copyWith(fontSize: 14, color: t.textSecondary)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for(final String range in _dateRangeOptions) WalletChoiceChip(
                    label: range.tr,
                    selected: _selectedDateRange == range,
                    onTap: () {
                      setState(() {
                        _selectedDateRange = range;
                        if (range != 'custom_date_range') {
                          _customDateRange = null;
                        }
                      });
                    },
                  ),
                ]),

                /// the date box of a custom range
                if (_selectedDateRange == 'custom_date_range') ...[
                  const SizedBox(height: 16),

                  Material(
                    color: t.neutralTileBg, borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: _selectCustomDateRange,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: t.neutralTileBorder)),
                        child: Row(children: [
                          Icon(Icons.calendar_month_rounded, color: t.brandDark, size: 20),
                          const SizedBox(width: 10),
                          Expanded(child: Text(
                            _customDateRange != null ? _formatDateRange(_customDateRange!) : 'select_date_range'.tr,
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: robotoMedium.copyWith(fontSize: 14.5, color: _customDateRange != null ? t.text : t.textMuted),
                          )),
                        ]),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 12),
              ]),
            ),
          ),

          /// Reset and Filter buttons
          FlowActionBar(child: Row(children: [
            Expanded(
              child: CustomButtonWidget(
                buttonText: 'reset'.tr,
                transparent: true,
                isBorder: true,
                borderColor: t.neutralTileBorder,
                fontColor: t.text,
                backgroundColor: Colors.transparent,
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
          ])),

        ]),
      );
    });
  }
}
