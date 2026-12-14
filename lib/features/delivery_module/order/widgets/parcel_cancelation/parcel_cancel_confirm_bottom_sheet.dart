import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/order_sheet_widgets.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "Are you sure you want to cancel the parcel?": red badge, the explanation, the return fare in big bold text, a red
/// "Yes, cancel" button and a quiet "continue delivery" link.
class ParcelCancelConfirmBottomSheet extends StatelessWidget {
  const ParcelCancelConfirmBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<OrderController>(builder: (orderController) {
      return OrderSheetFrame(
        onClose: () => Get.back(),
        body: Column(mainAxisSize: MainAxisSize.min, children: [
          const AppDialogIconBubble(icon: Icons.keyboard_return_rounded, tone: AppDialogTone.danger, size: 76),
          const SizedBox(height: 16),

          Text(
            'If you cancel, your parcel will be back to you when rider will be available. You will have to pay a return fee to your delivery man.'.tr, textAlign: TextAlign.center,
            style: robotoRegular.copyWith(fontSize: 14.5, height: 1.45, color: t.textMuted),
          ),
          const SizedBox(height: 22),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              PriceConverterHelper.convertPrice(165), textAlign: TextAlign.center, maxLines: 1,
              style: robotoBold.copyWith(fontSize: 28, color: t.text),
            ),
          ),
          const SizedBox(height: 2),

          Text('return_fare'.tr, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 15, color: t.textMuted)),
        ]),
        footer: Column(mainAxisSize: MainAxisSize.min, children: [
          CustomButtonWidget(
            buttonText: 'yes_cancel'.tr,
            backgroundColor: t.dark ? const Color(0xFFD64545) : t.danger,
            onPressed: () {

            },
          ),
          const SizedBox(height: 4),

          OrderTextLink(label: 'continue_delivery'.tr, onTap: () => Get.back()),
        ]),
      );
    });
  }
}
