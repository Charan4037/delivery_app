import 'dart:async';
import 'package:sixam_mart_delivery/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/order_sheet_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VerifyDeliverySheetWidget extends StatefulWidget {
  final OrderModel currentOrderModel;
  final bool? verify;
  final bool? cod;
  final double? orderAmount;
  final bool isSenderPay;
  final bool? isParcel;
  final bool? isSetOtp;
  const VerifyDeliverySheetWidget({super.key, required this.currentOrderModel, required this.verify, required this.orderAmount,
    required this.cod, this.isSenderPay = false, this.isParcel = false, this.isSetOtp = true});

  @override
  State<VerifyDeliverySheetWidget> createState() => _VerifyDeliverySheetWidgetState();
}

class _VerifyDeliverySheetWidgetState extends State<VerifyDeliverySheetWidget> {

  Timer? _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    if(widget.isSetOtp!) {
      Get.find<OrderController>().setOtp('');
    }
  }

  @override
  void dispose() {
    super.dispose();

    _timer?.cancel();
  }

  void _startTimer() {
    _seconds = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds = _seconds - 1;
      if(_seconds == 0) {
        timer.cancel();
        _timer?.cancel();
      }
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<OrderController>(builder: (orderController) {
      return OrderSheetFrame(
        /// the OTP step (four boxes) or the "complete the order" step (the amount)
        body: widget.verify! ? Column(mainAxisSize: MainAxisSize.min, children: [
          OrderSheetHero(
            icon: Icons.lock_outline_rounded, title: 'otp_verification'.tr, description: 'enter_otp_number'.tr,
          ),
          const SizedBox(height: 22),

          OrderOtpField(onChanged: (String text) => orderController.setOtp(text)),
          const SizedBox(height: 14),

          Text(
            'collect_otp_from_customer'.tr, textAlign: TextAlign.center,
            style: robotoMedium.copyWith(fontSize: 13.5, height: 1.4, color: t.textSecondary),
          ),
        ]) : Column(mainAxisSize: MainAxisSize.min, children: [
          OrderSheetHero(
            image: Images.deliveredSuccess,
            title: widget.isSenderPay ? 'want_to_collect_order_amount'.tr : 'want_to_complete_the_order'.tr,
          ),
          const SizedBox(height: 20),

          OrderAmountTile(label: 'order_amount'.tr, amount: PriceConverterHelper.convertPrice(widget.orderAmount)),
        ]),

        /// the main button (a spinner while it works) and, for the OTP step, the "resend" line under it
        footer: Column(mainAxisSize: MainAxisSize.min, children: [

          !orderController.isLoading ? CustomButtonWidget(
            buttonText: widget.verify! ? 'submit'.tr : 'ok'.tr,
            onPressed: (widget.verify! && orderController.otp.length != 4) ? null : () {

              if(widget.cod!){
                if(widget.verify! && widget.isParcel!) {
                  Get.back(result: 'show_price_view');
                } else {
                  Get.find<OrderController>().updateOrderStatus(widget.currentOrderModel, widget.currentOrderModel.orderStatus == 'handover' ? 'picked_up' : 'delivered', parcel: widget.isParcel, stopOtherDataCall: true);
                }
              } else{
                Get.find<OrderController>().updateOrderStatus(widget.currentOrderModel, widget.currentOrderModel.orderStatus == 'handover' ? 'picked_up' : 'delivered', parcel: widget.isParcel).then((success) {
                  if(success) {
                    Get.find<ProfileController>().getProfile();
                    Get.find<OrderController>().getRunningOrders(orderController.offset);
                    if(!widget.isSenderPay) {
                      Get.offAllNamed(RouteHelper.getInitialRoute());
                    }
                  }
                });
              }

            },
          ) : const AppDialogBusy(),

          if(widget.verify!) Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(children: [
              Expanded(flex: 5, child: Text(
                'did_not_receive_user_notification'.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: robotoRegular.copyWith(color: t.textMuted, fontSize: 12.5, height: 1.3),
              )),

              if(!Get.find<NotificationController>().hideNotificationButton) ...[
                const SizedBox(width: 8),
                Flexible(flex: 3, child: InkWell(
                  onTap: _seconds < 1 ? () {
                    Get.find<NotificationController>().sendDeliveredNotification(widget.currentOrderModel.id);
                    _startTimer();
                  } : null,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40), alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${'resend_it'.tr}${_seconds > 0 ? ' (${_seconds}s)' : ''}', maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: robotoBold.copyWith(fontSize: 13.5, color: _seconds < 1 ? t.brandDark : t.textMuted),
                    ),
                  ),
                )),
              ],
            ]),
          ),
        ]),
      );
    });
  }
}
