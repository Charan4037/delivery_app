import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/features/ride_module/ride_order/domain/models/trip_details_model.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The income of one ride: fare, coupon, discount and tips, and the sub total the rider keeps.
class RideIncomeBottomSheet extends StatelessWidget {
  final RideDetails tripDetail;
  const RideIncomeBottomSheet({super.key, required this.tripDetail});

  @override
  Widget build(BuildContext context) {
    final double subTotal = _calculateSubTotal(
      tripDetail.paidFare ?? 0,
      tripDetail.adminCommission ?? 0,
      tripDetail.couponAmount ?? 0,
      tripDetail.discountAmount ?? 0,
    );

    return WalletDetailSheet(
      header: WalletSheetHeader(
        title: '${'ride'.tr}# ${tripDetail.refId}',
        amount: PriceConverterHelper.convertPrice(subTotal),
        icon: Icons.directions_car_filled_outlined,
      ),
      rows: [
        PaymentItemInfoWidget(
          icon: Images.farePrice,
          title: 'fare_price'.tr,
          amount: _calculateFarePrice(
            tripDetail.paidFare ?? 0,
            tripDetail.adminCommission ?? 0,
            tripDetail.tips ?? 0,
          ),
          toolTipText: 'include_idle_waiting_fee'.tr,
        ),

        if(tripDetail.couponAmount != 0 )
          PaymentItemInfoWidget(
            icon: Images.deliveryIncome,
            title: 'coupon_amount'.tr,
            amount: tripDetail.couponAmount ?? 0,
          ),

        if(tripDetail.discountAmount != 0 )
          PaymentItemInfoWidget(
            icon: Images.discountAmount,
            title: 'discount_amount'.tr,
            amount: tripDetail.discountAmount ?? 0,
          ),

        if(tripDetail.tips != 0 )
          PaymentItemInfoWidget(
            icon: Images.tipsSmallIcon,
            title: 'tips'.tr,
            amount: tripDetail.tips ?? 0,
          ),

        PaymentItemInfoWidget(
          title: 'sub_total'.tr,
          amount: subTotal,
          isSubTotal: true,
        ),
      ],
      footer: WalletNote(text: 'income_hint_note'.tr),
    );
  }

  double _calculateFarePrice(
      double paidFare, double adminCommission, double tips
      ){
    return paidFare   - adminCommission - tips;
  }

  double _calculateSubTotal(
      double paidFare, double adminCommission, double coupon, double discount,
      ){
    return paidFare + coupon + discount  - adminCommission;
  }
}


/// One line of an income breakdown: a small icon (when there is one), the name (with an optional "i" that explains it) and the amount.
class PaymentItemInfoWidget extends StatefulWidget {
  final String? icon;
  final String title;
  final double amount;
  final bool isSubTotal;
  final bool isFromTripDetails;
  final String? paymentType;
  final bool discount;
  final String? toolTipText;
  final String? subTitle;
  const PaymentItemInfoWidget({
    super.key, required this.title,  this.icon, required this.amount,  this.isSubTotal = false,
    this.isFromTripDetails = false, this.paymentType,  this.discount = false, this.toolTipText,
    this.subTitle
  });

  @override
  State<PaymentItemInfoWidget> createState() => _PaymentItemInfoWidgetState();
}

class _PaymentItemInfoWidgetState extends State<PaymentItemInfoWidget> {
  JustTheController tooltipController = JustTheController();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool strong = widget.isSubTotal || widget.isFromTripDetails;

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if(widget.icon != null) ...[
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Image.asset(widget.icon!, width: 18, height: 18, color: t.brandDark),
        ),
        const SizedBox(width: 10),
      ],

      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Flexible(child: Text(
            widget.title,
            style: (widget.isSubTotal ? robotoBold : robotoMedium).copyWith(fontSize: 14, height: 1.3, color: widget.isSubTotal ? t.text : t.textMuted),
          )),
          if(widget.toolTipText != null) JustTheTooltip(
            backgroundColor: t.dark ? t.brand : const Color(0xFF26332C),
            controller: tooltipController,
            preferredDirection: AxisDirection.right,
            tailLength: 10,
            tailBaseWidth: 20,
            content: Container(
              width: 150,
              padding: const EdgeInsets.all(12),
              child: Text(
                widget.toolTipText!.tr,
                style: robotoRegular.copyWith(color: Colors.white, fontSize: 13),
              ),
            ),
            child: InkWell(
              onTap: () async {
                tooltipController.showTooltip();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.info_outline_rounded, color: t.textMuted, size: 16),
              ),
            ),
          ),
        ]),

        if(widget.subTitle != null) Text(
          widget.subTitle!.tr,
          style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted),
        ),
      ])),
      const SizedBox(width: 10),

      strong ? Text(
        PriceConverterHelper.convertPrice(widget.amount),
        textDirection: TextDirection.ltr,
        style: robotoBold.copyWith(fontSize: 16, color: t.brandDark),
      ) : widget.paymentType != null ? Text(widget.paymentType!, style: robotoMedium.copyWith(fontSize: 14, color: t.brandDark)) :

      Text(
        widget.discount ? '-${PriceConverterHelper.convertPrice(widget.amount)}' : PriceConverterHelper.convertPrice(widget.amount),
        textDirection: TextDirection.ltr,
        style: robotoBold.copyWith(fontSize: 14, color: widget.discount ? t.danger : t.text),
      ),

    ]);
  }
}
