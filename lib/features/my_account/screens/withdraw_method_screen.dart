import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_loader.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_delivery/features/disbursement/domain/models/disbursement_method_model.dart';
import 'package:sixam_mart_delivery/features/disbursement/helper/disbursement_helper.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/helper/string_extension.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/confirm_dialog_widget.dart';

class WithdrawMethodScreen extends StatefulWidget {
  final bool isFromDashboard;
  const WithdrawMethodScreen({super.key, required this.isFromDashboard});

  @override
  State<WithdrawMethodScreen> createState() => _WithdrawMethodScreenState();
}

class _WithdrawMethodScreenState extends State<WithdrawMethodScreen> {

  DisbursementHelper disbursementHelper = DisbursementHelper();

  @override
  void initState() {
    super.initState();
    initCall();
  }

  Future<void> initCall() async {

    Get.find<DisbursementController>().getDisbursementMethodList();
    Get.find<DisbursementController>().getWithdrawMethodList();
    disbursementHelper.enableDisbursementWarningMessage(false, canShowDialog: !widget.isFromDashboard);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<DisbursementController>(builder: (disbursementController) {
      return Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(title: 'withdraw_method'.tr),

        floatingActionButton: disbursementController.disbursementMethodBody != null && disbursementController.disbursementMethodBody!.methods!.isNotEmpty? FloatingActionButton(
          heroTag: 'withdraw_method_fab',
          onPressed: () => Get.toNamed(RouteHelper.getAddWithdrawMethodRoute()),
          backgroundColor: t.brand,
          elevation: t.dark ? 0 : 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ) : const SizedBox(),

        body: disbursementController.disbursementMethodBody != null ? disbursementController.disbursementMethodBody!.methods!.isNotEmpty ? RefreshIndicator(
          onRefresh: () async {
            await Get.find<DisbursementController>().getDisbursementMethodList();
            await Get.find<DisbursementController>().getWithdrawMethodList();
          },
          child: WalletPageWidth(
            child: ListView.builder(
              itemCount: disbursementController.disbursementMethodBody!.methods!.length + 1,
              padding: EdgeInsets.fromLTRB(16, 16, 16, 96 + MediaQuery.paddingOf(context).bottom),
              physics: const AlwaysScrollableScrollPhysics(),
              itemBuilder: (context, position) {

                if(position == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text('withdraw_method_list'.tr, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
                  );
                }

                final int index = position - 1;
                Methods method = disbursementController.disbursementMethodBody!.methods![index];
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: walletCardDecoration(t),
                  child: Column(children: [

                    /// the name of the method, "default" tag and the menu
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 6, 12),
                      child: Row(children: [

                        const FlowIconTile(icon: Icons.account_balance_wallet_rounded, size: 40),
                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            '${method.methodName}', maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: robotoBold.copyWith(fontSize: 15.5, height: 1.25, color: t.text),
                          ),
                        ),

                        if (method.isDefault == true) ...[
                          const SizedBox(width: 8),
                          FlowPill(label: 'default'.tr, tone: FlowTone.blue),
                        ],

                        PopupMenuButton(
                          position: PopupMenuPosition.under,
                          offset: const Offset(0, 8),
                          color: t.card,
                          surfaceTintColor: Colors.transparent,
                          elevation: t.dark ? 2 : 8,
                          icon: Icon(Icons.more_vert_rounded, color: t.textMuted),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: t.cardBorder)),
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'status',
                              child: Row(children: [
                                Expanded(child: Text('mark_as_default'.tr, style: robotoMedium.copyWith(fontSize: 14.5, color: t.text))),
                                const SizedBox(width: 12),
                                SizedBox(
                                  width: 24, height: 24,
                                  child: Checkbox(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                    side: BorderSide(color: t.neutralTileBorder, width: 1.5),
                                    value: method.isDefault,
                                    activeColor: t.brand,
                                    onChanged: (value) {
                                      disbursementController.makeDefaultMethod({'id': '${method.id}', 'is_default': '1'}, index);
                                    }
                                  ),
                                ),
                              ]),
                            ),

                            PopupMenuItem(
                              value: 'edit',
                              child: Row(children: [
                                Icon(Icons.edit_outlined, size: 19, color: t.dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9)),
                                const SizedBox(width: 10),
                                Text('edit'.tr, style: robotoMedium.copyWith(fontSize: 14.5, color: t.text)),
                              ]),
                            ),

                            PopupMenuItem(
                              value: 'delete',
                              child: Row(children: [
                                Icon(Icons.delete_outline_rounded, size: 19, color: t.danger),
                                const SizedBox(width: 10),
                                Text('delete'.tr, style: robotoMedium.copyWith(fontSize: 14.5, color: t.danger)),
                              ]),
                            ),
                          ],
                          onSelected: (value) async {
                            if(value == 'edit') {
                              Get.toNamed(RouteHelper.getEditWithdrawMethodRoute(method: method));
                            }else if(value == 'delete') {
                              Get.dialog(ConfirmDialogWidget(id: method.id!), barrierDismissible: false);
                            }else {
                              Get.dialog(const CustomLoaderWidget(), barrierDismissible: false);
                              await disbursementController.makeDefaultMethod({'id': '${method.id}', 'is_default': '1'}, index);
                            }
                          },
                        ),
                      ]),
                    ),
                    Divider(height: 1, thickness: 1, color: t.divider),

                    /// what was saved for this method
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 2),
                      child: Column(children: [
                        for(int fieldIndex = 0; fieldIndex < method.methodFields!.length; fieldIndex++) Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Expanded(
                              flex: 4,
                              child: Text(
                                (method.methodFields![fieldIndex].userInput ?? '').replaceAll('_', ' ').toTitleCase(),
                                style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted),
                                maxLines: 2, overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text('  :  ', style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted)),

                            Expanded(
                              flex: 5,
                              child: Text(
                                method.methodFields?[fieldIndex].userData ?? 'N/A',
                                style: robotoBold.copyWith(fontSize: 13.5, color: t.text),
                                maxLines: 2, overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ]),
                        ),
                      ]),
                    ),

                  ]),
                );
              },
            ),
          ),
        ) : const EmptyWithdrawScreen() : const Center(child: CircularProgressIndicator()),
      );
    });
  }
}

/// "No withdraw method yet": a soft green circle, a title, a hint and the button that adds one.
class EmptyWithdrawScreen extends StatelessWidget {
  const EmptyWithdrawScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 360), child: Column(mainAxisSize: MainAxisSize.min, children: [

          Container(
            height: 84, width: 84,
            decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
            child: Icon(Icons.account_balance_wallet_outlined, size: 38, color: t.brandDark),
          ),
          const SizedBox(height: 18),

          Text('withdraw_method'.tr, style: robotoBold.copyWith(fontSize: 18, color: t.text), textAlign: TextAlign.center),
          const SizedBox(height: 8),

          Text('add_withdraw_hint'.tr, style: robotoRegular.copyWith(
            fontSize: 14, height: 1.5, color: t.textMuted,
          ), textAlign: TextAlign.center),
          const SizedBox(height: 24),

          CustomButtonWidget(
            buttonText: "add_withdraw_info".tr,
            onPressed: () => Get.toNamed(RouteHelper.getAddWithdrawMethodRoute()),
          ),

        ])),
      ),
    );
  }
}
