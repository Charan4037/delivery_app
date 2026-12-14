import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/order_card_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/screens/order_status.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import '../controllers/order_controller.dart';

/// A status chip of the horizontal status list (All, Pending, On the way ...) with the number of orders in it.
///
///   Chosen:      a pill in the status' own gradient (green for "All"), white text, white count bubble
///   Not chosen:  a light grey pill with a grey count bubble
class SelectedTypeButton extends StatelessWidget {
  final String title;
  final int count;
  final OrderController orderController;
  final bool fromHistory;

  const SelectedTypeButton({
    super.key,
    required this.title,
    required this.count,
    required this.orderController,
    this.fromHistory = false,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isSelected = fromHistory
        ? orderController.selectedHistoryStatus == title
        : orderController.selectedRunningStatus == title;

    /// "All" is plain app green; every other status wears its own colour
    final OrderStatusStyle? status = title == 'all' ? null : OrderStatusStyle.of(title, dark: t.dark);
    final Color textColor = isSelected ? Colors.white : t.textSecondary;
    final Color bubbleColor = isSelected ? Colors.white : t.textMuted.withValues(alpha: 0.16);
    final Color bubbleTextColor = isSelected ? (status?.badgeText ?? t.brandDark) : t.textSecondary;
    final BorderRadius radius = BorderRadius.circular(22);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: Align(
        alignment: Alignment.center,
        child: Semantics(
          button: true, selected: isSelected,
          child: Material(
            color: Colors.transparent, borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: () {
                if (fromHistory) {
                  orderController.setHistoryOrderStatus(title);
                } else {
                  orderController.setRunningOrderStatus(title);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220), curve: Curves.easeOut,
                height: 40,
                padding: const EdgeInsets.only(left: 16, right: 8),
                decoration: BoxDecoration(
                  gradient: isSelected ? (status?.gradient ?? LinearGradient(colors: [t.brand, t.brand])) : null,
                  color: isSelected ? null : (t.dark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFF1F4F2)),
                  borderRadius: radius,
                  border: isSelected ? null : Border.all(color: t.dark ? Colors.white.withValues(alpha: 0.08) : const Color(0xFFE3E9E5)),
                  boxShadow: isSelected && !t.dark ? [BoxShadow(color: (status?.to ?? t.brand).withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 4))] : null,
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: Text(
                      getOrderStatus(title), maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: (isSelected ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: textColor),
                    ),
                  ),
                  const SizedBox(width: 8),

                  /// the number of orders in this status, in a small round bubble (fixed height, so it never turns into a tall oval)
                  Container(
                    height: 24, constraints: const BoxConstraints(minWidth: 24),
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: bubbleColor, borderRadius: BorderRadius.circular(12)),
                    child: Text('$count', style: robotoBold.copyWith(fontSize: 12.5, height: 1.1, color: bubbleTextColor)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
