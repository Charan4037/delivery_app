import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart_delivery/common/widgets/title_widget.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Earnings": a green gradient panel (faint circles in the corners) with the balance on top and, in a frosted strip under it,
/// today / this week / this month. Amounts shrink to fit instead of overflowing.
class HomeEarningWidget extends StatelessWidget {
  final ProfileController profileController;
  const HomeEarningWidget({super.key, required this.profileController});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        TitleWidget(title: 'earnings'.tr),
        const SizedBox(height: Dimensions.paddingSizeSmall + 2),

        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF135B33), Color(0xFF2A9849)]),
            boxShadow: const [BoxShadow(color: Color(0x2E135B33), blurRadius: 14, offset: Offset(0, 6))],
          ),
          child: Stack(children: [

            // Two faint circles for depth.
            Positioned(top: -34, right: -26, child: const _Circle(size: 130, alpha: 0.08)),
            Positioned(bottom: -48, left: -30, child: const _Circle(size: 150, alpha: 0.06)),

            Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault + 1),
              child: Column(children: [

                Row(children: [
                  Container(
                    height: 52, width: 52,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withValues(alpha: 0.28))),
                    child: const Icon(Icons.account_balance_wallet_rounded, size: 26, color: Colors.white),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeDefault),

                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        'balance'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: robotoMedium.copyWith(fontSize: 13, color: Colors.white.withValues(alpha: 0.85)),
                      ),
                      const SizedBox(height: 2),

                      profileController.profileModel != null ? SizedBox(
                        width: double.infinity,
                        child: FittedBox(
                          fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            PriceConverterHelper.convertPrice(profileController.profileModel!.balance),
                            maxLines: 1, textDirection: TextDirection.ltr,
                            style: robotoBold.copyWith(fontSize: 32, height: 1.15, color: Colors.white),
                          ),
                        ),
                      ) : Shimmer(
                        duration: const Duration(seconds: 2), color: Colors.white,
                        child: Container(height: 30, width: 90, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(8))),
                      ),
                    ]),
                  ),
                ]),
                const SizedBox(height: Dimensions.paddingSizeDefault),

                // The three periods as three soft tiles.
                // on narrow screens the little icon makes way so the full label fits at one size
                LayoutBuilder(builder: (context, c) {
                  final bool showIcon = (c.maxWidth - 16) / 3 >= 96;
                  return IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _EarningWidget(icon: Icons.today_rounded, title: 'today'.tr, amount: profileController.profileModel?.todaysEarning, showIcon: showIcon),
                    const SizedBox(width: 8),
                    _EarningWidget(icon: Icons.date_range_rounded, title: 'this_week'.tr, amount: profileController.profileModel?.thisWeekEarning, showIcon: showIcon),
                    const SizedBox(width: 8),
                    _EarningWidget(icon: Icons.calendar_month_rounded, title: 'this_month'.tr, amount: profileController.profileModel?.thisMonthEarning, showIcon: showIcon),
                  ]),
                  );
                }),

              ]),
            ),

          ]),
        ),
      ]),
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final double alpha;
  const _Circle({required this.size, required this.alpha});

  @override
  Widget build(BuildContext context) {
    return Container(height: size, width: size, decoration: BoxDecoration(color: Colors.white.withValues(alpha: alpha), shape: BoxShape.circle));
  }
}

class _EarningWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final double? amount;
  final bool showIcon;
  const _EarningWidget({required this.icon, required this.title, required this.amount, required this.showIcon});

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [

        Row(children: [
          if (showIcon) ...[
            Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.85)),
            const SizedBox(width: 5),
          ],
          Expanded(child: showIcon
            ? Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12, color: Colors.white.withValues(alpha: 0.85)))
            // narrow screens: no icon, the label may use two lines, and every tile keeps the same label height so the amounts line up
            : SizedBox(height: 30, child: Align(alignment: AlignmentDirectional.centerStart, child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12, height: 1.2, color: Colors.white.withValues(alpha: 0.85)))))),
        ]),
        const SizedBox(height: 7),

        amount != null ? SizedBox(
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
            child: Text(
              PriceConverterHelper.convertPrice(amount),
              maxLines: 1, textDirection: TextDirection.ltr,
              style: robotoBold.copyWith(fontSize: 16, color: Colors.white),
            ),
          ),
        ) : Shimmer(
          duration: const Duration(seconds: 2), color: Colors.white,
          child: Container(height: 18, width: 44, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(6))),
        ),

      ]),
    ));
  }
}
