import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/order_sheet_widgets.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "Collect money from the customer" (cash on delivery) or "Do you want to complete the order?": success badge, the order amount
/// in a soft green tile and one OK button (a spinner while it is saving).
class CollectMoneyDeliverySheetWidget extends StatelessWidget {
  final OrderModel currentOrderModel;
  final bool? verify;
  final bool? cod;
  final double? orderAmount;
  final bool isSenderPay;
  final bool? isParcel;
  const CollectMoneyDeliverySheetWidget({super.key, required this.currentOrderModel, required this.verify, required this.orderAmount,
    required this.cod, this.isSenderPay = false, this.isParcel = false});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderController>(builder: (orderController) {
      return OrderSheetFrame(
        body: Column(mainAxisSize: MainAxisSize.min, children: [

          cod! ? OrderSheetHero(image: Images.deliveredSuccess, title: 'collect_money_from_customer'.tr) : OrderSheetHero(
            image: Images.deliveredSuccess, title: 'want_to_complete_the_order'.tr,
          ),

          if(cod!) ...[
            const SizedBox(height: 20),
            OrderAmountTile(label: 'order_amount'.tr, amount: PriceConverterHelper.convertPrice(orderAmount)),
          ],
        ]),
        footer: !orderController.isLoading ? CustomButtonWidget(
          buttonText: 'ok'.tr,
          onPressed: () {

            if(verify!){
              Get.offAllNamed(RouteHelper.getInitialRoute());
            } else{
              Get.find<OrderController>().updateOrderStatus(currentOrderModel, isSenderPay ? 'picked_up' : 'delivered', parcel: isParcel).then((success) {
                if(success) {
                  Get.find<ProfileController>().getProfile();
                  Get.find<OrderController>().getRunningOrders(orderController.offset);
                  if(!isSenderPay) {
                    Get.offAllNamed(RouteHelper.getInitialRoute());
                  }
                }
              });
            }
          },
        ) : const AppDialogBusy(),
      );
    });
  }
}
