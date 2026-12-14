import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:flutter/material.dart';

/// The top bar of every inner page: white (black in dark mode) with a thin line under it, a bold centred title and a soft back arrow.
class CustomAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool isBackButtonExist;
  final Function? onBackPressed;
  final Widget? actionWidget;
  final TabBar? bottom;
  final String? subtitle;
  const CustomAppBarWidget({super.key, required this.title, this.isBackButtonExist = true, this.onBackPressed, this.actionWidget, this.bottom, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AppBar(
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 18, height: 1.2, color: t.text)),
      centerTitle: true,
      leading: isBackButtonExist ? IconButton(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        color: t.text,
        onPressed: (){
          if(onBackPressed != null){
            onBackPressed!();
          }else if(Get.previousRoute.isNotEmpty){
            Get.back();
          }else{
            Get.offAllNamed(RouteHelper.getInitialRoute());
          }
        } ,
      ) : const SizedBox(),
      backgroundColor: Theme.of(context).cardColor,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black.withValues(alpha: t.dark ? 0.0 : 0.10),
      shape: Border(bottom: BorderSide(color: t.dark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE3E9E5))),
      elevation: 1,
      scrolledUnderElevation: 1,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: actionWidget ?? const SizedBox(),
        ),
      ],
      bottom: bottom ?? (subtitle != null ? PreferredSize(
        preferredSize: const Size.fromHeight(40.0),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8.0, left: 16, right: 16),
          child: Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13.5, color: t.textMuted)),
        ),
      ) : null),
    );
  }

  @override
  Size get preferredSize => Size(1170, GetPlatform.isDesktop ? (bottom != null ? 120 : 70) : (bottom != null ? 100 : 60));
}
