import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_confirmation_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/dashboard/widgets/new_request_dialog_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/home/widgets/location_access_dialog.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/ride_module/ride_order/controllers/ride_controller.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';

/// The one place that decides what happens when the delivery man taps "online / offline" - from the Home card or from the Profile
/// switch, so both always behave the same:
///  - with a running order (or ride) he cannot go offline: a note says so;
///  - going offline asks first;
///  - going online checks the location permission first (the app needs his position to send him requests).
class OnlineStatusHelper {
  OnlineStatusHelper._();

  /// [goOnline] is the state he asked for. Returns when the change has been sent to the server (or refused / cancelled).
  static Future<void> change(bool goOnline) async {
    final ProfileController profileController = Get.find<ProfileController>();
    final OrderController orderController = Get.find<OrderController>();
    final RideController rideController = Get.find<RideController>();
    final bool isRideActive = AppConstants.appMode == AppMode.ride;
    final bool haveRunningRide = rideController.lastRideDetails != null && rideController.lastRideDetails!.isNotEmpty
        && rideController.lastRideDetails![0].currentStatus != 'completed' && rideController.lastRideDetails![0].currentStatus != 'cancelled';

    if(!isRideActive && !goOnline && (orderController.currentOrderList?.isNotEmpty ?? false)) {
      _note('you_can_not_go_offline_now'.tr);
    } else if(isRideActive && !goOnline && haveRunningRide) {
      _note('you_can_not_go_offline_now_for_ride'.tr);
    } else if(!goOnline) {
      showCustomBottomSheet(
        child: CustomConfirmationBottomSheet(
          title: 'go_offline'.tr,
          description: 'are_you_sure_to_offline'.tr,
          image: Images.dmOfflineIcon,
          buttonWidget: Row(children: [

            Expanded(child: AppDialogButton(
              label: 'yes_proceed'.tr,
              onTap: () {
                profileController.updateActiveStatus();
              },
            )),
            const SizedBox(width: 12),

            Expanded(child: AppDialogButton(
              label: 'cancel'.tr, kind: AppDialogButtonKind.quiet,
              onTap: () {
                Get.back();
              },
            )),

          ]),
        ),
      );
    } else {
      final LocationPermission permission = await Geolocator.checkPermission();
      if(permission == LocationPermission.denied || permission == LocationPermission.deniedForever || (GetPlatform.isIOS ? false : permission == LocationPermission.whileInUse)) {
        _checkPermission(() => profileController.updateActiveStatus());
      } else {
        await profileController.updateActiveStatus();
      }
    }
  }

  /// "You can't go offline" with the reason and an Okay button.
  static void _note(String description) {
    showCustomBottomSheet(
      child: CustomConfirmationBottomSheet(
        title: 'you_cant_go_offline'.tr,
        description: description,
        buttonWidget: SizedBox(
          width: double.infinity,
          child: AppDialogButton(label: 'okay'.tr, onTap: () => Get.back()),
        ),
      ),
    );
  }

  static void _checkPermission(Function callback) async {
    LocationPermission permission = await Geolocator.requestPermission();
    permission = await Geolocator.checkPermission();

    /// clears old dialogs before a new permission dialog - but never the New Order page, which must stay until it is answered
    while(Get.isDialogOpen == true && !NewRequestDialogWidget.isOpen) {
      Get.back();
    }

    if(permission == LocationPermission.denied) {
      Get.dialog(LocationAccessDialog(onConfirm: () async {
        Get.back();
        final LocationPermission asked = await Geolocator.requestPermission();
        if(asked == LocationPermission.deniedForever) {
          await Geolocator.openAppSettings();
        }
        if(GetPlatform.isAndroid) {
          _checkPermission(callback);
        }
      }));
    } else if(permission == LocationPermission.deniedForever || (GetPlatform.isIOS ? false : permission == LocationPermission.whileInUse)) {
      Get.dialog(LocationAccessDialog(onConfirm: () async {
        Get.back();
        await Geolocator.openAppSettings();
        Future.delayed(const Duration(seconds: 3), () {
          if(GetPlatform.isAndroid) {
            _checkPermission(callback);
          }
        });
      }));
    } else {
      callback();
    }
  }
}
