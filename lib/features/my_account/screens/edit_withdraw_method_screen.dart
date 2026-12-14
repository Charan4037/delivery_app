import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_delivery/features/disbursement/domain/models/disbursement_method_model.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/withdraw_method_form_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';

class EditWithdrawMethodScreen extends StatefulWidget {
  final Methods method;
  const EditWithdrawMethodScreen({super.key, required this.method});

  @override
  State<EditWithdrawMethodScreen> createState() => _EditWithdrawMethodScreenState();
}

class _EditWithdrawMethodScreenState extends State<EditWithdrawMethodScreen> {

  @override
  void initState() {
    super.initState();
    DisbursementController disbursementController = Get.find<DisbursementController>();

    disbursementController.setMethodForEdit(widget.method);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return  GetBuilder<DisbursementController>(builder: (disbursementController) {

      return Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(title: 'edit_withdraw_method'.tr),

        body: WithdrawMethodFormWidget(
          disbursementController: disbursementController,
          title: 'edit_withdraw_method'.tr,
          selectedName: disbursementController.widthDrawMethods != null && disbursementController.widthDrawMethods!.isNotEmpty
              ? disbursementController.widthDrawMethods![disbursementController.selectedMethodIndex!].methodName! : 'select_payment_method'.tr,
          buttonText: 'edit_method'.tr,
          onSubmit: (data) {
            data['disbursement_withdrawal_method_id'] = widget.method.id.toString();
            disbursementController.addWithdrawMethod(data, isUpdate: true);
          },
        ),
      );
    });
  }
}
