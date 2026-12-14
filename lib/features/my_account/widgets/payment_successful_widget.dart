import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';

/// The page after paying the due online: a big round green tick (or a red warning) with one line, and an Okay button.
class PaymentSuccessfulWidget extends StatelessWidget {
  final bool success;
  const PaymentSuccessfulWidget({super.key, required this.success});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: const CustomAppBarWidget(title: '', isBackButtonExist: false),
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: Column(mainAxisSize: MainAxisSize.min, children: [

          AppDialogIconBubble(
            icon: success ? Icons.check_rounded : Icons.priority_high_rounded, size: 112,
            tone: success ? AppDialogTone.info : AppDialogTone.danger,
          ),
          const SizedBox(height: 24),

          Text(
            success ? 'your_payment_is_successfully_completed'.tr : 'your_payment_is_not_done'.tr,
            textAlign: TextAlign.center,
            style: robotoBold.copyWith(fontSize: 19, height: 1.3, color: t.text),
          ),
          const SizedBox(height: 32),

          CustomButtonWidget(buttonText: 'okay'.tr, onPressed: () => Get.offAllNamed(RouteHelper.getInitialRoute())),
        ]))),
      )),
    );
  }
}
