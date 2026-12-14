import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/my_account/domain/models/earning_report_model.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';

/// The details of one order earning: the total on top, then delivery fee, tips and total in a soft panel.
class EarningHistoryBottomSheet extends StatelessWidget {
  final Data? data;
  const EarningHistoryBottomSheet({super.key, this.data});

  @override
  Widget build(BuildContext context) {

    final orderWiseTotalEarning = (data?.dmTips ?? 0) + (data?.originalDeliveryCharge ?? 0);
    final deliveryFee = data?.originalDeliveryCharge ?? 0;
    final deliveryTip = data?.dmTips ?? 0;

    return WalletDetailSheet(
      header: WalletSheetHeader(
        title: 'earning_details'.tr,
        amount: PriceConverterHelper.convertPrice(orderWiseTotalEarning),
        icon: Icons.local_shipping_outlined,
        lines: [
          '${'order_id'.tr}: ${data?.order?.id}',
          DateConverterHelper.utcToDateTime(data!.createAt!),
          '${'pay_by'.tr}: ${data?.order?.paymentMethod?.tr}'.replaceAll('_', ' '),
        ],
      ),
      rows: [
        WalletDetailRow(label: 'delivery_fee'.tr, value: PriceConverterHelper.convertPrice(deliveryFee)),
        WalletDetailRow(label: 'delivery_tips'.tr, value: PriceConverterHelper.convertPrice(deliveryTip)),
        WalletDetailRow(label: 'total'.tr, value: PriceConverterHelper.convertPrice(orderWiseTotalEarning), bold: true),
      ],
    );
  }
}
