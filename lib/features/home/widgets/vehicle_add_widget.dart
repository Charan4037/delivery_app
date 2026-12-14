import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_delivery/features/ride_module/add_vehicle/screens/add_vehicle_screen.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The ride driver's first card on Home. Pending approval: a title, a line about what happens after approval and the picture.
/// No vehicle yet: a title, a line, the picture and a big green "Add vehicle info" button.
class VehicleAddWidget extends StatelessWidget {
  final Vehicle? vehicle;
  const VehicleAddWidget({super.key, this.vehicle});

  @override
  Widget build(BuildContext context) {
    if(!(vehicle == null || vehicle?.vehicleRequestStatus == "pending")) {
      return const SizedBox();
    }

    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
      child: FlowCard(
        radius: 22,
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: vehicle?.vehicleRequestStatus == "pending" ? Row(children: [

          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('vehicle_approval_pending'.tr, style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text)),
              const SizedBox(height: 6),

              Text('after_approval_vehicle_information'.tr, style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: t.textMuted)),
            ]),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 80), child: Image.asset(Images.rideImage, fit: BoxFit.contain)),

        ]) : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

          Text('add_vehicle_information'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 18, height: 1.25, color: t.text)),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          Text('to_get_ride_request'.tr, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 14, height: 1.4, color: t.textMuted)),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          // The picture shrinks on short or narrow screens instead of pushing the button off.
          Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 150, maxWidth: 260),
            child: Image.asset(Images.rideImage, fit: BoxFit.contain),
          )),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          FlowButton(
            label: 'add_vehicle_info'.tr,
            onPressed: (){
              Get.to(()=> const AddVehicleScreen());
            },
          ),
        ]),
      ),
    );
  }
}
