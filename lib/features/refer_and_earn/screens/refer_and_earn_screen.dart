import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/controllers/refer_and_earn_controller.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/widgets/referral_details.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/widgets/referral_earning.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// Refer & Earn: a two-part switch at the top (how it works / my earnings) and the chosen part under it.
class ReferAndEarnScreen extends StatefulWidget {
  const ReferAndEarnScreen({super.key});

  @override
  State<ReferAndEarnScreen> createState() => _ReferAndEarnScreenState();
}

class _ReferAndEarnScreenState extends State<ReferAndEarnScreen> {
    List<String> types = [
      'referral_details',
      'earning',
    ];
    int selectedIndex = 0;

    @override
  void initState() {
    super.initState();
    Get.find<ReferAndEarnController>().getEarningHistoryList(1);
    Get.find<ReferAndEarnController>().setDateRange('this_year');
    Get.find<ProfileController>().getProfile();
    Get.find<ReferAndEarnController>().setReferralTypeIndex(0);
  }

    @override
    Widget build(BuildContext context) {
      final ProfileTokens t = ProfileTokens.of(context);

      return Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(title: 'refer_and_earn'.tr),
        body: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(children: [

            /// the switch: a soft track with the chosen part as a solid green chip
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: t.segmentTrack, borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  for(int index = 0; index < types.length; index++) Expanded(child: InkWell(
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                      });
                    },
                    borderRadius: BorderRadius.circular(11),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selectedIndex == index ? t.brand : Colors.transparent,
                        borderRadius: BorderRadius.circular(11),
                        boxShadow: selectedIndex == index ? t.segmentChipShadow : null,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          types[index].tr, maxLines: 1,
                          style: (selectedIndex == index ? robotoBold : robotoMedium).copyWith(
                            fontSize: 14, color: selectedIndex == index ? Colors.white : t.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  )),
                ]),
              ),
            ),

            selectedIndex == 0 ? const ReferralDetails(status: false) : const ReferralEarningScreen(),
          ]),
        )),
      );
    }

}
