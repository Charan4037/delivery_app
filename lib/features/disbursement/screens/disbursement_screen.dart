import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/disbursement/domain/models/disbursement_report_model.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/features/disbursement/widgets/disbursement_status_card_widget.dart';
import 'package:sixam_mart_delivery/features/disbursement/widgets/payment_information_dialog_widget.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';

/// The disbursement page: three money totals (pending / completed / canceled) as cards you can swipe, and the history of
/// disbursements in one white card, a row each; tapping a row opens its payment information.
class DisbursementScreen extends StatefulWidget {
  const DisbursementScreen({super.key});

  @override
  State<DisbursementScreen> createState() => _DisbursementScreenState();
}

class _DisbursementScreenState extends State<DisbursementScreen> {

  final JustTheController pendingToolTip = JustTheController();
  final JustTheController completedToolTip = JustTheController();
  final JustTheController cancelToolTip = JustTheController();

  @override
  void initState() {
    super.initState();
    Get.find<DisbursementController>().getDisbursementReport(1);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(
        title: 'disbursement'.tr,
        isBackButtonExist: true,
        actionWidget: Container(
          height: 36, width: 36,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(shape: BoxShape.circle, color: t.brand),
          child: GetBuilder<ProfileController>(builder: (profileController) {
            return Container(
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(width: 2, color: t.card)),
              margin: const EdgeInsets.all(1),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(200),
                child: CustomImageWidget(
                  image: (profileController.profileModel != null && Get.find<AuthController>().isLoggedIn()) ? profileController.profileModel!.imageFullUrl ?? '' : '',
                  width: 32, height: 32, fit: BoxFit.cover,
                ),
              ),
            );
          }),
        ),
      ),

      body: GetBuilder<DisbursementController>(builder: (disbursementController) {
        return disbursementController.disbursementReportModel != null ? WalletPageWidth(
          maxWidth: 640,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              /// the three totals, swipe sideways (each card is as tall as the tallest)
              const SizedBox(height: 16),
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                  DisbursementStatusCardWidget(
                    amount: disbursementController.disbursementReportModel!.pending!,
                    text: 'pending_disbursements'.tr,
                    isPending: true,
                    pendingToolTip: pendingToolTip,
                  ),

                  DisbursementStatusCardWidget(
                    amount: disbursementController.disbursementReportModel!.completed!,
                    text: 'completed_disbursements'.tr,
                    isCompleted: true,
                    completeToolTip: completedToolTip,
                  ),

                  DisbursementStatusCardWidget(
                    amount: disbursementController.disbursementReportModel!.canceled!,
                    text: 'canceled_transactions'.tr,
                    isCanceled: true,
                    canceledToolTip: cancelToolTip,
                  ),

                ])),
              ),
              const SizedBox(height: 22),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text("disbursement_history".tr, style: robotoBold.copyWith(fontSize: 18, color: t.text)),
              ),
              const SizedBox(height: 12),

              (disbursementController.disbursementReportModel!.disbursements != null  && disbursementController.disbursementReportModel!.disbursements!.isNotEmpty) ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: WalletListCard(children: [
                  for(int index = 0; index < disbursementController.disbursementReportModel!.disbursements!.length; index++)
                    _DisbursementRow(
                      disbursement: disbursementController.disbursementReportModel!.disbursements![index],
                      showDivider: index != disbursementController.disbursementReportModel!.disbursements!.length - 1,
                    ),
                ]),
              ) : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: WalletListCard(children: [WalletEmpty(text: 'no_history_available'.tr)]),
              ),

            ]),
          ),
        ) : const Center(child: CircularProgressIndicator());
      }),
    );
  }
}

/// One disbursement: the amount, the method and the date with the status pill; tapping opens the payment information.
class _DisbursementRow extends StatelessWidget {
  final Disbursements disbursement;
  final bool showDivider;
  const _DisbursementRow({required this.disbursement, required this.showDivider});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color statusColor = disbursement.status == 'completed' ? (t.dark ? const Color(0xFF5FD08D) : const Color(0xFF1F7A45))
        : disbursement.status == 'pending' ? (t.dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9)) : t.danger;

    return Column(children: [
      Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return PaymentInformationDialogWidget(disbursement: disbursement);
              }
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [

              Expanded(flex: 5, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                FittedBox(
                  fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    PriceConverterHelper.convertPrice(disbursement.disbursementAmount), textDirection: TextDirection.ltr,
                    style: robotoBold.copyWith(fontSize: 16, color: t.text),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  disbursement.withdrawMethod != null ? '${"payment_method".tr} : ${disbursement.withdrawMethod!.methodName}' : 'payment_method_deleted'.tr,
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(fontSize: 12.5, height: 1.3, color: t.textMuted),
                ),
              ])),
              const SizedBox(width: 10),

              Flexible(flex: 4, child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.center, children: [

                Text(
                  DateConverterHelper.dateTimeStringForDisbursement(disbursement.createdAt!),
                  textAlign: TextAlign.end, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted),
                ),
                const SizedBox(height: 6),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: statusColor.withValues(alpha: 0.12),
                    border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                  ),
                  child: Text(disbursement.status!.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 11.5, color: statusColor)),
                ),

              ])),
            ]),
          ),
        ),
      ),
      if(showDivider) Divider(height: 1, thickness: 1, color: t.divider),
    ]);
  }
}
