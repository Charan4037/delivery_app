import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/dashboard/screens/dashboard_screen.dart';
import 'package:sixam_mart_delivery/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The Home header: a pale green wash that fades into the page, the app mark with a greeting and the delivery man's own name on
/// the left, and on the right the notification bell (with the number of unread ones) and his profile photo with a dot that is
/// green while he is online and grey while he is offline.
class HomeAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBarWidget({super.key});

  static const double _height = 64;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ProfileTokens t = ProfileTokens.of(context);
    final bool isDark = t.dark;

    return AppBar(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: _height,
      titleSpacing: Dimensions.paddingSizeDefault,
      automaticallyImplyLeading: false,
      // A transparent bar makes Flutter draw the status bar icons in white, which vanish on the pale wash: set them by theme.
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      // Pale green at the top (also behind the status bar) that melts into the page colour.
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [isDark ? theme.primaryColor.withValues(alpha: 0.14) : const Color(0xFFE8F6EF), theme.scaffoldBackgroundColor],
          ),
        ),
      ),
      title: Row(children: [

        Image.asset(Images.logoIcon, height: 40, width: 40, filterQuality: FilterQuality.medium),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        // Greeting and name; both shrink or cut with dots on a narrow phone.
        Expanded(
          child: GetBuilder<ProfileController>(builder: (profileController) {
            final String name = '${profileController.profileModel?.fName ?? ''} ${profileController.profileModel?.lName ?? ''}'.trim();

            return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text('welcome_back'.tr, maxLines: 1, style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted)),
              ),
              Text(
                name.isNotEmpty ? name : AppConstants.appName,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: 19, height: 1.2, color: t.text),
              ),
            ]);
          }),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        // The bell, with the number of notifications not yet seen.
        GetBuilder<NotificationController>(builder: (notificationController) {
          int unread = 0;
          if(notificationController.hasNotification) {
            unread = (notificationController.notificationList?.length ?? 0) - (notificationController.getSeenNotificationCount() ?? 0);
            if(unread < 1) {
              unread = 1;
            }
          }

          return Semantics(
            button: true, label: 'notification'.tr,
            child: InkWell(
              onTap: () => Get.toNamed(RouteHelper.getNotificationRoute()),
              customBorder: const CircleBorder(),
              child: Stack(clipBehavior: Clip.none, children: [
                Container(
                  height: 38, width: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.cardColor, shape: BoxShape.circle,
                    border: isDark ? Border.all(color: t.cardBorder) : null,
                    boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 3))],
                  ),
                  child: Icon(Icons.notifications_rounded, size: 22, color: t.text),
                ),

                if(unread > 0)
                  Positioned(
                    top: -4, right: -4,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5484D),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: theme.cardColor, width: 1.5),
                      ),
                      child: Text(
                        unread > 99 ? '99+' : '$unread', maxLines: 1,
                        style: robotoBold.copyWith(fontSize: 9, color: Colors.white, height: 1.1),
                      ),
                    ),
                  ),
              ]),
            ),
          );
        }),
        const SizedBox(width: Dimensions.paddingSizeSmall + 2),

        // His photo, with the online / offline dot; opens the Profile tab.
        GetBuilder<ProfileController>(builder: (profileController) {
          final String image = profileController.profileModel?.imageFullUrl ?? '';
          final bool online = profileController.profileModel?.active == 1;

          return Semantics(
            button: true, label: 'profile'.tr,
            child: InkWell(
              onTap: () => Get.offAll(() => const DashboardScreen(pageIndex: 3)),
              customBorder: const CircleBorder(),
              child: Stack(clipBehavior: Clip.none, children: [
                Container(
                  height: 38, width: 38,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle, color: theme.cardColor,
                    border: isDark ? Border.all(color: t.cardBorder) : null,
                    boxShadow: isDark ? null : [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 3))],
                  ),
                  child: ClipOval(
                    child: image.isNotEmpty
                        ? CustomImageWidget(image: image, height: 34, width: 34, fit: BoxFit.cover)
                        // No photo yet: a person icon on a soft green disc.
                        : Container(
                            height: 34, width: 34,
                            color: t.tileBg,
                            alignment: Alignment.center,
                            child: Icon(Icons.person_rounded, size: 22, color: t.brandDark),
                          ),
                  ),
                ),
                Positioned(
                  bottom: 0, right: 0,
                  child: Container(
                    height: 11, width: 11,
                    decoration: BoxDecoration(
                      color: online ? t.statusOpenDot : t.statusClosedDot, shape: BoxShape.circle,
                      border: Border.all(color: theme.cardColor, width: 1.8),
                    ),
                  ),
                ),
              ]),
            ),
          );
        }),

      ]),
    );
  }
}
