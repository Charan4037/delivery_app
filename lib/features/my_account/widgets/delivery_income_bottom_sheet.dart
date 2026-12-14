import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/my_account/domain/models/delivery_income_statement_model.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/ride_income_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/images.dart';

/// The income of one delivery: delivery charge, the admin's cut, tips, and the sub total the delivery man keeps.
class DeliveryIncomeBottomSheet extends StatelessWidget {
  final DeliveryIncomeStatement? statement;
  const DeliveryIncomeBottomSheet({super.key, required this.statement});

  @override
  Widget build(BuildContext context) {
    final double subTotal = _calculateDriverIncome(
      statement?.originalDeliveryCharge  ?? 0, statement?.deliveryFeeComission ?? 0 , statement?.dmTips ?? 0
    );

    return WalletDetailSheet(
      header: WalletSheetHeader(
        title: '${'order_id'.tr}# ${statement!.orderId}',
        amount: PriceConverterHelper.convertPrice(subTotal),
        icon: Icons.local_shipping_outlined,
      ),
      rows: [
        PaymentItemInfoWidget(
          icon: Images.farePrice,
          title: 'delivery_charge'.tr,
          amount: statement?.originalDeliveryCharge ?? 0,
        ),

        PaymentItemInfoWidget(
          icon: Images.discountAmount,
          title: 'admin_commission'.tr,
          amount: statement?.deliveryFeeComission ?? 0,
          discount: true,
        ),

        PaymentItemInfoWidget(
          icon: Images.tipsSmallIcon,
          title: 'deliveryman_tips'.tr,
          amount: statement?.dmTips ?? 0,
        ),

        PaymentItemInfoWidget(
          title: 'sub_total'.tr,
          amount: subTotal,
          isSubTotal: true,
        ),
      ],
      footer: WalletNote(text: 'income_hint_note'.tr),
    );
  }

  double _calculateDriverIncome(double originalDeliveryCharge, double deliveryFeeCommission, double dmTips){
    return originalDeliveryCharge + dmTips - deliveryFeeCommission;
  }

}
