import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';


class OrderRow {
  final String label;
  final double value;
  const OrderRow({required this.label, required this.value});
}

// ─── Card widget ──────────────────────────────────────────────────────────────

/// One transaction of the earning report: a white card with the order (or ride) number and date on top, a line per amount
/// ("delivery charge ... 40"), and the net income in a tinted band at the bottom.
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.orderId,
    required this.dateTime,
    required this.rows,
    required this.netProfitLabel,
    required this.netProfitValue,
  });

  final String orderId;
  final String dateTime;
  final List<OrderRow> rows;
  final String netProfitLabel;
  final double netProfitValue;



  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      decoration: BoxDecoration(
        color: t.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.cardBorder),
        boxShadow: t.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Header: order number and date ─────────────────────────────
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: RichText(
                    textAlign: TextAlign.start,
                    text: TextSpan(
                      style: robotoBold.copyWith(fontSize: 14, color: t.text),
                      children: [
                        TextSpan(
                          text: (AppConstants.appMode == AppMode.delivery ? 'order' : 'ride').tr,
                          style: robotoRegular.copyWith(color: t.textMuted),
                        ),
                        TextSpan(
                          text: ' #$orderId',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(child: Text(dateTime.tr, textAlign: TextAlign.end, style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted))),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: t.divider),

          // ── One line per amount: the name on the left, the amount on the right ──
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
            child: Column(children: [
              for(final OrderRow row in rows) Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Text(row.label.tr, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.3, color: t.textMuted))),
                  const SizedBox(width: 10),
                  Flexible(child: Text(PriceConverterHelper.convertPrice(row.value), textAlign: TextAlign.end, textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 13.5, height: 1.3, color: t.text))),
                ]),
              ),
            ]),
          ),

          // ── Net income, in a tinted band ──────────────────────────────
          Container(
            padding: const EdgeInsets.all(14),
            color: t.neutralTileBg,
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Flexible(child: Text(netProfitLabel.tr, style: robotoMedium.copyWith(fontSize: 13.5, color: t.textMuted))),
              const SizedBox(width: 6),
              Tooltip(
                message: '${'net_income'.tr} = ${'total_earning'.tr} - ${'total_expense'.tr}',
                triggerMode: TooltipTriggerMode.tap,
                waitDuration: Duration.zero,
                showDuration: const Duration(seconds: 3),
                child: CustomAssetImageWidget(image: Images.noteIcon, color: t.textMuted, height: 14, width: 14),
              ),
              const SizedBox(width: 10),
              Expanded(child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(PriceConverterHelper.convertPrice(netProfitValue), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 16, color: t.brandDark)),
                ),
              )),
            ]),
          ),
        ],
      ),
    );
  }
}
