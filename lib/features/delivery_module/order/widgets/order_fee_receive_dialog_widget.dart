import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/order_sheet_widgets.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "Collect money from the customer": a dialog with a green badge (the money picture), the title, the order amount in a soft
/// green tile and an OK button.
class OrderFeeReceiveDialogWidget extends StatelessWidget {
  final double totalAmount;
  const OrderFeeReceiveDialogWidget({super.key, required this.totalAmount});

  @override
  Widget build(BuildContext context) {
    return AppDialogShell(
      maxWidth: 420,
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          OrderSheetHero(image: Images.money, title: 'collect_money_from_customer'.tr),
          const SizedBox(height: 18),

          OrderAmountTile(label: 'order_amount'.tr, amount: PriceConverterHelper.convertPrice(totalAmount)),
          const SizedBox(height: 22),

          AppDialogButton(label: 'ok'.tr, onTap: () => Get.offAllNamed(RouteHelper.getInitialRoute())),
        ]),
      ),
    );
  }
}
