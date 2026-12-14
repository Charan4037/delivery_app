import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_dropdown_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/custom_drop_down.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/success_dialog_widget.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The withdraw request sheet: choose the withdraw method, type the amount (or tap a quick amount), add a remark and send.
class WithdrawBottomSheet extends StatefulWidget {
  final double withdrawAmount;
  const WithdrawBottomSheet({super.key, required this.withdrawAmount});

  @override
  State<WithdrawBottomSheet> createState() => _WithdrawBottomSheetState();
}

class _WithdrawBottomSheetState extends State<WithdrawBottomSheet> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final TextInputFormatter _amountInputFormatter = TextInputFormatter.withFunction((oldValue, newValue) {
    final String text = newValue.text;
    if (text.isEmpty || RegExp(r'^\d*\.?\d{0,2}$').hasMatch(text)) {
      return newValue;
    }
    return oldValue;
  });

  List<DropdownItem<int>> payments = [];

  int selectedIndex = -1;
  final List<int> _suggestedAmount = [100, 200, 300, 400, 500];


  @override
  void initState() {
    super.initState();

    amountController.text = "${widget.withdrawAmount}";
    Get.find<DisbursementController>().updateSelectedWithdrawMethod(shouldUpdate: false);
    Get.find<DisbursementController>().setMethod(isUpdate: false);
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<DisbursementController>(builder: (disburseController){

      var withdrawList = disburseController.disbursementMethodBody?.methods;

      payments = [];
      for(int index=0; index< (withdrawList?.length ?? 0); index++) {
        payments.add(DropdownItem<int>(value: index + 1, child: SizedBox(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(withdrawList?[index].methodName ?? "", maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 15, color: t.text)),
          ),
        )));
      }

      final bool tooMuch = widget.withdrawAmount < _convertDouble(amountController.text);

      // the sheet rises with the keyboard and its content scrolls
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: FlowSheet(
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                  Center(child: Text('withdraw'.tr, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 19, color: t.text))),
                  const SizedBox(height: 16),

                  CustomDropDown(
                    itemList: payments,
                    title: 'select_withdrawal_method'.tr,
                    onChange: (int? value, int index) {
                      disburseController.updateSelectedWithdrawMethod(newValue: withdrawList?[index]);
                    },
                  ),

                  /// the details of the chosen method
                  if(disburseController.selectedWithdrawMethod != null) Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.neutralTileBorder)),
                    child: Column(children: [
                      for(int index = 0; index < (disburseController.selectedWithdrawMethod?.methodFields?.length ?? 0); index++) Padding(
                        padding: EdgeInsets.only(bottom: index == disburseController.selectedWithdrawMethod!.methodFields!.length - 1 ? 0 : 8),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Expanded(flex: 4, child: Text(
                            disburseController.selectedWithdrawMethod?.methodFields![index].userInput!.replaceAll('_', ' ').capitalizeFirst ?? "",
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted),
                          )),
                          Text('  :  ', style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted)),

                          Expanded(flex: 5, child: Text(
                            '${disburseController.selectedWithdrawMethod?.methodFields![index].userData}',
                            style: robotoBold.copyWith(fontSize: 13.5, color: t.text),
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                          )),
                        ]),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 22),

                  /// the amount
                  Row(children: [
                    Expanded(child: Text('withdraw_amount'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: t.text))),
                    const SizedBox(width: 8),
                    Flexible(child: Text(
                      PriceConverterHelper.convertPrice(widget.withdrawAmount), maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr,
                      style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted),
                    )),
                  ]),
                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: t.neutralTileBg, borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: tooMuch ? t.danger : t.neutralTileBorder, width: tooMuch ? 1.5 : 1),
                    ),
                    child: TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textAlign: TextAlign.center,
                      cursorColor: t.brand,
                      style: robotoBold.copyWith(fontSize: 28, color: !tooMuch ? t.brandDark : t.danger),
                      inputFormatters: [_amountInputFormatter],
                      decoration: InputDecoration(
                        hintText: 'enter_amount'.tr,
                        hintStyle: robotoRegular.copyWith(fontSize: 16, color: t.textMuted),
                        border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
                        filled: false,
                      ),
                      onChanged: (String value) {
                        selectedIndex = -1;
                        setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  /// quick amounts
                  Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                    for(int index = 0; index < _suggestedAmount.length; index++) InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () {
                        amountController.text = '${_suggestedAmount[index]}';
                        selectedIndex = index;
                        setState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: index == selectedIndex ? t.brand : t.card,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: index == selectedIndex ? t.brand : t.neutralTileBorder),
                        ),
                        child: Text(
                          PriceConverterHelper.convertPrice(_suggestedAmount[index].toDouble()), textDirection: TextDirection.ltr,
                          style: robotoBold.copyWith(fontSize: 13.5, color: index == selectedIndex ? Colors.white : t.brandDark),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 22),

                  /// the remark
                  Text('remark'.tr, style: robotoBold.copyWith(fontSize: 16, color: t.text)),
                  const SizedBox(height: 10),

                  CustomTextFieldWidget(
                    controller: noteController,
                    hintText: 'remark_text'.tr,
                    showLabelText: false,
                    maxLines: 2,
                    inputType: TextInputType.multiline,
                    inputAction: TextInputAction.done,
                    capitalization: TextCapitalization.sentences,
                  ),

                ]))),
              ),
            ),

            FlowActionBar(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: CustomButtonWidget(
              buttonText: 'withdraw_request'.tr,
              isLoading: disburseController.isLoading,
              onPressed:  widget.withdrawAmount >= _convertDouble(amountController.text) ? () async {

                if(disburseController.selectedWithdrawMethod == null){
                  showCustomSnackBar("select_withdrawal_method".tr);
                } else if(_convertDouble(amountController.text) <= 0){
                  showCustomSnackBar("amount_should_not_be_zero".tr);
                } else{
                  Map<String, dynamic> data = {};
                  data['id'] = disburseController.widthDrawMethods?[disburseController.selectedMethodIndex!].id.toString();
                  double amountValue = double.tryParse(amountController.text.trim()) ?? 0.0;
                  data['amount'] = amountValue.toStringAsFixed(2);
                  data['sender_note'] = noteController.text.trim();

                  for (int i = 0; i < disburseController.methodFields.length; i++) {
                    var result = disburseController.methodFields[i];

                    if (disburseController.selectedWithdrawMethod?.methodFields != null && disburseController.selectedWithdrawMethod!.methodFields!.isNotEmpty
                        && i < disburseController.selectedWithdrawMethod!.methodFields!.length) {
                      data[result.inputName!] = disburseController.selectedWithdrawMethod?.methodFields?[i].userData ?? '';
                    } else {
                      data[result.inputName!] = '';
                    }
                  }

                  await disburseController.createWithdrawRequest(data).then((success){
                    if(success){
                      Get.back();
                      Future.delayed(Duration(milliseconds: 1000),(){
                        Get.dialog(const SuccessDialogWidget());
                      });
                    }
                  });
                }
              } : null,
            )))),

          ]),
        ),
      );
    });
  }

  double _convertDouble(String text){
    try{
      return double.tryParse(text) ?? 0;
    }catch (e) {
      return 0;
    }
  }
}
