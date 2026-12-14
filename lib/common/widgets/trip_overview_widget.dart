import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/drop_down_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/title_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/chart_widget.dart';
import 'package:sixam_mart_delivery/features/ride_module/review/screens/review_screen.dart';
import 'package:sixam_mart_delivery/features/ride_module/trip/controllers/trip_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The trips overview: the title with a soft green period chooser on the right, the chart, and the report numbers as tidy
/// rounded cards (label on the left, number on the right).
class TripOverviewWidget extends StatelessWidget {
  final TripController tripController;
  const TripOverviewWidget({super.key, required this.tripController});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return SingleChildScrollView(
      child: GetBuilder<TripController>(builder: (tripController) {
        return Column(children: [

          /// title and the period chooser
          Padding(
            padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, 16, Dimensions.paddingSizeDefault, 8),
            child: Row(children: [
              Expanded(child: Text(
                'trips_overview'.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(color: t.text, fontSize: 18),
              )),
              const SizedBox(width: 10),

              Container(
                width: 160,
                decoration: BoxDecoration(
                  color: t.tileBg,
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(width: 1, color: t.tileBorder),
                ),
                child: DropDownWidget<String>(
                  showText: true,
                  icon: Icon(Icons.arrow_drop_down_outlined, color: t.brandDark),
                  hintText: tripController.selectedOverview.tr,
                  showDivider: false,
                  padding: Dimensions.paddingSizeSmall,
                  items: tripController.selectedOverviewType.map((item) => CustomDropdownMenuItem<String>(
                      value: item,
                      child: Text(item.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: tripController.selectedOverview == item ? t.brandDark : t.textMuted,
                      ))
                  )).toList(),
                  onChanged: (value) {
                    tripController.setOverviewType(value!);
                  },
                ),
              )

            ]),
          ),
          const SizedBox(height: 8),

          const SizedBox(height: 220, child: ChartWidget()),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
            child: TitleWidget(title: 'reports'.tr),
          ),

          ReportsItemCard(title: 'total_trip', qty: tripController.tripOverView?.totalTrips?? 0),

          ReportsItemCard(title: 'total_trip_amount', amount: tripController.tripOverView?.totalEarn?? 0, isTotal: true),

          ReportsItemCard(title: 'total_cancel_trip', qty: tripController.tripOverView?.totalCancel?? 0),

          GestureDetector(
              onTap: ()=> Get.to(const ReviewScreen()),
              child: ReportsItemCard(title: 'total_review', qty: tripController.tripOverView?.totalReviews ?? 0)
          ),
          const SizedBox(height: 24),
        ]);
      }),
    );
  }
}


/// One report line: a white rounded card with the name on the left and the number (or amount) in green on the right.
class ReportsItemCard extends StatelessWidget {
  final String? title;
  final double? amount;
  final bool isTotal;
  final int? qty;
  final bool isReview;
  const ReportsItemCard({super.key, this.title, this.amount, this.isTotal = false, this.qty, this.isReview = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    final String value = isTotal ? PriceConverterHelper.convertPrice(amount!) : isReview ? amount!.toString() : qty!.toString();

    return FlowCard(
      margin: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, 0, Dimensions.paddingSizeDefault, 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(child: Text(title!.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14.5, color: t.text))),
        const SizedBox(width: 12),

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 160),
          child: FittedBox(
            fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd,
            child: Text(value, maxLines: 1, style: robotoBold.copyWith(fontSize: 16, color: t.brandDark)),
          ),
        ),
      ]),
    );
  }
}
