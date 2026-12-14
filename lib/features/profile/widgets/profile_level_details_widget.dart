import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/stroke_icon_widget.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/profile/widgets/profile_icons.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The level sheet: how far the delivery man is towards the next level. A green panel with the overall progress and the points
/// still to earn, the next level's name, then one small card per target (trips, reviews, cancellations, earnings) with its own bar.
/// When the top level is reached it just says so.
class ProfileLevelDetailsWidget extends StatelessWidget {
  const ProfileLevelDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      child: FlowSheet(
        child: GetBuilder<ProfileController>(builder: (profileController) {
          final data = profileController.levelModel?.data;
          final current = data?.currentLevel;
          final done = data?.completedCurrentLevelTarget;

          if(data?.isCompleted ?? false) {
            return Padding(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 32 + MediaQuery.of(context).padding.bottom),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  height: 76, width: 76,
                  decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                  child: Center(child: StrokeIconWidget(ProfileIcons.award, size: 36, color: t.brandDark, strokeWidth: 1.8)),
                ),
                const SizedBox(height: 16),
                Text('you_reached_the_maximum_level'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 18, height: 1.3, color: t.text)),
              ]),
            );
          }

          final double earnedPoints = _calculateTotalTargetPoint(
            done?.rideCompletePoint ?? 0, done?.earningAmountPoint ?? 0, done?.cancellationRatePoint ?? 0, done?.reviewGivenPoint ?? 0,
          );
          final double targetPoints = _calculateTotalTargetPoint(
            current?.targetedRidePoint ?? 0, current?.targetedAmountPoint ?? 0, current?.targetedCancelPoint ?? 0, current?.targetedReviewPoint ?? 0,
          );
          final double progress = _calculateProgressValue(
            _calculateTotalTargetPoint(
              done?.rideCompletePoint ?? 1, done?.earningAmountPoint ?? 1, done?.cancellationRatePoint ?? 1, done?.reviewGivenPoint ?? 1,
            ),
            _calculateTotalTargetPoint(
              current?.targetedRidePoint ?? 1, current?.targetedAmountPoint ?? 1, current?.targetedCancelPoint ?? 1, current?.targetedReviewPoint ?? 1,
            ),
          );

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 20 + MediaQuery.of(context).padding.bottom),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

              /// the overall progress, on a green panel
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF135B33), Color(0xFF2A9849)]),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Stack(children: [
                  Positioned(top: -40, right: -30, child: Container(height: 120, width: 120, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.08)))),
                  Positioned(bottom: -34, left: -20, child: Container(height: 90, width: 90, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                      Row(children: [
                        Expanded(child: Text('upgrade_to_next_level'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: Colors.white))),
                        const SizedBox(width: 10),
                        Container(
                          height: 38, width: 38,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.18), border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.3)),
                          child: const Center(child: StrokeIconWidget(ProfileIcons.award, size: 20, color: Colors.white, strokeWidth: 2)),
                        ),
                      ]),
                      const SizedBox(height: 14),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress, minHeight: 10,
                          color: Colors.white, backgroundColor: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      const SizedBox(height: 10),

                      Text.rich(
                        TextSpan(children: [
                          TextSpan(text: 'earn_more'.tr, style: robotoRegular.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                          TextSpan(text: ' ${earnedPoints.toInt()}/${targetPoints.toInt()} ', style: robotoBold.copyWith(color: Colors.white)),
                          TextSpan(text: 'point_for_next_level'.tr, style: robotoRegular.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                        ]),
                        style: const TextStyle(fontSize: 13.5, height: 1.4),
                      ),

                    ]),
                  ),
                ]),
              ),

              if(data?.nextLevel != null) ...[
                const SizedBox(height: 14),
                Center(child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: 'your_next_level_is'.tr, style: robotoRegular.copyWith(color: t.textMuted)),
                    const TextSpan(text: ' '),
                    TextSpan(text: data?.nextLevel?.name, style: robotoBold.copyWith(color: t.text)),
                  ]),
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 14.5, height: 1.35),
                )),
              ],
              const SizedBox(height: 14),

              /// one card per target
              if((current?.targetedRide?.toInt() ?? 0) > 0) _TargetCard(
                icon: ProfileIcons.route, title: 'trips_completed'.tr,
                value: '${done?.rideComplete?.toInt()}/${current?.targetedRide?.toInt()}',
                points: '${done?.rideCompletePoint?.toInt()} ${'points'.tr}',
                progress: _calculateProgressValue(done?.rideComplete ?? 0, current?.targetedRide ?? 0),
              ),

              if((current?.targetedReview?.toInt() ?? 0) > 0) _TargetCard(
                icon: ProfileIcons.reviews, title: 'review_given'.tr,
                value: '${done?.reviewGiven?.toInt()}/${current?.targetedReview?.toInt()}',
                points: '${done?.reviewGivenPoint?.toInt()} ${'points'.tr}',
                progress: _calculateProgressValue(done?.reviewGiven ?? 0, current?.targetedReview ?? 0),
              ),

              if((current?.targetedCancel?.toInt() ?? 0) > 0) _TargetCard(
                icon: ProfileIcons.target, title: 'maximum_cancellation_rate'.tr,
                value: '${done?.cancellationRate?.toInt()}/${current?.targetedCancel?.toInt()}',
                points: '${done?.cancellationRatePoint?.toInt()} ${'points'.tr}',
                progress: _calculateProgressValue(
                  current?.targetedCancel ?? 0,
                  (done?.cancellationRate ?? 0) == 0 ? 1 : done?.cancellationRate ?? 1,
                ),
              ),

              if((current?.targetedAmount?.toInt() ?? 0) > 0) _TargetCard(
                icon: ProfileIcons.wallet, title: 'minimum_earned'.tr,
                value: '${PriceConverterHelper.convertPrice(done?.earningAmount ?? 0)} of ${PriceConverterHelper.convertPrice(current?.targetedAmount ?? 0)}',
                points: '${done?.earningAmountPoint?.toInt()} ${'points'.tr}',
                progress: _calculateProgressValue(done?.earningAmount ?? 0, current?.targetedAmount ?? 0),
              ),

            ]),
          );
        }),
      ),
    );
  }

  double _calculateTotalTargetPoint(
      double targetedRidePoint,double targetedAmountPoint,
      double targetedCancelPoint, double targetedReviewPoint){
    return targetedRidePoint + targetedAmountPoint + targetedCancelPoint + targetedReviewPoint;
  }

  double _calculateProgressValue(double completeValue, double targetValue){
    if(targetValue <= 0) {return 0;}
    return ((1 / targetValue) * completeValue).clamp(0, 1);
  }
}

/// One target of the level: a small green icon, its name, the figure (for example 12/40), and under them the points earned with a
/// thin progress bar.
class _TargetCard extends StatelessWidget {
  final String icon;
  final String title;
  final String value;
  final String points;
  final double progress;
  const _TargetCard({required this.icon, required this.title, required this.value, required this.points, required this.progress});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: t.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Row(children: [
          Container(
            height: 34, width: 34,
            decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(11), border: Border.all(color: t.tileBorder)),
            child: Center(child: StrokeIconWidget(icon, size: 18, color: t.brandDark, strokeWidth: 2.1)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14.5, height: 1.25, color: t.text))),
        ]),
        const SizedBox(height: 12),

        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Flexible(child: Text(points, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13, color: t.brandDark))),
          const SizedBox(width: 12),
          Expanded(child: Text(value, maxLines: 2, textAlign: TextAlign.end, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14, color: t.text))),
        ]),
        const SizedBox(height: 8),

        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: progress, minHeight: 7, color: t.brand, backgroundColor: t.tileBg),
        ),

      ]),
    );
  }
}
