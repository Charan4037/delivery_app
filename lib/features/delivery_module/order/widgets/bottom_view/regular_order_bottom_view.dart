import 'dart:async';
import 'package:sixam_mart_delivery/common/widgets/slider_button_widget.dart';
import 'package:sixam_mart_delivery/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/delivery_confirmation_section.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/order_sheet_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/order_card_tokens.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/cancellation_dialogue_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/collect_money_delivery_sheet_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/verify_delivery_sheet_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum RegularOrderState {waitingToProcess, readyToConfirm, readyToPickup, readyToDeliver, completeDelivery, completed}

class RegularOrderBottomView extends StatelessWidget {
  final OrderController orderController;
  final double total;
  final OrderModel controllerOrderModel;
  final bool fromLocationScreen;
  final int orderId;
  final bool showDeliveryConfirmImage;
  const RegularOrderBottomView({super.key, required this.orderController, required this.controllerOrderModel, required this.fromLocationScreen, required this.orderId, required this.showDeliveryConfirmImage, required this.total});

  @override
  Widget build(BuildContext context) {
    final orderState = _getRegularOrderState(controllerOrderModel);

    switch (orderState) {
      case RegularOrderState.waitingToProcess:
        return const _OrderWaitingStatus();

      case RegularOrderState.readyToConfirm:
        return _OrderConfirmationActions(orderController: orderController, order: controllerOrderModel, orderId: orderId, fromLocationScreen: fromLocationScreen);

      case RegularOrderState.readyToPickup:
        return _OrderPickupSlider(orderController: orderController, order: controllerOrderModel, total: total, fromLocationScreen: fromLocationScreen);

      case RegularOrderState.readyToDeliver:
        return _OrderDeliverySlider(orderController: orderController, order: controllerOrderModel, fromLocationScreen: fromLocationScreen);

      case RegularOrderState.completeDelivery:
        return _CompleteDeliveryButton(orderController: orderController, order: controllerOrderModel, showDeliveryConfirmImage: showDeliveryConfirmImage, fromLocationScreen: fromLocationScreen);

      default:
        return const SizedBox();
    }
  }

  RegularOrderState _getRegularOrderState(OrderModel order) {
    final status = order.orderStatus;
    final cod = order.paymentMethod == 'cash_on_delivery';
    final restConfModel = Get.find<SplashController>().configModel!.orderConfirmationModel != 'deliveryman';
    final selfDelivery = Get.find<ProfileController>().profileModel!.type != 'zone_wise';

    switch (status) {
      case AppConstants.processing:
      case AppConstants.confirmed:
        return RegularOrderState.waitingToProcess;

      case AppConstants.accepted:
        if (!cod || restConfModel || selfDelivery) {
          return RegularOrderState.waitingToProcess;
        }
        return RegularOrderState.readyToConfirm;

      case AppConstants.handover:
        return RegularOrderState.readyToPickup;

      case AppConstants.pickedUp:
        if (showDeliveryConfirmImage) {
          return RegularOrderState.completeDelivery;
        }
        return RegularOrderState.readyToDeliver;

      default:
        return RegularOrderState.completed;
    }
  }
}

// Regular order waiting status: a soft grey note on the action panel
class _OrderWaitingStatus extends StatelessWidget {
  const _OrderWaitingStatus();

  @override
  Widget build(BuildContext context) {
    return OrderActionPanel(child: OrderPanelNote(text: 'order_waiting_for_process'.tr));
  }
}

// Regular order confirmation actions
class _OrderConfirmationActions extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final int orderId;
  final bool fromLocationScreen;
  const _OrderConfirmationActions({required this.orderController, required this.order, required this.orderId, required this.fromLocationScreen});

  @override
  Widget build(BuildContext context) {
    final deliverymanConfModel = Get.find<SplashController>().configModel!.orderConfirmationModel == 'deliveryman';
    final cancelPermission = Get.find<SplashController>().configModel!.canceledByDeliveryman ?? false;

    if(!cancelPermission && !deliverymanConfModel) {
      return const SizedBox();
    }

    /// Cancel (pale red) on the left, Confirm (green) on the right and a little wider
    return OrderActionPanel(
      child: Row(children: [
        if(cancelPermission) Expanded(
          flex: 10,
          child: _OrderCancelButton(orderController: orderController, orderId: orderId),
        ),
        if(cancelPermission && deliverymanConfModel) const SizedBox(width: 10),

        if(deliverymanConfModel) Expanded(
          flex: 17,
          child: _OrderConfirmButton(orderController: orderController, order: order, fromLocationScreen: fromLocationScreen),
        ),
      ]),
    );
  }
}

class _OrderCancelButton extends StatelessWidget {
  final OrderController orderController;
  final int orderId;
  const _OrderCancelButton({required this.orderController, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return OrderSoftButton(
      label: 'cancel'.tr,
      onTap: () {
        orderController.setOrderCancelReason('');
        Get.dialog(CancellationDialogueWidget(orderId: orderId));
      },
    );
  }
}

class _OrderConfirmButton extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final bool fromLocationScreen;
  const _OrderConfirmButton({required this.orderController, required this.order, required this.fromLocationScreen});

  @override
  Widget build(BuildContext context) {
    return CustomButtonWidget(
      buttonText: 'confirm'.tr,
      onPressed: _handleOrderConfirmation,
    );
  }

  void _handleOrderConfirmation() {
    Get.dialog(
      ConfirmationDialogWidget(
        icon: Images.warning,
        title: 'are_you_sure_to_confirm'.tr,
        description: 'you_want_to_confirm_this_order'.tr,
        onYesPressed: _processOrderConfirmation,
      ),
      barrierDismissible: false,
    );
  }

  void _processOrderConfirmation() {
    final orderVerificationActive = Get.find<SplashController>().configModel?.orderDeliveryVerification ?? false;
    final cod = order.paymentMethod == 'cash_on_delivery';

    if (orderVerificationActive || cod) {
      orderController.updateOrderStatus(
        order,
        AppConstants.confirmed,
        back: fromLocationScreen ? false : true,
        gotoDashboard: fromLocationScreen ? true : false,
      );
    }
  }
}

// Regular order pickup slider
class _OrderPickupSlider extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final double total;
  final bool fromLocationScreen;
  const _OrderPickupSlider({required this.orderController, required this.order, required this.total, required this.fromLocationScreen});

  @override
  Widget build(BuildContext context) {
    bool partialPay = order.paymentMethod == 'partial_payment' && (order.payments?.isNotEmpty ?? false) && order.payments![1].paymentMethod == 'cash_on_delivery';
    double partialAmount = partialPay ? (order.payments?[1].amount ?? 0) : 0;
    bool showCollectCashAmount = order.paymentMethod == "cash_on_delivery" || partialPay ;

    final bool dark = Theme.of(context).brightness == Brightness.dark;

    return OrderActionPanel(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        /// how much cash to take from the customer, when the order is paid on delivery
        if(showCollectCashAmount) ...[
          OrderCollectTile(
            image: Images.referCoin, label: 'amount_collect_from_customer'.tr,
            amount: PriceConverterHelper.convertPrice(partialPay ? partialAmount : total),
          ),
          const SizedBox(height: 12),
        ],

        SliderButton(
          action: _handleOrderPickup,
          label: 'swipe_to_pick_up_order'.tr,
          style: OrderStatusStyle.of(AppConstants.handover, dark: dark),
        ),
      ]),
    );
  }

  void _handleOrderPickup() {
    if (Get.find<ProfileController>().profileModel!.active == 1) {
      orderController.updateOrderStatus(
        order,
        AppConstants.pickedUp,
        back: fromLocationScreen ? false : true,
        gotoDashboard: fromLocationScreen ? true : false,
      );
    } else {
      showCustomSnackBar('make_yourself_online_first'.tr);
    }
  }
}

// Regular order delivery slider
class _OrderDeliverySlider extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final bool fromLocationScreen;
  const _OrderDeliverySlider({required this.orderController, required this.order, required this.fromLocationScreen});

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    return OrderActionPanel(
      child: SliderButton(
        action: _handleOrderDelivery,
        label: 'swipe_to_deliver_order'.tr,
        style: OrderStatusStyle.of(AppConstants.delivered, dark: dark),
      ),
    );
  }

  void _handleOrderDelivery() {
    final orderVerificationActive = Get.find<SplashController>().configModel?.orderDeliveryVerification ?? false;
    final cod = order.paymentMethod == 'cash_on_delivery';

    if (orderVerificationActive || cod) {
      Get.bottomSheet(
        VerifyDeliverySheetWidget(
          currentOrderModel: order,
          verify: orderVerificationActive,
          orderAmount: order.orderAmount,
          cod: cod,
        ),
        isScrollControlled: true,
      );
    } else {
      orderController.updateOrderStatus(
        order,
        AppConstants.delivered,
        back: fromLocationScreen ? false : true,
        gotoDashboard: fromLocationScreen ? true : false,
      );
    }
  }
}

// Complete delivery button (when image confirmation is required)
class _CompleteDeliveryButton extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final bool showDeliveryConfirmImage;
  final bool fromLocationScreen;
  const _CompleteDeliveryButton({required this.orderController, required this.order, required this.showDeliveryConfirmImage, required this.fromLocationScreen});

  @override
  Widget build(BuildContext context) {
    return OrderActionPanel(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (showDeliveryConfirmImage) ...[
          const DeliveryConfirmationSection(),
          const SizedBox(height: 12),
        ],

        CustomButtonWidget(
          buttonText: 'complete_delivery'.tr,
          onPressed: _handleCompleteDelivery,
        ),
      ]),
    );
  }

  void _handleCompleteDelivery() {
    final orderVerificationActive = Get.find<SplashController>().configModel?.orderDeliveryVerification ?? false;
    final cod = order.paymentMethod == 'cash_on_delivery';
    final partialPay = order.paymentMethod == 'partial_payment';

    if (orderVerificationActive) {
      Get.find<NotificationController>().sendDeliveredNotification(order.id);

      Get.bottomSheet(
        VerifyDeliverySheetWidget(
          currentOrderModel: order,
          verify: orderVerificationActive,
          orderAmount: partialPay ? order.payments![1].amount!.toDouble() : order.orderAmount,
          cod: cod || (partialPay && order.payments![1].paymentMethod == 'cash_on_delivery'),
        ),
        isScrollControlled: true,
      ).then((isSuccess) {
        if (isSuccess == true && (cod || (partialPay && order.payments![1].paymentMethod == 'cash_on_delivery'))) {
          Future.delayed(const Duration(milliseconds: 500), () {
            Get.bottomSheet(
              CollectMoneyDeliverySheetWidget(
                currentOrderModel: order,
                verify: orderVerificationActive,
                orderAmount: partialPay ? order.payments![1].amount!.toDouble() : order.orderAmount,
                cod: cod || (partialPay && order.payments![1].paymentMethod == 'cash_on_delivery'),
              ),
              isScrollControlled: true,
              isDismissible: false,
            );
          });
        }
      });
    } else {
      Get.bottomSheet(
        CollectMoneyDeliverySheetWidget(
          currentOrderModel: order,
          verify: orderVerificationActive,
          orderAmount: partialPay ? order.payments![1].amount!.toDouble() : order.orderAmount,
          cod: cod || (partialPay && order.payments![1].paymentMethod == 'cash_on_delivery'),
        ),
        isScrollControlled: true,
      );
    }
  }
}
