import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';

class DmRegistrationSuccessScreen extends StatelessWidget {
  const DmRegistrationSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    bool isRideActive = AppConstants.appMode == AppMode.ride;

    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(
        title: isRideActive ? "rider_registration".tr : 'delivery_man_registration'.tr,
        isBackButtonExist: false,
      ),

      body: SafeArea(child: Column(children: [

        /// both steps are done, so both segments are green
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          decoration: BoxDecoration(color: t.card, border: Border(bottom: BorderSide(color: t.cardBorder))),
          child: Row(children: List.generate(2, (int index) {
            return Expanded(child: Container(
              height: 6,
              margin: EdgeInsets.only(right: index == 1 ? 0 : 6),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: t.brand),
            ));
          })),
        ),

        Expanded(child: Center(child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: FlowCard(
              radius: 24,
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 22),
              child: Column(mainAxisSize: MainAxisSize.min, children: [

                /// a green disc with a white tick
                Container(
                  height: 84, width: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2A9849), Color(0xFF176B3A)]),
                    boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x401F7A45), blurRadius: 18, offset: Offset(0, 8))],
                  ),
                  child: const Icon(Icons.check_rounded, size: 46, color: Colors.white),
                ),
                const SizedBox(height: 22),

                Text(
                  'registration_successful'.tr,
                  style: robotoBold.copyWith(fontSize: 20, height: 1.3, color: t.text),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),

                Text(
                  'registration_successful_message'.tr,
                  style: robotoRegular.copyWith(fontSize: 14, height: 1.5, color: t.textMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),

                CustomButtonWidget(
                  buttonText: 'back_to_login_page'.tr,
                  onPressed: () {
                    Get.offAllNamed(RouteHelper.getSignInRoute());
                  },
                ),

              ]),
            ),
          ),
        ))),

      ])),

    );
  }
}
