import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/ride_module/ride_order/controllers/ride_controller.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/ride_helper.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Active ride": a white card (tap anywhere to open the ride) with the ride number and date, a soft green panel holding the
/// estimated fare and the ride's status, and the estimated drop-off time. Nothing is shown when there is no running ride.
class ActiveRideWidget extends StatelessWidget {
  const ActiveRideWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RideController>(
        builder: (rideController) {
          final ProfileTokens t = ProfileTokens.of(context);

          String capitalize(String s) => s[0].toUpperCase() + s.substring(1);
          String tripDate = '0', suffix = 'st';
          if(rideController.lastRideDetails != null && rideController.lastRideDetails!.isNotEmpty){
            tripDate = DateConverterHelper.dateTimeStringToDateOnly(rideController.lastRideDetails![0].createdAt!);
            if(tripDate == "1"){
              suffix = "st";
            }else if(tripDate == "2"){
              suffix = "nd";
            }else if(tripDate == "3"){
              suffix = "rd";
            }else{
              suffix = "th";
            }
          }

          if(!(rideController.lastRideDetails != null && rideController.lastRideDetails!.isNotEmpty && rideController.lastRideDetails![0].currentStatus != 'completed' && rideController.lastRideDetails![0].currentStatus != 'cancelled')) {
            return const SizedBox();
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
            child: FlowCard(
              radius: 22,
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault + 1),
              onTap: ()=> RideHelper.navigateToNextScreen(id: rideController.lastRideDetails![0].id),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                Row(children: [
                  Expanded(child: Text('active_ride'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text))),
                  const SizedBox(width: Dimensions.paddingSizeSmall),

                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Flexible(child: Text('see_details'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 13.5, color: t.brand))),
                      Icon(Icons.chevron_right_rounded, size: 18, color: t.brand),
                    ]),
                  ),
                ]),
                const SizedBox(height: 4),

                Text(
                  '${'ride_id'.tr} # ${rideController.lastRideDetails?[0].refId}   |   $tripDate$suffix ${DateConverterHelper.dateTimeStringToMonthAndYear(rideController.lastRideDetails![0].createdAt!)}',
                  maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoMedium.copyWith(fontSize: 13, height: 1.3, color: t.textMuted),
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault - 3),

                // The fare and the status, on a soft green panel.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault, horizontal: Dimensions.paddingSizeDefault),
                  decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.tileBorder)),
                  child: Column(children: [
                    Text('est_trip_amount'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 13, color: t.textMuted)),
                    const SizedBox(height: 2),

                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        PriceConverterHelper.convertPrice(double.tryParse(rideController.lastRideDetails![0].estimatedFare??'0')??0),
                        maxLines: 1, textDirection: TextDirection.ltr,
                        style: robotoBold.copyWith(fontSize: 26, height: 1.2, color: t.text),
                      ),
                    ),
                    const SizedBox(height: 8),

                    FlowPill(label: capitalize(rideController.lastRideDetails![0].currentStatus!.tr)),
                  ]),
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall + 2),

                Row(children: [
                  Icon(Icons.schedule_rounded, size: 17, color: t.textMuted),
                  const SizedBox(width: 6),

                  Expanded(child: Text(
                    '${'est_drop_off_time'.tr} - ${rideController.lastRideDetails![0].estimatedTime} min',
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(fontSize: 13.5, height: 1.3, color: t.textSecondary),
                  )),
                ]),

              ]),
            ),
          );
        }
    );
  }
}
