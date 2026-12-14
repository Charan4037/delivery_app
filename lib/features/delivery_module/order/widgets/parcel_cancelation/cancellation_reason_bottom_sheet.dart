import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/order_sheet_widgets.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/parcel_cancelation/custom_check_box_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/parcel_cancelation/parcel_return_date_time_bottom_sheet.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

class CancellationReasonBottomSheet extends StatefulWidget {
  final bool isBeforePickup;
  final int orderId;
  const CancellationReasonBottomSheet({super.key, required this.isBeforePickup, required this.orderId});

  @override
  State<CancellationReasonBottomSheet> createState() => _CancellationReasonBottomSheetState();
}

class _CancellationReasonBottomSheetState extends State<CancellationReasonBottomSheet> {

  TextEditingController commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Get.find<OrderController>().clearSelectedParcelCancelReason();
    Get.find<OrderController>().getParcelCancellationReasons(isBeforePickup: widget.isBeforePickup);
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<OrderController>(builder: (orderController) {
      final bool hasReasons = orderController.parcelCancellationReasons != null && orderController.parcelCancellationReasons!.isNotEmpty;

      return OrderSheetFrame(
        title: hasReasons ? 'please_select_cancellation_reason'.tr : 'cancel_delivery'.tr,
        onClose: () => Get.back(),

        /// the reasons (tick boxes) and the comment
        body: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

          orderController.parcelCancellationReasons != null ? hasReasons ? Column(children: [
            for(int index = 0; index < orderController.parcelCancellationReasons!.length; index++) ...[
              if(index > 0) const SizedBox(height: 10),
              CustomCheckBoxWidget(
                title: orderController.parcelCancellationReasons![index].reason ?? '',
                value: orderController.isReasonSelected(orderController.parcelCancellationReasons![index].reason ?? ''),
                onClick: (bool? selected) {
                  orderController.toggleParcelCancelReason(orderController.parcelCancellationReasons![index].reason!, selected ?? false);
                },
              ),
            ],
          ]) : const SizedBox() : const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Center(child: AppDialogBusy())),
          const SizedBox(height: 20),

          Text('comments'.tr, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
          const SizedBox(height: 10),

          CustomTextFieldWidget(
            controller: commentController,
            hintText: 'type_here_your_cancel_reason'.tr,
            showLabelText: false,
            maxLines: 2,
            inputType: TextInputType.multiline,
            inputAction: TextInputAction.done,
            capitalization: TextCapitalization.sentences,
          ),
        ]),

        /// Submit, and a quiet "continue delivery" under it
        footer: Column(mainAxisSize: MainAxisSize.min, children: [
          CustomButtonWidget(
            buttonText: 'submit'.tr,
            isLoading: orderController.isLoading,
            onPressed: () async {
              if((orderController.selectedParcelCancelReason != null && orderController.selectedParcelCancelReason!.isNotEmpty) || commentController.text.isNotEmpty) {
                await orderController.updateOrderStatus(OrderModel(id: widget.orderId), parcel: true, AppConstants.canceled, reasons: orderController.selectedParcelCancelReason,
                  comment: commentController.text.trim(), stopOtherDataCall: true).then((success) async {
                  if(success) {
                    showCustomBottomSheet(
                      child: ParcelReturnDateTimeBottomSheet(orderId: widget.orderId, canceledDateTime: orderController.orderModel!.canceled!),
                    );
                    await orderController.getOrderWithId(widget.orderId);
                  }
                });
              }else{
                if(orderController.selectedParcelCancelReason != null && orderController.selectedParcelCancelReason!.isNotEmpty){
                  showCustomSnackBar('you_did_not_select_any_reason'.tr);
                }else if(commentController.text.isNotEmpty){
                  showCustomSnackBar('you_did_not_write_any_comment'.tr);
                }
              }
            },
          ),
          const SizedBox(height: 4),

          OrderTextLink(label: 'continue_delivery'.tr, onTap: () => Get.back()),
        ]),
      );
    });
  }
}
