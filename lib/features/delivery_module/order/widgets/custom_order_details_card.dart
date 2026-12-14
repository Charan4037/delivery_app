import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_design_widgets.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// A white card with a bold title and the customer's text in a soft box under it (the unavailable-item note, the delivery instruction).
class CustomOrderDetailsCard extends StatelessWidget {
  final String title;
  final String metaValue;
  /// The little picture in front of the title.
  final IconData icon;

  const CustomOrderDetailsCard({super.key, required this.title, required this.metaValue, this.icon = Icons.sticky_note_2_outlined});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return OrderSectionCard(
      icon: icon, title: title.trim().endsWith(':') ? title.trim().substring(0, title.trim().length - 1) : title.trim(),
      child: OrderSoftBox(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Text(metaValue, style: robotoRegular.copyWith(fontSize: 14, height: 1.4, color: t.text)),
      ),
    );
  }
}
