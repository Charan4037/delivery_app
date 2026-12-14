import 'package:permission_handler/permission_handler.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/features/dashboard/screens/dashboard_screen.dart';
import 'package:sixam_mart_delivery/features/home/widgets/active_order_widget.dart';
import 'package:sixam_mart_delivery/features/home/widgets/active_ride_widget.dart';
import 'package:sixam_mart_delivery/features/home/widgets/cash_in_hand_card_widget.dart';
import 'package:sixam_mart_delivery/features/home/widgets/home_app_bar_widget.dart';
import 'package:sixam_mart_delivery/features/home/widgets/home_earning_widget.dart';
import 'package:sixam_mart_delivery/features/home/widgets/online_status_card_widget.dart';
import 'package:sixam_mart_delivery/features/home/widgets/order_count_widget.dart';
import 'package:sixam_mart_delivery/features/home/widgets/permission_warning_widget.dart';
import 'package:sixam_mart_delivery/features/home/widgets/referal_card_widget.dart';
import 'package:sixam_mart_delivery/features/home/widgets/ride_activity_view.dart';
import 'package:sixam_mart_delivery/features/home/widgets/ride_floating_button_widget.dart';
import 'package:sixam_mart_delivery/features/home/widgets/ride_order_count_widget.dart';
import 'package:sixam_mart_delivery/features/home/widgets/vehicle_add_widget.dart';
import 'package:sixam_mart_delivery/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/ride_module/ride_order/controllers/ride_controller.dart';
import 'package:sixam_mart_delivery/features/ride_module/trip/controllers/trip_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onNavigateToOrders});
  final Function()? onNavigateToOrders;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  late final AppLifecycleListener _listener;
  bool _isNotificationPermissionGranted = true;
  bool _isBatteryOptimizationGranted = true;
  bool isRideActive = AppConstants.appMode == AppMode.ride;

  @override
  void initState() {
    super.initState();

    _checkSystemNotification();

    _listener = AppLifecycleListener(
      onStateChange: _onStateChanged,
    );

    _loadData();

    Future.delayed(const Duration(milliseconds: 200), () {
      checkPermission();
    });
  }

  Future<void> _loadData() async {

    Get.find<OrderController>().getIgnoreList();
    Get.find<OrderController>().removeFromIgnoreList();

    if(isRideActive){
      Get.find<RideController>().getLastRideDetail();
      Get.find<TripController>().getDailyLog();
      Get.find<TripController>().rideCancellationReasonList();
      Get.find<RideController>().ongoingTripList();
      Get.find<ProfileController>().getProfileLevelInfo();
      await Get.find<TripController>().getTripList(1);
    }else{
      await Get.find<OrderController>().getRunningOrders(1, willUpdate: false);
    }
    await Get.find<ProfileController>().getProfile();
    await Get.find<NotificationController>().getNotificationList();
  }

  Future<void> _checkSystemNotification() async {
    if(await Permission.notification.status.isDenied || await Permission.notification.status.isPermanentlyDenied) {
      await Get.find<AuthController>().setNotificationActive(false);
    }
  }

  // Listen to the app lifecycle state changes
  void _onStateChanged(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.resumed:
        checkPermission();
        break;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.hidden:
        break;
      case AppLifecycleState.paused:
        break;
    }
  }

  Future<void> checkPermission() async {
    var notificationStatus = await Permission.notification.status;
    var batteryStatus = await Permission.ignoreBatteryOptimizations.status;

    if(notificationStatus.isDenied || notificationStatus.isPermanentlyDenied) {
      setState(() {
        _isNotificationPermissionGranted = false;
        _isBatteryOptimizationGranted = true;
      });

      await Get.find<AuthController>().setNotificationActive(!notificationStatus.isDenied);

    } else if(batteryStatus.isDenied) {
      setState(() {
        _isBatteryOptimizationGranted = false;
        _isNotificationPermissionGranted = true;
      });
    } else {
      setState(() {
        _isNotificationPermissionGranted = true;
        _isBatteryOptimizationGranted = true;
      });
      Get.find<ProfileController>().setBackgroundNotificationActive(true);
    }

    if(batteryStatus.isDenied) {
      Get.find<ProfileController>().setBackgroundNotificationActive(false);
    }
  }

  Future<void> requestNotificationPermission() async {
    if (await Permission.notification.request().isGranted) {
      checkPermission();
      return;
    } else {
      await openAppSettings();
    }

    checkPermission();
  }

  void requestBatteryOptimization() async {
    var status = await Permission.ignoreBatteryOptimizations.status;

    if (status.isGranted) {
      return;
    } else if(status.isDenied) {
      await Permission.ignoreBatteryOptimizations.request();
    } else {
      openAppSettings();
    }

    checkPermission();
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  /// Widest the Home content gets. On phones the screen is narrower than this so nothing changes; on tablets and the web the
  /// column stays centred and readable instead of stretching edge to edge.
  static const double _maxContentWidth = 760;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(builder: (profileController){

      bool isRideActive = AppConstants.appMode == AppMode.ride;

      return Scaffold(
        appBar: const HomeAppBarWidget(),

        body: RefreshIndicator(
          color: Theme.of(context).primaryColor,
          onRefresh: () async {
            return await _loadData();
          },
          child: Stack(children: [

            LayoutBuilder(builder: (context, constraints) {

              // Side gutter: 15 on phones, grows on wide screens so the content stays centred.
              final double sidePadding = constraints.maxWidth > _maxContentWidth + 2 * Dimensions.paddingSizeDefault
                  ? (constraints.maxWidth - _maxContentWidth) / 2 : Dimensions.paddingSizeDefault;

              var config = Get.find<SplashController>().configModel;

              bool showReferAndEarn = profileController.profileModel != null && profileController.profileModel!.earnings == 1
                  && (isRideActive ? (config?.riderReferralData?.referalStatus ?? false) : (config?.dmReferralData?.referalStatus ?? false));

              bool addNewVehicle = profileController.profileModel?.vehicle == null || profileController.profileModel?.vehicle?.vehicleRequestStatus == "pending";

              bool showEarningWidget = profileController.profileModel != null && profileController.profileModel!.earnings == 1;

              bool showCashInHandCard = profileController.profileModel != null && profileController.profileModel!.cashInHands! > 0;

              return SingleChildScrollView(
                // Always scrollable so pull-to-refresh also works when the content is short.
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(sidePadding, Dimensions.paddingSizeSmall, sidePadding, Dimensions.paddingSizeExtraLarge),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                  if(!_isNotificationPermissionGranted)
                    PermissionWarningWidget(isBatteryPermission: false, onTap: requestNotificationPermission, closeOnTap: () {
                      setState(() {
                        _isNotificationPermissionGranted = true;
                      });
                    }),

                  if(!_isBatteryOptimizationGranted)
                    PermissionWarningWidget(isBatteryPermission: true, onTap: requestBatteryOptimization, closeOnTap: () {
                      setState(() {
                        _isBatteryOptimizationGranted = true;
                      });
                    }),

                  /// start / stop work without opening Profile
                  const OnlineStatusCardWidget(),

                  if(isRideActive)...[
                    addNewVehicle
                        ? VehicleAddWidget(vehicle: profileController.profileModel?.vehicle)
                        : const ActiveRideWidget(),
                  ] else...[
                    ActiveOrderWidget(onNavigateToOrders: ()=> Get.offAll(DashboardScreen(pageIndex: 2)))
                  ],

                  if(showEarningWidget) HomeEarningWidget(profileController: profileController,),

                  isRideActive
                      ? RideOrderCountWidget(profileController: profileController)
                      : OrderCountWidget(profileController: profileController),

                  isRideActive ? const RideActivityView() : const SizedBox(),

                  if(showCashInHandCard) CashInHandCardWidget(profileController: profileController),

                  if(showReferAndEarn) const ReferralCardWidget(),

                ]),
              );
            }),

            if(isRideActive) const RideMapNavigationWidget(),
          ]),
        ),
      );
    });
  }

}
