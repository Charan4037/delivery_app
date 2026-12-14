import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The full-page earning filter: earning type and date range as soft choice chips, a date box for a custom range, and Reset /
/// Apply filter buttons at the bottom.
class MyEarningFilterScreen extends StatefulWidget {
  const MyEarningFilterScreen({super.key});

  @override
  State<MyEarningFilterScreen> createState() => _MyEarningFilterScreenState();
}

class _MyEarningFilterScreenState extends State<MyEarningFilterScreen> {

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'filter_by'.tr),

      body: GetBuilder<MyAccountController>(builder: (myAccountController) {
        return Column(children: [

          Expanded(
            child: WalletPageWidth(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: walletCardDecoration(t),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                    Text('select_earning_types'.tr, style: robotoBold.copyWith(fontSize: 14, color: t.textSecondary)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for(final String type in myAccountController.earningTypes) WalletChoiceChip(
                        label: type.tr,
                        selected: myAccountController.selectedEarningType == type,
                        onTap: () => myAccountController.setEarningType(type),
                      ),
                    ]),
                    const SizedBox(height: 20),

                    Text('select_date_range'.tr, style: robotoBold.copyWith(fontSize: 14, color: t.textSecondary)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for(final String range in myAccountController.dateTypes) WalletChoiceChip(
                        label: range.tr,
                        selected: myAccountController.selectedDateType == range,
                        onTap: () => myAccountController.setDateType(range),
                      ),
                    ]),

                    /// the date box of a custom range
                    if(myAccountController.selectedDateType == 'custom_date_range') ...[
                      const SizedBox(height: 16),

                      Material(
                        color: t.neutralTileBg, borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: () => myAccountController.showDatePicker(context),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: t.neutralTileBorder)),
                            child: Row(children: [
                              Icon(Icons.calendar_month_rounded, color: t.brandDark, size: 20),
                              const SizedBox(width: 10),
                              Expanded(child: Text(
                                myAccountController.from != null && myAccountController.to != null ? '${myAccountController.from} - ${myAccountController.to}' : 'custom_date_range'.tr,
                                maxLines: 2, overflow: TextOverflow.ellipsis,
                                style: robotoMedium.copyWith(fontSize: 14.5, color: myAccountController.from != null && myAccountController.to != null ? t.text : t.textMuted),
                              )),
                            ]),
                          ),
                        ),
                      ),
                    ],

                  ]),
                ),
              ),
            ),
          ),

          FlowActionBar(child: WalletPageWidth(child: Row(children: [

            Expanded(
              child: CustomButtonWidget(
                buttonText: 'reset'.tr,
                transparent: true,
                isBorder: true,
                borderColor: t.neutralTileBorder,
                fontColor: t.text,
                backgroundColor: Colors.transparent,
                onPressed: () {
                  // myAccountController.resetEarningFilter();
                  // myAccountController.getEarningReport(
                  //   offset: '1',
                  //   startDate: myAccountController.from, endDate: myAccountController.to,
                  //   type: myAccountController.selectedEarningType,
                  // ).then((value) {
                  //   Get.back(result: true);
                  // });
                },
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: CustomButtonWidget(
                buttonText: 'apply_filter'.tr,
                isLoading: myAccountController.isLoading,
                onPressed: () {
                  // myAccountController.showBottomLoader();
                  // myAccountController.getEarningReport(
                  //   offset: 1.toString(),
                  //   startDate: myAccountController.from, endDate: myAccountController.to,
                  //   type: myAccountController.selectedEarningType,
                  //   fromFilter: true,
                  // ).then((value) {
                  //   Get.back(result: true);
                  // });
                },
              ),
            ),

          ]))),

        ]);
      }),
    );
  }
}
