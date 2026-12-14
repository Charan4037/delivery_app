import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/withdraw_method_form_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';

class AddWithDrawMethodScreen extends StatefulWidget {
  const AddWithDrawMethodScreen({super.key});

  @override
  State<AddWithDrawMethodScreen> createState() => _AddWithDrawMethodScreenState();
}

class _AddWithDrawMethodScreenState extends State<AddWithDrawMethodScreen> {

  @override
  void initState() {
    super.initState();
    Get.find<DisbursementController>().setMethodId(0, canUpdate: false);
    Get.find<DisbursementController>().setMethod(isUpdate: false);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return  GetBuilder<DisbursementController>(builder: (disbursementController) {

      return Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(title: 'add_withdraw_method'.tr),

        body: WithdrawMethodFormWidget(
          disbursementController: disbursementController,
          title: 'add_withdraw_method'.tr,
          selectedName: disbursementController.widthDrawMethods != null && disbursementController.widthDrawMethods!.isNotEmpty
              ? disbursementController.widthDrawMethods![0].methodName! : 'select_payment_method'.tr,
          buttonText: 'add_method'.tr,
          onSubmit: (data) {
            disbursementController.addWithdrawMethod(data);
          },
        ),
      );
    });
  }
}
