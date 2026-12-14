import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/features/disbursement/domain/models/disbursement_report_model.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The details of one disbursement, in the standard dialog sheet.
class PaymentInformationDialogWidget extends StatelessWidget {
  final Disbursements disbursement;
  const PaymentInformationDialogWidget({super.key, required this.disbursement,});

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);
    final Color statusColor = disbursement.status == 'completed' ? (c.dark ? const Color(0xFF5FD08D) : c.green)
        : disbursement.status == 'pending' ? (c.dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9)) : c.red;

    Widget row(String label, Widget value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(child: Text(label, style: robotoMedium.copyWith(fontSize: 13.5, color: c.muted))),
        const SizedBox(width: 12),
        Flexible(child: value),
      ]),
    );

    return AppDialogShell(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          Row(children: [
            Expanded(child: Text(
              'payment_information'.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 18, color: c.text),
            )),
            const SizedBox(width: 8),
            InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 34, width: 34,
                decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.line)),
                child: Icon(Icons.close_rounded, size: 19, color: c.muted),
              ),
            ),
          ]),
          const SizedBox(height: 12),

          if(disbursement.status == 'completed') Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: c.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.green.withValues(alpha: 0.3)),
            ),
            child: Text(
              'you_payment_has_been_completed_your_will_receive_the_amount_within_7_day_please_wait_till_then'.tr,
              style: robotoMedium.copyWith(fontSize: 13, height: 1.4, color: c.dark ? const Color(0xFF5FD08D) : c.green),
            ),
          ),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.line)),
            child: Column(children: [

              row('payment_method'.tr, Text(
                disbursement.withdrawMethod?.methodName ?? 'not_found'.tr, textAlign: TextAlign.end,
                style: robotoBold.copyWith(fontSize: 14, color: c.text),
              )),
              Divider(height: 1, color: c.line),

              row('amount'.tr, Text(
                PriceConverterHelper.convertPrice(disbursement.disbursementAmount), textAlign: TextAlign.end, textDirection: TextDirection.ltr,
                style: robotoBold.copyWith(fontSize: 14, color: c.text),
              )),
              Divider(height: 1, color: c.line),

              row('disbursement_id'.tr, Text(
                disbursement.disbursementId.toString(), textAlign: TextAlign.end,
                style: robotoBold.copyWith(fontSize: 14, color: c.text),
              )),
              Divider(height: 1, color: c.line),

              row('status'.tr, Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                ),
                child: Text(disbursement.status!.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 12.5, color: statusColor)),
              )),

            ]),
          ),

        ]),
      ),
    );
  }
}
