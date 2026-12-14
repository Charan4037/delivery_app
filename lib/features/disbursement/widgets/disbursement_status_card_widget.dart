import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';

/// One money total of the disbursement page (pending / completed / canceled): a coloured icon tile, the amount and what it is.
class DisbursementStatusCardWidget extends StatelessWidget {
  final double amount;
  final String text;
  final bool isPending;
  final bool isCompleted;
  final bool isCanceled;
  final JustTheController? pendingToolTip;
  final JustTheController? completeToolTip;
  final JustTheController? canceledToolTip;
  const DisbursementStatusCardWidget({super.key, required this.amount, this.isPending = false, this.isCompleted = false, this.isCanceled = false, required this.text,
    this.pendingToolTip, this.completeToolTip, this.canceledToolTip});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    /// pending = blue, completed = green, anything else = red (soft background, border, strong colour)
    final Color strong = isPending ? (t.dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9))
        : isCompleted ? (t.dark ? const Color(0xFF5FD08D) : const Color(0xFF1F7A45)) : t.danger;

    return Container(
      width: context.width * 0.68,
      constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
      margin: const EdgeInsetsDirectional.only(end: 12),
      padding: const EdgeInsets.all(16),
      decoration: walletCardDecoration(t, radius: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [

        Row(children: [
          Stack(children: [

            Container(
              height: 48, width: 48,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: strong.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(15),
                border: Border.all(color: strong.withValues(alpha: 0.35), width: 1.5),
              ),
              child: Image.asset(Images.transactionReportIcon, color: strong),
            ),

            Positioned(
              right: 4, top: 4,
              child: Image.asset(Images.onHoldTransactionIcon, height: 13, width: 13),
            ),
          ]),
          const Spacer(),

          JustTheTooltip(
            backgroundColor: t.dark ? t.brand : const Color(0xFF26332C),
            controller: isPending ? pendingToolTip : isCompleted ? completeToolTip : canceledToolTip,
            preferredDirection: AxisDirection.right,
            tailLength: 14,
            tailBaseWidth: 20,
            content: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                isPending ? 'pending_message'.tr : isCompleted ? 'completed_message'.tr : 'cancellation_message'.tr,
                style: robotoRegular.copyWith(color: Colors.white),
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                if(isPending) {
                  pendingToolTip!.showTooltip();
                } else if(isCompleted) {
                  completeToolTip!.showTooltip();
                } else {
                  canceledToolTip!.showTooltip();
                }
              },
              child: Container(
                height: 30, width: 30,
                decoration: BoxDecoration(color: strong.withValues(alpha: 0.12), shape: BoxShape.circle, border: Border.all(color: strong.withValues(alpha: 0.35))),
                child: Icon(Icons.info_outline_rounded, color: strong, size: 17),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 14),

        FittedBox(
          fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
          child: Text(
            PriceConverterHelper.convertPrice(amount),
            style: robotoBold.copyWith(fontSize: 24, height: 1.15, color: t.text),
            textDirection: TextDirection.ltr,
          ),
        ),
        const SizedBox(height: 4),

        Text(
          text, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, height: 1.3, color: t.textMuted),
        ),

      ]),
    );
  }
}
