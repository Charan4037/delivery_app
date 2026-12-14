import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_delivery/features/language/widgets/language_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/profile/helper/online_status_helper.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/notification_status_change_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_hero_card_widget.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_icons.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_level_details_widget.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_online_status_widget.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_section_widget.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/screens/refer_and_earn_screen.dart';
import 'package:sixam_mart_delivery/features/ride_module/add_vehicle/screens/vehicle_details_screen.dart';
import 'package:sixam_mart_delivery/features/ride_module/help_and_support/screens/help_and_support_screen.dart';
import 'package:sixam_mart_delivery/features/ride_module/leaderboard/screens/leaderboard_screen.dart';
import 'package:sixam_mart_delivery/features/ride_module/review/screens/review_screen.dart';
import 'package:sixam_mart_delivery/features/ride_module/ride_order/controllers/ride_controller.dart';
import 'package:sixam_mart_delivery/features/ride_module/safety/screen/safety_policy_screen.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/common/controllers/theme_controller.dart';
import 'package:sixam_mart_delivery/helper/pusher_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/confirmation_dialog_widget.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// The Profile tab, laid out like the Vendor app's menu: a title, the profile card (photo, name, level, online switch, contact),
/// two number tiles, then white cards of rows (settings, account, earnings, legal), a quiet Logout and the app version.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final AppLifecycleListener _listener;

  bool isRideActive = AppConstants.appMode == AppMode.ride;

  /// Widest the content gets (centred on tablets and the web build).
  static const double _maxContentWidth = 760;

  @override
  void initState() {
    super.initState();

    _listener = AppLifecycleListener(
      onStateChange: _onStateChanged,
    );
    Get.find<ProfileController>().getProfile();
    if(isRideActive){
      Get.find<ProfileController>().getProfileLevelInfo();
    }
  }

  void _onStateChanged(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.resumed:
        checkBatteryPermission();
        break;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.hidden:
        break;
      case AppLifecycleState.paused:
        break;
    }
  }

  void checkBatteryPermission() async {
    Future.delayed(const Duration(milliseconds: 400), () async {
      if(await Permission.ignoreBatteryOptimizations.status.isDenied) {
        Get.find<ProfileController>().setBackgroundNotificationActive(false);
      } else {
        Get.find<ProfileController>().setBackgroundNotificationActive(true);
      }
    });
  }

  @override
  dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: t.dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: t.dark ? Brightness.dark : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: t.page,
        body: GetBuilder<ProfileController>(builder: (profileController) {

          var config = Get.find<SplashController>().configModel;

          bool showReferAndEarn = profileController.profileModel != null && profileController.profileModel!.earnings == 1
              && (isRideActive ? (config?.riderReferralData?.referalStatus ?? false) : (config?.dmReferralData?.referalStatus ?? false));

          if(profileController.profileModel == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final bool hasEarnings = profileController.profileModel!.earnings == 1;
          final String levelName = (isRideActive && config?.riderLevelStatus == 1) ? (profileController.levelModel?.data?.currentLevel?.name ?? '') : '';
          final String fullName = '${profileController.profileModel!.fName ?? ''} ${profileController.profileModel!.lName ?? ''}'.trim();

          /// A fixed strip the height of the status bar, so the page never slides underneath the clock / battery icons.
          return Column(children: [
            Container(height: MediaQuery.viewPaddingOf(context).top, width: double.infinity, color: t.page),

            Expanded(child: LayoutBuilder(builder: (context, constraints) {
              final double side = constraints.maxWidth > _maxContentWidth + 32 ? (constraints.maxWidth - _maxContentWidth) / 2 : 16;

              return ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(side, 0, side, 40),
                children: [

                  /// the title
                  SizedBox(
                    height: 56,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text('profile'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 22, letterSpacing: -0.2, color: t.text)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  /// who this is, with the online switch
                  ProfileHeroCardWidget(
                    imageUrl: '${profileController.profileModel!.imageFullUrl}',
                    name: fullName,
                    phone: profileController.profileModel!.phone ?? '',
                    email: profileController.profileModel!.email ?? '',
                    rating: isRideActive ? '${profileController.profileModel!.avgRating}' : '',
                    ratingNote: isRideActive ? '(${'reviews'.tr} ${profileController.profileModel?.ratingCount})' : '',
                    levelName: levelName,
                    onLevelTap: () {
                      Get.find<ProfileController>().getProfileLevelInfo();
                      showCustomBottomSheet(child: const ProfileLevelDetailsWidget());
                    },
                    child: GetBuilder<RideController>(builder: (rideController) {
                      return GetBuilder<OrderController>(builder: (orderController) {
                        bool isRideActive = AppConstants.appMode == AppMode.ride;
                        bool haveRunningRide = rideController.lastRideDetails != null && rideController.lastRideDetails!.isNotEmpty && rideController.lastRideDetails![0].currentStatus != 'completed' && rideController.lastRideDetails![0].currentStatus != 'cancelled';

                        return ProfileOnlineStatusWidget(
                          value: profileController.profileModel!.active == 1,
                          onChanged: (bool isActive) => _onOnlineChanged(profileController, orderController, isRideActive, haveRunningRide, isActive),
                        );
                      });
                    }),
                  ),
                  const SizedBox(height: 14),

                  /// the numbers
                  IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    ProfileCardWidget(title: 'days_since_joining'.tr, data: '${profileController.profileModel!.memberSinceDays}', icon: ProfileIcons.calendar),
                    const SizedBox(width: 12),
                    isRideActive
                        ? ProfileCardWidget(title: 'total_ride'.tr, data: profileController.profileModel!.totalRides.toString(), icon: ProfileIcons.route)
                        : ProfileCardWidget(title: 'order_completed'.tr, data: profileController.profileModel!.orderCount.toString(), icon: ProfileIcons.package),
                  ])),
                  const SizedBox(height: 22),

                  /// how the app behaves
                  ProfileSectionWidget(rows: [

                    ProfileRowWidget(
                      icon: ProfileIcons.moon, title: 'dark_mode'.tr,
                      trailing: ProfileSwitch(value: Get.isDarkMode, onChanged: () => Get.find<ThemeController>().toggleTheme()),
                      onTap: () => Get.find<ThemeController>().toggleTheme(),
                    ),

                    GetBuilder<AuthController>(builder: (authController) {
                      return ProfileRowWidget(
                        icon: ProfileIcons.bell, title: 'system_notification'.tr,
                        trailing: ProfileSwitch(value: authController.notification, onChanged: () => showCustomBottomSheet(child: const NotificationStatusChangeBottomSheet())),
                        onTap: () => showCustomBottomSheet(child: const NotificationStatusChangeBottomSheet()),
                      );
                    }),

                    if(GetPlatform.isAndroid) ProfileRowWidget(
                      icon: ProfileIcons.bellRing, title: 'background_notification'.tr,
                      trailing: ProfileSwitch(value: profileController.backgroundNotification, onChanged: () => showBgNotificationBottomSheet(profileController.backgroundNotification)),
                      onTap: () => showBgNotificationBottomSheet(profileController.backgroundNotification),
                    ),

                    ProfileRowWidget(
                      icon: ProfileIcons.language, title: 'language'.tr,
                      trailing: const ProfileLanguagePill(),
                      onTap: () => _manageLanguageFunctionality(),
                    ),

                  ]),
                  const SizedBox(height: 22),

                  /// the account and the things a delivery man does
                  ProfileSectionWidget(title: 'account_information'.tr, rows: [

                    ProfileRowWidget(
                      icon: ProfileIcons.user, title: 'edit_profile'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.toNamed(RouteHelper.getUpdateProfileRoute()),
                    ),

                    ProfileRowWidget(
                      icon: ProfileIcons.lock, title: 'change_password'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.toNamed(RouteHelper.getResetPasswordRoute('', '', 'password-change')),
                    ),

                    if(profileController.profileModel?.vehicle != null && isRideActive) ProfileRowWidget(
                      icon: ProfileIcons.car, title: 'vehicle_details'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.to(()=> VehicleDetailsScreen()),
                    ),

                    ProfileRowWidget(
                      icon: ProfileIcons.conversations, title: 'conversation'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.toNamed(RouteHelper.getConversationListRoute()),
                    ),

                    if(isRideActive) ProfileRowWidget(
                      icon: ProfileIcons.reviews, title: 'my_reviews'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.to(()=> const ReviewScreen()),
                    ),

                    if(isRideActive) ProfileRowWidget(
                      icon: ProfileIcons.trophy, title: 'leader_board'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.to(()=> const LeaderboardScreen()),
                    ),

                    if(isRideActive) ProfileRowWidget(
                      icon: ProfileIcons.support, title: 'help_and_support'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.to(()=> const HelpAndSupportScreen()),
                    ),

                    if(isRideActive) ProfileRowWidget(
                      icon: ProfileIcons.safety, title: 'safety'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.to(()=> const SafetyPolicyScreen()),
                    ),

                  ]),
                  const SizedBox(height: 22),

                  /// the money
                  ProfileSectionWidget(title: 'earnings'.tr, rows: [

                    if(hasEarnings && AppConstants.appMode == AppMode.delivery && !isRideActive) ProfileRowWidget(
                      icon: ProfileIcons.wallet, title: 'my_earning'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.toNamed(RouteHelper.getMyEarningRoute()),
                    ),

                    if(hasEarnings) ProfileRowWidget(
                      icon: ProfileIcons.reports, title: 'earning_report'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.toNamed(RouteHelper.getEarningReportRoute()),
                    ),

                    if(hasEarnings) ProfileRowWidget(
                      icon: ProfileIcons.disbursement, title: 'my_account'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.toNamed(RouteHelper.getMyAccountRoute()),
                    ),

                    ProfileRowWidget(
                      icon: ProfileIcons.banknote, title: 'withdraw_method'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.toNamed(RouteHelper.getWithdrawMethodRoute()),
                    ),

                    if(config?.disbursementType == 'automated' && profileController.profileModel!.type != 'store_wise' && profileController.profileModel!.earnings != 0)
                      ProfileRowWidget(
                        icon: ProfileIcons.pending, title: 'disbursement'.tr, trailing: const ProfileChevron(),
                        onTap: () => Get.toNamed(RouteHelper.getDisbursementRoute()),
                      ),

                    if(showReferAndEarn) ProfileRowWidget(
                      icon: ProfileIcons.gift, title: 'refer_and_earn'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.to(()=> const ReferAndEarnScreen()),
                    ),

                  ]),
                  const SizedBox(height: 22),

                  /// the rules, and the dangerous one
                  ProfileSectionWidget(rows: [

                    ProfileRowWidget(
                      icon: ProfileIcons.terms, title: 'terms_condition'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.toNamed(RouteHelper.getTermsRoute()),
                    ),

                    ProfileRowWidget(
                      icon: ProfileIcons.privacy, title: 'privacy_policy'.tr, trailing: const ProfileChevron(),
                      onTap: () => Get.toNamed(RouteHelper.getPrivacyRoute()),
                    ),

                    ProfileRowWidget(
                      icon: ProfileIcons.trash, title: 'delete_account'.tr, danger: true, trailing: const ProfileChevron(),
                      onTap: () {
                        Get.dialog(ConfirmationDialogWidget(icon: Images.warning, title: 'are_you_sure_to_delete_account'.tr,
                          description: 'it_will_remove_your_all_information'.tr, isLogOut: true,
                          onYesPressed: () => profileController.deleteDriver()),
                          useSafeArea: false,
                        );
                      },
                    ),

                  ]),
                  const SizedBox(height: 22),

                  ProfileLogoutWidget(onLogout: () {
                    Get.back();
                    Get.dialog(ConfirmationDialogWidget(icon: Images.support, description: 'are_you_sure_to_logout'.tr, isLogOut: true, onYesPressed: () {
                      PusherHelper().pusherDisconnectPusher();
                      Get.find<AuthController>().clearSharedData();
                      Get.find<ProfileController>().stopLocationRecord();
                      Get.offAllNamed(RouteHelper.getSignInRoute());
                    }));
                  }),

                ],
              );
            })),
          ]);
        }),
      ),
    );
  }

  /// What the online switch does is shared with the Home card - see [OnlineStatusHelper].
  Future<void> _onOnlineChanged(ProfileController profileController, OrderController orderController, bool isRideActive, bool haveRunningRide, bool isActive) => OnlineStatusHelper.change(isActive);

  void showBgNotificationBottomSheet(bool allow) {
    final ProfileTokens t = ProfileTokens.of(context);
    const RoundedRectangleBorder shape = RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24)));

    Get.bottomSheet(
      ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
        child: FlowSheet(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + MediaQuery.of(context).padding.bottom),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

              const Center(child: AppDialogIconBubble(icon: Icons.notifications_active_outlined, size: 72, tone: AppDialogTone.info)),
              const SizedBox(height: 16),

              Text(
                '${!allow ? 'allow'.tr : 'disable'.tr} ${AppConstants.appName} ${!allow ? 'to_run_notification_in_background'.tr : 'from_running_notification_in_background'.tr}',
                textAlign: TextAlign.center,
                style: robotoBold.copyWith(fontSize: 18, height: 1.3, color: t.text),
              ),
              const SizedBox(height: 6),

              Text(
                allow ? '(${AppConstants.appName} -> Battery -> Select Optimized or any Recommended)' : 'Or (${AppConstants.appName} ->  Battery -> No restriction)',
                textAlign: TextAlign.center,
                style: robotoMedium.copyWith(fontSize: 12.5, height: 1.4, color: t.brandDark),
              ),
              const SizedBox(height: 18),

              _InfoText(text: "you_will_be_able_to_get_order_notification_even_if_you_are_not_in_the_app".tr),
              _InfoText(text: "${AppConstants.appName} ${!allow ? 'will_run_notification_service_in_the_background_always'.tr : 'will_not_run_notification_service_in_the_background_always'.tr}"),
              _InfoText(text: !allow ? "notification_will_always_send_alert_from_the_background".tr : 'notification_will_not_always_send_alert_from_the_background'.tr),
              const SizedBox(height: 10),

              Row(children: [

                Expanded(child: AppDialogButton(
                  label: 'cancel'.tr, kind: AppDialogButtonKind.quiet,
                  onTap: () => Navigator.pop(context),
                )),
                const SizedBox(width: 12),

                Expanded(child: AppDialogButton(
                  label: 'okay'.tr,
                  onTap: () async {
                    if(await Permission.ignoreBatteryOptimizations.status.isGranted) {
                      openAppSettings();
                    } else {
                      await Permission.ignoreBatteryOptimizations.request();
                    }
                    Get.back();
                  },
                )),

              ]),
            ]),
          ),
        ),
      ),
      isScrollControlled: true, backgroundColor: t.card, shape: shape, clipBehavior: Clip.antiAlias,
    ).then((value) {
      checkBatteryPermission();
    });
  }

  void _manageLanguageFunctionality() {
    Get.find<LocalizationController>().saveCacheLanguage(null);
    Get.find<LocalizationController>().searchSelectedLanguage();

    final ProfileTokens t = ProfileTokens.of(context);

    showModalBottomSheet(
      isScrollControlled: true, useRootNavigator: true, context: Get.context!,
      backgroundColor: t.card,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
          child: const LanguageBottomSheetWidget(),
        );
      },
    ).then((value) => Get.find<LocalizationController>().setLanguage(Get.find<LocalizationController>().getCacheLocaleFromSharedPref()));
  }

}

/// One line of the background-notification sheet: a soft box with a green tick and the sentence.
class _InfoText extends StatelessWidget {
  final String text;
  const _InfoText({required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: t.neutralTileBg, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.cardBorder),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: StrokeIconWidget(ProfileIcons.check, size: 18, color: t.brandDark, strokeWidth: 2.4),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: robotoRegular.copyWith(fontSize: 14, height: 1.4, color: t.textSecondary))),
      ]),
    );
  }
}
