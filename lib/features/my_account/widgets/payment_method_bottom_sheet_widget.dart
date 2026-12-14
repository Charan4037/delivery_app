import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';

/// "Payment method": the online ways to pay the due, as choices with a green tick, and a Select button underneath.
class PaymentMethodBottomSheetWidget extends StatefulWidget {
  const PaymentMethodBottomSheetWidget({super.key});

  @override
  State<PaymentMethodBottomSheetWidget> createState() => _PaymentMethodBottomSheetWidgetState();
}

class _PaymentMethodBottomSheetWidgetState extends State<PaymentMethodBottomSheetWidget> {
  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return FlowSheet(
      child: GetBuilder<MyAccountController>(builder: (myAccountController) {
        final methods = Get.find<SplashController>().configModel!.activePaymentMethodList!;

        return Column(mainAxisSize: MainAxisSize.min, children: [

          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                Center(child: Text('payment_method'.tr, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 19, color: t.text))),
                const SizedBox(height: 14),

                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: 'pay_via_online'.tr, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
                    TextSpan(text: '  (${'faster_and_secure_way_to_pay_bill'.tr})', style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted)),
                  ]),
                ),
                const SizedBox(height: 14),

                for(int index = 0; index < methods.length; index++) Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FlowChoiceTile(
                    selected: myAccountController.paymentIndex == 1 && methods[index].getWay! == myAccountController.digitalPaymentName,
                    onTap: () {
                      myAccountController.setPaymentIndex(1);
                      myAccountController.changeDigitalPaymentName(methods[index].getWay!);
                    },
                    trailing: Container(
                      padding: t.dark ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4) : EdgeInsets.zero,
                      decoration: BoxDecoration(color: t.dark ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(8)),
                      child: CustomImageWidget(height: 20, width: 50, fit: BoxFit.contain, image: '${methods[index].getWayImageFullUrl}'),
                    ),
                    child: Text(methods[index].getWayTitle ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
                  ),
                ),

              ]))),
            ),
          ),

          FlowActionBar(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: CustomButtonWidget(
            buttonText: 'select'.tr,
            onPressed: () {
              double amount = Get.find<ProfileController>().profileModel!.payableBalance!;
              myAccountController.makeCollectCashPayment(amount, myAccountController.digitalPaymentName!);
            },
          )))),

        ]);
      }),
    );
  }
}
