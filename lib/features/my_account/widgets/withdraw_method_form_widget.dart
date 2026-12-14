import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_dropdown_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/form_design_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/string_extension.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The body of the "add withdraw method" and "edit withdraw method" pages (they differ only in the name shown in the drop-down, the
/// button text and the data sent): a white section with the method drop-down and the fields of that method, and the big button at
/// the bottom. [onSubmit] gets the data to send once every required field is filled.
class WithdrawMethodFormWidget extends StatefulWidget {
  final DisbursementController disbursementController;
  final String title;
  final String selectedName;
  final String buttonText;
  final void Function(Map<String?, String> data) onSubmit;
  const WithdrawMethodFormWidget({super.key, required this.disbursementController, required this.title, required this.selectedName, required this.buttonText, required this.onSubmit});

  @override
  State<WithdrawMethodFormWidget> createState() => _WithdrawMethodFormWidgetState();
}

class _WithdrawMethodFormWidgetState extends State<WithdrawMethodFormWidget> {

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final DisbursementController disbursementController = widget.disbursementController;

    return Column(children: [

      Expanded(
        child: WalletPageWidth(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: FormSectionCard(
              icon: Icons.account_balance_wallet_rounded,
              title: widget.title,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                /// the method (the drop-down)
                Row(children: [
                  Flexible(child: Text('select_method'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 13.5, color: t.textSecondary))),
                  Text(' *', style: robotoBold.copyWith(fontSize: 13.5, color: t.danger)),
                ]),
                const SizedBox(height: 8),

                Container(
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: t.dark ? Colors.white.withValues(alpha: 0.07) : const Color(0xFFF3F6F4),
                    border: Border.all(color: t.dark ? Colors.white.withValues(alpha: 0.10) : const Color(0xFFE3E9E5)),
                  ),
                  child: CustomDropdown<int>(
                    onChange: (int? value, int index) {
                      disbursementController.setMethodId(index);
                      disbursementController.setMethod();
                    },
                    dropdownButtonStyle: DropdownButtonStyle(
                      height: 50,
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      primaryColor: t.text,
                    ),
                    dropdownStyle: DropdownStyle(
                      elevation: 10,
                      color: t.card,
                      borderRadius: BorderRadius.circular(14),
                      padding: const EdgeInsets.all(6),
                    ),
                    items: disbursementController.methodList,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 10),
                      child: Text(widget.selectedName, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 15, color: t.text)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                /// the fields of the chosen method
                for(int index = 0; index < disbursementController.methodFields.length; index++) Padding(
                  padding: EdgeInsets.only(bottom: index != disbursementController.methodFields.length-1 ? 16 : 0),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [

                    Expanded(
                      child: CustomTextFieldWidget(
                        labelText: disbursementController.methodFields[index].inputName.toString().replaceAll('_', ' ').toTitleCase(),
                        hintText: disbursementController.methodFields[index].placeholder ?? '',
                        controller: disbursementController.textControllerList[index],
                        capitalization: TextCapitalization.words,
                        inputType: disbursementController.methodFields[index].inputType == 'phone' ? TextInputType.phone : disbursementController.methodFields[index].inputType == 'number'
                          ? TextInputType.number : disbursementController.methodFields[index].inputType == 'email' ? TextInputType.emailAddress : TextInputType.name,
                        focusNode: disbursementController.focusList[index],
                        nextFocus: index != disbursementController.methodFields.length-1 ? disbursementController.focusList[index + 1] : null,
                        isRequired: disbursementController.methodFields[index].isRequired == 1,
                      ),
                    ),

                    if(disbursementController.methodFields[index].inputType == 'date') ...[
                      const SizedBox(width: 10),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );
                          if (pickedDate != null) {
                            String formattedDate = DateConverterHelper.dateTimeForCoupon(pickedDate);
                            setState(() {
                              disbursementController.textControllerList[index].text = formattedDate;
                            });
                          }

                        },
                        child: const FlowIconTile(icon: Icons.calendar_month_rounded, size: 44),
                      ),
                    ],

                  ]),
                ),

              ]),
            ),
          ),
        ),
      ),

      FlowActionBar(child: WalletPageWidth(child: CustomButtonWidget(
        isLoading: disbursementController.isLoading,
        buttonText: widget.buttonText,
        onPressed: () {
          bool fieldEmpty = false;
          for (var element in disbursementController.methodFields) {
            if(element.isRequired == 1){
              if(disbursementController.textControllerList[disbursementController.methodFields.indexOf(element)].text.isEmpty){
                fieldEmpty = true;
              }
            }
          }

          if(fieldEmpty){
            showCustomSnackBar('required_fields_can_not_be_empty'.tr);
          }else{
            Map<String?, String> data = {};
            data['withdraw_method_id'] = disbursementController.widthDrawMethods![disbursementController.selectedMethodIndex!].id.toString();
            for (var result in disbursementController.methodFields) {
              data[result.inputName] = disbursementController.textControllerList[disbursementController.methodFields.indexOf(result)].text.trim();
            }
            widget.onSubmit(data);
          }
        },
      ))),

    ]);
  }
}
