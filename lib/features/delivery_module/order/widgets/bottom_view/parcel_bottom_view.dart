import 'package:sixam_mart_delivery/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/order_card_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/slider_button_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/delivery_confirmation_section.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/order_sheet_widgets.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/parcel_cancelation/cancellation_reason_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/parcel_cancelation/collect_money_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/parcel_cancelation/parcel_return_date_time_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/verify_delivery_sheet_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum ParcelState {waitingToAccept, readyToConfirm, readyToPickup, readyToDeliver, readyToReturn, completed}

class ParcelBottomView extends StatelessWidget {
  final OrderController orderController;
  final OrderModel controllerOrderModel;
  final bool fromLocationScreen;
  final bool showDeliveryConfirmImage;
  final int orderId;
  final double? total;
  const ParcelBottomView({super.key, required this.orderController, required this.controllerOrderModel, required this.fromLocationScreen, required this.showDeliveryConfirmImage, required this.orderId, this.total});

  @override
  Widget build(BuildContext context) {

    final bool isShowableStatus = ['accepted', 'confirmed', 'handover'].contains(controllerOrderModel.orderStatus);
    final bool hasValidPayer = controllerOrderModel.chargePayer == 'sender' || controllerOrderModel.chargePayer == 'receiver';

    final bool showPaymentInfo = isShowableStatus && hasValidPayer;

    final parcelState = _getParcelState(controllerOrderModel);

    switch (parcelState) {
      case ParcelState.waitingToAccept:
        return const _ParcelWaitingStatus();

      case ParcelState.readyToConfirm:
        return _ParcelConfirmationActions(orderController: orderController, order: controllerOrderModel, showPaymentInfo: showPaymentInfo, total: total);

      case ParcelState.readyToPickup:
        return _ParcelPickupSlider(orderController: orderController, order: controllerOrderModel, showPaymentInfo: showPaymentInfo, total: total);

      case ParcelState.readyToDeliver:
        return _ParcelDeliverySlider(orderController: orderController, order: controllerOrderModel, showDeliveryConfirmImage: showDeliveryConfirmImage, fromLocationScreen: fromLocationScreen);

      case ParcelState.readyToReturn:
      return _ParcelReturnOption(order: controllerOrderModel, orderController: orderController, orderId: orderId);

      default:
        return const SizedBox();
    }
  }

  ParcelState _getParcelState(OrderModel order) {
    final status = order.orderStatus;

    switch (status) {
      case AppConstants.accepted || AppConstants.confirmed:
        return ParcelState.readyToConfirm;
      case AppConstants.handover:
        return ParcelState.readyToPickup;
      case AppConstants.pickedUp:
        return ParcelState.readyToDeliver;
      case AppConstants.canceled:
        return ParcelState.readyToReturn;
      default:
        return ParcelState.completed;
    }
  }
}

// Parcel waiting status: a soft grey note on the action panel
class _ParcelWaitingStatus extends StatelessWidget {
  const _ParcelWaitingStatus();

  @override
  Widget build(BuildContext context) {
    return OrderActionPanel(child: OrderPanelNote(text: 'order_waiting_for_process'.tr));
  }
}

/// "Amount to collect from the customer" line on top of the parcel panel.
class _ParcelCollectInfo extends StatelessWidget {
  final OrderModel order;
  final double? total;
  const _ParcelCollectInfo({required this.order, required this.total});

  @override
  Widget build(BuildContext context) {
    final bool paidOnline = (order.paymentMethod != 'cash_on_delivery' && order.paymentMethod != 'offline_payment') && order.paymentStatus == 'paid';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: OrderCollectTile(
        image: Images.coinIcon, label: 'amount_collect_from_customer'.tr,
        subLabel: paidOnline ? 'already_paid_digitally'.tr : null,
        amount: paidOnline ? '0.0' : PriceConverterHelper.convertPrice(total),
      ),
    );
  }
}

// Parcel confirmation actions (Cancel/Confirm buttons)
class _ParcelConfirmationActions extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final bool showPaymentInfo;
  final double? total;
  const _ParcelConfirmationActions({required this.orderController, required this.order, required this.showPaymentInfo, required this.total});

  @override
  Widget build(BuildContext context) {
    final cancelPermission = Get.find<SplashController>().configModel!.canceledByDeliveryman ?? false;
    final bool showCancel = cancelPermission && ((order.isGuest! && order.orderStatus == 'pending') || (!order.isGuest!));

    return OrderActionPanel(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if(showPaymentInfo) _ParcelCollectInfo(order: order, total: total),

        /// Cancel (pale red) on the left, Confirm (green) on the right and a little wider
        Row(children: [
          if(showCancel) Expanded(flex: 10, child: _ParcelCancelButton(order: order)),
          if(showCancel) const SizedBox(width: 10),

          Expanded(
            flex: 17,
            child: _ParcelConfirmButton(orderController: orderController, order: order),
          ),
        ]),
      ]),
    );
  }
}

class _ParcelCancelButton extends StatelessWidget {
  final OrderModel order;
  const _ParcelCancelButton({required this.order});

  @override
  Widget build(BuildContext context) {
    return OrderSoftButton(
      label: 'cancel'.tr,
      onTap: () {
        showCustomBottomSheet(
          child: CancellationReasonBottomSheet(
            isBeforePickup: _isBeforePickup(order),
            orderId: order.id!,
          ),
        );
      },
    );
  }
}

class _ParcelConfirmButton extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  const _ParcelConfirmButton({required this.orderController, required this.order});

  @override
  Widget build(BuildContext context) {
    return CustomButtonWidget(
      buttonText: 'confirm'.tr,
      onPressed: _handleParcelConfirmation,
    );
  }

  void _handleParcelConfirmation() {
    Get.dialog(
      ConfirmationDialogWidget(
        icon: Images.warning,
        title: 'are_you_sure_to_confirm'.tr,
        description: 'you_want_to_confirm_this_delivery'.tr,
        onYesPressed: () => orderController.updateOrderStatus(order, AppConstants.handover),
      ),
      barrierDismissible: false,
    );
  }
}

// Parcel pickup slider
class _ParcelPickupSlider extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final bool showPaymentInfo;
  final double? total;
  const _ParcelPickupSlider({required this.orderController, required this.order, required this.showPaymentInfo, required this.total});

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    return OrderActionPanel(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if(showPaymentInfo) _ParcelCollectInfo(order: order, total: total),

        SliderButton(
          action: _handleParcelPickup,
          label: 'swipe_to_pick_up_parcel'.tr,
          style: OrderStatusStyle.of(AppConstants.handover, dark: dark),
        ),

        (order.isGuest! && order.orderStatus == 'pending') || (!order.isGuest!) ? _ParcelCancelOption(order: order) : const SizedBox(height: 4),
      ]),
    );
  }

  void _handleParcelPickup() {
    final cod = order.paymentMethod == 'cash_on_delivery';

    if (order.chargePayer == 'sender' && cod) {
      Get.bottomSheet(
        VerifyDeliverySheetWidget(
          currentOrderModel: order,
          verify: false,
          isSetOtp: false,
          orderAmount: order.orderAmount,
          cod: cod,
          isSenderPay: true,
          isParcel: true,
        ),
        isScrollControlled: true,
      );
    } else {
      if (Get.find<ProfileController>().profileModel!.active == 1) {
        orderController.updateOrderStatus(order, AppConstants.pickedUp);
      } else {
        showCustomSnackBar('make_yourself_online_first'.tr);
      }
    }
  }
}

// Parcel delivery slider
class _ParcelDeliverySlider extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final bool showDeliveryConfirmImage;
  final bool fromLocationScreen;
  const _ParcelDeliverySlider({required this.orderController, required this.order, required this.showDeliveryConfirmImage, required this.fromLocationScreen});

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    return OrderActionPanel(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (showDeliveryConfirmImage) ...[
          const DeliveryConfirmationSection(),
          const SizedBox(height: 12),
        ],

        SliderButton(
          action: _handleParcelDelivery,
          label: 'swipe_to_deliver_parcel'.tr,
          style: OrderStatusStyle.of(AppConstants.delivered, dark: dark),
        ),

        (order.isGuest! && order.orderStatus == 'pending') || (!order.isGuest!) ? _ParcelCancelOption(order: order) : const SizedBox(height: 4),
      ]),
    );
  }

  void _handleParcelDelivery() {
    final orderVerificationActive = Get.find<SplashController>().configModel?.orderDeliveryVerification ?? false;
    final cod = order.paymentMethod == 'cash_on_delivery';

    if (orderVerificationActive && order.chargePayer != 'sender' && cod) {
      _showParcelVerifyDeliverySheet(order, orderVerificationActive, cod, false);
    } else if (orderVerificationActive && order.chargePayer == 'sender' && cod) {
      _showParcelVerifyDeliverySheet(order, orderVerificationActive, cod, true);
    } else if (orderVerificationActive) {
      _showParcelVerifyDeliverySheet(order, orderVerificationActive, cod, null);
    } else if(order.chargePayer != 'sender') {
      _showParcelVerifyDeliverySheet(order, orderVerificationActive, cod, false);
    } else {
      orderController.updateOrderStatus(
        order,
        AppConstants.delivered,
        back: fromLocationScreen ? false : true,
        gotoDashboard: fromLocationScreen ? true : false,
      );
    }
  }

  void _showParcelVerifyDeliverySheet(OrderModel order, bool verify, bool cod, bool? isSenderPay) {
    Get.bottomSheet(
      VerifyDeliverySheetWidget(
        currentOrderModel: order,
        verify: verify,
        orderAmount: order.orderAmount,
        cod: cod,
        isSenderPay: isSenderPay ?? false,
        isParcel: true,
      ),
      isScrollControlled: true,
    ).then((value) {
      if (value == 'show_price_view') {
        Get.bottomSheet(
          VerifyDeliverySheetWidget(
            currentOrderModel: order,
            verify: false,
            isSetOtp: false,
            orderAmount: order.orderAmount,
            cod: cod,
            isSenderPay: isSenderPay ?? false,
            isParcel: true,
          ),
          isScrollControlled: true,
        );
      }
    });
  }
}

/// "Cancel delivery": a quiet red text button under the swipe button.
class _ParcelCancelOption extends StatelessWidget {
  final OrderModel order;
  const _ParcelCancelOption({required this.order});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: OrderTextLink(
        label: 'cancel_delivery'.tr, danger: true,
        onTap: () {
          showCustomBottomSheet(
            child: CancellationReasonBottomSheet(
              isBeforePickup: _isBeforePickup(order),
              orderId: order.id!,
            ),
          );
        },
      ),
    );
  }
}

// Parcel return action
class _ParcelReturnOption extends StatelessWidget {
  final OrderModel order;
  final OrderController orderController;
  final int orderId;
  const _ParcelReturnOption({required this.order, required this.orderController, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    return !(order.parcelCancellation?.beforePickup == 1) ? OrderActionPanel(
      child: order.parcelCancellation?.setReturnDate == 0 ? CustomButtonWidget(
        buttonText: 'set_return_date_and_time'.tr,
        onPressed: () {
          showCustomBottomSheet(
            child: ParcelReturnDateTimeBottomSheet(orderId: orderId, canceledDateTime: orderController.orderModel!.canceled!),
          );
        },
      ) : SliderButton(
        label: 'parcel_returned'.tr,
        style: OrderStatusStyle.of(AppConstants.delivered, dark: dark),
        action: () {
          showCustomBottomSheet(
            child: CollectMoneyBottomSheet(orderId: orderId),
          );
        },
      ),
    ) : const SizedBox();
  }
}

bool _isBeforePickup(OrderModel order) {
  final status = order.orderStatus;
  return status == AppConstants.processing || status == AppConstants.accepted || status == AppConstants.confirmed || status == AppConstants.handover;
}
