import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_design_widgets.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

class OrderEtaHelper {
  const OrderEtaHelper._();

  static EtaModel? resolve(OrderModel? order, EtaModel? detailsEta) {
    if (_hasWindow(detailsEta)) {
      return detailsEta;
    }
    if (_hasWindow(order?.eta)) {
      return order!.eta;
    }
    return null;
  }

  static bool _hasWindow(EtaModel? eta) => eta?.window != null && eta!.window!.trim().isNotEmpty;

  static String? windowText(EtaModel? eta) {
    final String? window = eta?.window?.trim();
    return (window == null || window.isEmpty) ? null : window;
  }

  static String? dateText(EtaModel? eta) {
    if (eta == null) return null;
    final String? from = dayLabel(eta.fromAt);
    final String? to = dayLabel(eta.toAt);
    if (from == null) return to;
    if (to == null || to == from) return from;
    return '$from - $to';
  }

  static String? dayLabel(String? stamp) {
    final DateTime? day = _dateOnly(stamp);
    if (day == null) return null;

    final DateTime now = DateTime.now();
    final int diff = day.difference(DateTime(now.year, now.month, now.day)).inDays;
    if (diff == 0) return _tr('today', 'Today');
    if (diff == 1) return _tr('tomorrow', 'Tomorrow');
    return DateFormat('dd MMM').format(day);
  }

  static String _tr(String key, String fallback) {
    final String value = key.tr;
    return value == key ? fallback : value;
  }

  /// Date portion only - never the clock, never a timezone shift.
  static DateTime? _dateOnly(String? stamp) {
    if (stamp == null || stamp.length < 10) return null;
    try {
      return DateTime.parse(stamp.substring(0, 10));
    } catch (_) {
      return null;
    }
  }
}

/// Arrival window card on the order details screen.
///
/// Renders nothing at all when the server sent no ETA - that `null` means the
/// platform was never configured to make a promise for this order, so the app
/// must not invent one.
class EstimatedDeliveryWidget extends StatelessWidget {
  final OrderModel order;
  final EtaModel? detailsEta;

  const EstimatedDeliveryWidget({super.key, required this.order, this.detailsEta});

  @override
  Widget build(BuildContext context) {
    final EtaModel? eta = OrderEtaHelper.resolve(order, detailsEta);
    final String? window = OrderEtaHelper.windowText(eta);
    if (window == null) {
      return const SizedBox();
    }
    final String? date = OrderEtaHelper.dateText(eta);

    final ProfileTokens t = ProfileTokens.of(context);

    /// a white card: the clock in a soft green tile, the label, the arrival window big, and the day under it
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: t.cardBorder),
        boxShadow: OrderUi.cardShadow(t),
      ),
      child: Row(children: [
        Container(
          height: 44, width: 44, alignment: Alignment.center,
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.tileBorder)),
          child: Icon(Icons.schedule_rounded, size: 24, color: t.brandDark),
        ),
        const SizedBox(width: 14),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('estimated_delivery_time'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(
            fontSize: 12.5, color: t.textMuted,
          )),
          const SizedBox(height: 3),

          Text(
            window, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 18, height: 1.2, color: t.text),
            textDirection: TextDirection.ltr,
          ),

          if(date != null) ...[
            const SizedBox(height: 2),
            Text(date, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(
              fontSize: 13, color: t.brandDark,
            )),
          ],
        ])),
      ]),
    );
  }
}
