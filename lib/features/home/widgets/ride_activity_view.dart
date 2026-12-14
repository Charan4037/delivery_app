import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Ride activity": a white card with the time spent active, riding, idle and offline, as four small tiles in two columns.
/// Each tile has a coloured dot and a coloured value on a soft grey-green fill.
class RideActivityView extends StatelessWidget {
  const RideActivityView({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<ProfileController>(
      builder: (profileController) {
        int activeSec = 0, offlineSec = 0, drivingSec = 0, idleSec = 0;
        if(profileController.profileModel != null && profileController.profileModel!.timeTrack != null){
          activeSec = profileController.profileModel!.timeTrack!.totalOnline!.floor();
          drivingSec = profileController.profileModel!.timeTrack!.totalDriving!.floor();
          idleSec = profileController.profileModel!.timeTrack!.totalIdle!.floor();
          offlineSec = profileController.profileModel!.timeTrack!.totalOffline!.floor();
        }

        // The same four colours as before, a little lighter in the dark theme so they stay readable.
        final bool dark = t.dark;
        List<ActivityModel> activityList = [
          ActivityModel(title: 'active'.tr, value: activeSec, color: dark ? const Color(0xFF54B46B) : const Color(0xFF1F9D55)),
          ActivityModel(title: 'on_riding'.tr, value: drivingSec, color: dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9)),
          ActivityModel(title: 'idle_time'.tr, value: idleSec, color: dark ? const Color(0xFFF5C451) : const Color(0xFFD9822B)),
          ActivityModel(title: 'offline'.tr, value: offlineSec, color: t.danger),
        ];

        return Padding(
          padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
          child: FlowCard(
            radius: 22,
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

              FlowSectionTitle(text: 'ride_activity'.tr),

              for(int row = 0; row < activityList.length; row += 2) ...[
                if(row > 0) const SizedBox(height: Dimensions.paddingSizeSmall),
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: _ActivityTile(model: activityList[row], text: formatMinutes(activityList[row].value))),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Expanded(child: row + 1 < activityList.length
                        ? _ActivityTile(model: activityList[row + 1], text: formatMinutes(activityList[row + 1].value))
                        : const SizedBox()),
                  ]),
                ),
              ],

            ]),
          ),
        );
      }
    );
  }

  String formatMinutes(int minutes) {
    if (minutes < 60) {
      return '$minutes ${'min'.tr}';
    } else {
      double hours = minutes / 60;
      return '${hours.toStringAsFixed(hours % 1 == 0 ? 0 : 1)} ${'hour'.tr}';
    }
  }
}

class _ActivityTile extends StatelessWidget {
  final ActivityModel model;
  final String text;
  const _ActivityTile({required this.model, required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall + 2, vertical: Dimensions.paddingSizeSmall + 2),
      decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(14)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [

        Row(children: [
          Container(height: 8, width: 8, decoration: BoxDecoration(color: model.color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Expanded(child: Text(model.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted))),
        ]),
        const SizedBox(height: 6),

        SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
            child: Text(text, maxLines: 1, style: robotoBold.copyWith(fontSize: 17, color: model.color)),
          ),
        ),

      ]),
    );
  }
}

class ActivityModel {
  final String title;
  final int value;
  final Color color;
  ActivityModel({required this.title, required this.value, required this.color});
}
