import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/address/controllers/address_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_design_widgets.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/distance_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/screens/order_details_screen.dart';

/// The card over the map of a new order request: distance to the pick-up, length of the trip, earning, and Ignore / Accept.
class LocationCardWidget extends StatelessWidget {
  final OrderModel orderModel;
  final OrderController orderController;
  final int index;
  final Function onTap;
  const LocationCardWidget({super.key, required this.orderModel, required this.orderController, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {


    bool isRideActive = AppConstants.appMode == AppMode.ride;
    final config = Get.find<SplashController>().configModel;
    bool showEarning = isRideActive ? (config?.showRiderEarning ?? false) : (config?.showDmEarning ?? false);


    bool parcel = orderModel.orderType == 'parcel';
    double restaurantDistance = Get.find<AddressController>().getRestaurantDistance(
      LatLng(double.parse(parcel ? orderModel.deliveryAddress?.latitude ?? '0' : orderModel.storeLat ?? '0'), double.parse(parcel ? orderModel.deliveryAddress?.longitude ?? '0' : orderModel.storeLng ?? '0')),
    );
    double restaurantToCustomerDistance = Get.find<AddressController>().getRestaurantDistance(
      LatLng(double.parse(parcel ? orderModel.deliveryAddress?.latitude ?? '0' : orderModel.storeLat ?? '0'), double.parse(parcel ? orderModel.deliveryAddress?.longitude ?? '0' : orderModel.storeLng ?? '0')),
      customerLatLng: LatLng(double.parse(parcel ? orderModel.receiverDetails?.latitude ?? '0' : orderModel.deliveryAddress?.latitude ?? '0'), double.parse(parcel ? orderModel.receiverDetails?.longitude ?? '0' : orderModel.deliveryAddress?.longitude ?? '0')),
    );
    final bool showEarningNow = showEarning && Get.find<ProfileController>().profileModel!.earnings == 1;

    return OrderMapRequestPanel(
      distanceText: DistanceConverterHelper.getDistanceAprox(restaurantDistance),
      distanceLabel: parcel ? 'your_distance_from_sender'.tr : 'your_distance_from_store'.tr,
      tripText: DistanceConverterHelper.getDistanceAprox(restaurantToCustomerDistance),
      tripLabel: parcel ? 'from_sender_to_receiver_distance'.tr : 'from_customer_to_store_distance'.tr,
      timeText: DateConverterHelper.beforeTimeFormat(orderModel.createdAt!),
      earning: showEarningNow ? PriceConverterHelper.convertPrice(orderModel.originalDeliveryCharge! + orderModel.dmTips!) : null,
      payment: showEarningNow ? '(${orderModel.paymentMethod == 'cash_on_delivery' ? 'cod'.tr : 'digitally_paid'.tr})' : null,
      onIgnore: () => Get.dialog(ConfirmationDialogWidget(
        icon: Images.warning, title: 'are_you_sure_to_ignore'.tr,
        description: parcel ? 'you_want_to_ignore_this_delivery'.tr : 'you_want_to_ignore_this_order'.tr,
        onYesPressed: ()  {
          if(Get.isSnackbarOpen){
            Get.back();
          }
          orderController.ignoreOrder(index);
          Get.back();
          Get.back();
          showCustomSnackBar('order_ignored'.tr, isError: false);
        },
      ), barrierDismissible: false),
      onAccept: () => Get.dialog(ConfirmationDialogWidget(
        icon: Images.warning, title: 'are_you_sure_to_accept'.tr,
        description: parcel ? 'you_want_to_accept_this_delivery'.tr : 'you_want_to_accept_this_order'.tr,
        onYesPressed: () {
          orderController.acceptOrder(orderModel.id, index, orderModel).then((isSuccess) {
            if(isSuccess) {
              onTap();
              orderModel.orderStatus = (orderModel.orderStatus == 'pending' || orderModel.orderStatus == 'confirmed')
                  ? 'accepted' : orderModel.orderStatus;
              Get.toNamed(
                RouteHelper.getOrderDetailsRoute(orderModel.id),
                arguments: OrderDetailsScreen(
                  orderId: orderModel.id, isRunningOrder: true, orderIndex: orderController.currentOrderList!.length-1, fromLocationScreen: true,
                ),
              );
            }else {
              Get.find<OrderController>().getLatestOrders();
            }
          });
        },
      ), barrierDismissible: false),
    );
  }
}
