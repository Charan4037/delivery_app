import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/order_sheet_widgets.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/parcel_cancelation/otp_dialog.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "Collect the return fee from the customer": success badge, the fee in a soft green tile and one OK button.
class CollectMoneyBottomSheet extends StatelessWidget {
  final int orderId;
  const CollectMoneyBottomSheet({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderController>(builder: (orderController) {
      return OrderSheetFrame(
        onClose: () => Get.back(),
        body: Column(mainAxisSize: MainAxisSize.min, children: [
          OrderSheetHero(image: Images.deliveredSuccess, title: 'collect_money_from_customer'.tr),
          const SizedBox(height: 20),

          OrderAmountTile(
            label: 'return_fee'.tr,
            amount: PriceConverterHelper.convertPrice(orderController.orderModel?.parcelCancellation?.returnFee ?? 0),
          ),
        ]),
        footer: CustomButtonWidget(
          buttonText: 'ok'.tr,
          onPressed: () {
            Get.back();
            Get.dialog(OtpDialog(orderId: orderId));
          },
        ),
      );
    });
  }
}
