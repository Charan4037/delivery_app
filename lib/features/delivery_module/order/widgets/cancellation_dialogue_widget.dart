import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';

/// "Select cancellation reason": a dialog with a red badge, a bold title, the reasons as tappable rounded rows (the chosen one
/// highlighted in green) and two 46 px buttons (Cancel quiet, Submit red). A long list of reasons scrolls inside the dialog.
class CancellationDialogueWidget extends StatelessWidget {
  final int? orderId;
  const CancellationDialogueWidget({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    Get.find<OrderController>().getOrderCancelReasons();
    final AppDialogColors c = AppDialogColors.of(context);
    /// the dialog is only as tall as its content; a long list of reasons scrolls inside this limit
    final double maxHeight = (MediaQuery.of(context).size.height * 0.8).clamp(240.0, 680.0);

    return AppDialogShell(
      maxWidth: 440,
      padding: EdgeInsets.zero,
      child: GetBuilder<OrderController>(builder: (orderController) {
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            /// header
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 14),
              child: Column(children: [
                const AppDialogIconBubble(icon: Icons.close_rounded, size: 60),
                const SizedBox(height: 14),
                Text(
                  'select_cancellation_reasons'.tr, textAlign: TextAlign.center,
                  style: robotoBold.copyWith(fontSize: 18, height: 1.25, color: c.text),
                ),
              ]),
            ),

            /// the reasons
            Flexible(
              child: orderController.orderCancelReasons != null ? orderController.orderCancelReasons!.isNotEmpty ? ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
                itemCount: orderController.orderCancelReasons!.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final String? reason = orderController.orderCancelReasons![index].reason;
                  final bool selected = reason == orderController.cancelReason;
                  return _ReasonRow(
                    text: reason ?? '', selected: selected,
                    onTap: () => orderController.setOrderCancelReason(reason),
                  );
                },
              ) : SizedBox(height: 90, child: Center(child: Text('no_reasons_available'.tr, style: robotoMedium.copyWith(color: c.muted))))
                  : const SizedBox(height: 90, child: Center(child: AppDialogBusy())),
            ),

            /// buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
              child: !orderController.isLoading ? Row(children: [
                Expanded(child: AppDialogButton(label: 'cancel'.tr, kind: AppDialogButtonKind.quiet, onTap: () => Get.back())),
                const SizedBox(width: 12),

                Expanded(child: AppDialogButton(
                  label: 'submit'.tr, kind: AppDialogButtonKind.danger,
                  onTap: () {
                    if(orderController.cancelReason != '' && orderController.cancelReason != null){
                      orderController.updateOrderStatus(OrderModel(id: orderId), AppConstants.canceled, back: true, reason: orderController.cancelReason).then((success) {
                        if(success) {
                          Get.find<ProfileController>().getProfile();
                          Get.find<OrderController>().getRunningOrders(orderController.offset);
                        }
                      });
                    }else{
                      if(Get.isDialogOpen!){
                        Get.back();
                      }
                      showCustomSnackBar('you_did_not_select_select_any_reason'.tr);
                    }
                  },
                )),
              ]) : const AppDialogBusy(),
            ),
          ]),
        );
      }),
    );
  }
}

/// One cancellation reason: a rounded row with a round tick on the left; the chosen one gets a green outline and tint.
class _ReasonRow extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;
  const _ReasonRow({required this.text, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);
    final BorderRadius radius = BorderRadius.circular(14);

    return Container(
      decoration: BoxDecoration(
        color: selected ? c.green.withValues(alpha: c.dark ? 0.16 : 0.08) : c.surface,
        borderRadius: radius,
        border: Border.all(color: selected ? c.green : c.line, width: selected ? 1.6 : 1),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(children: [
              Icon(selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 22, color: selected ? c.green : c.muted),
              const SizedBox(width: 12),
              Expanded(child: Text(
                text, maxLines: 3, overflow: TextOverflow.ellipsis,
                style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 14.5, height: 1.3, color: c.text),
              )),
            ]),
          ),
        ),
      ),
    );
  }
}
