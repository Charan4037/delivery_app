import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/paginated_sliver_list_view_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/controllers/refer_and_earn_controller.dart';
import 'package:sixam_mart_delivery/features/refer_and_earn/widgets/earning_card_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/filter_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The "earning" part of Refer & Earn: a green panel with the total earned from referrals, the history title with the filter
/// button, then one white card per payment. The whole part scrolls (and pulls down to refresh).
class ReferralEarningScreen extends StatelessWidget {
  const ReferralEarningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Expanded(
      child: RefreshIndicator(
        onRefresh: ()async {
          await Get.find<ReferAndEarnController>().getEarningHistoryList(1);
          await Get.find<ProfileController>().getProfile();
        },
        child: GetBuilder<ReferAndEarnController>(builder: (referAndEarnController){
          final bool hasList = referAndEarnController.referralModel?.refrealEarnings != null && !referAndEarnController.isLoading;
          final bool isEmpty = hasList && referAndEarnController.referralModel!.refrealEarnings!.isEmpty;

          return CustomScrollView(
            controller: referAndEarnController.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                  /// the total, on a green panel
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF135B33), Color(0xFF2A9849)]),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x331F7A45), blurRadius: 16, offset: Offset(0, 8))],
                    ),
                    child: Stack(children: [
                      Positioned(top: -40, right: -30, child: Container(height: 130, width: 130, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.08)))),
                      Positioned(bottom: -34, left: -20, child: Container(height: 100, width: 100, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                        child: Row(children: [

                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('your_earning'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: Colors.white.withValues(alpha: 0.88))),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                PriceConverterHelper.convertPrice(Get.find<ProfileController>().profileModel?.referalEarning ?? 0),
                                maxLines: 1, style: robotoBold.copyWith(fontSize: 28, height: 1.15, color: Colors.white),
                              ),
                            ),
                          ])),
                          const SizedBox(width: 12),

                          Container(
                            height: 60, width: 60,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.18), border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5)),
                            child: Center(child: Image.asset(Images.referCoin, height: 34, width: 34)),
                          ),

                        ]),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),

                  /// the history title and the filter button
                  Row(children: [
                    Expanded(child: Text('earning_history'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, height: 1.25, color: t.text))),
                    const SizedBox(width: 10),

                    Semantics(
                      button: true, label: 'filter'.tr,
                      child: InkWell(
                        onTap: () {
                          Get.bottomSheet(FilterBottomSheetWidget(
                            startDate: referAndEarnController.startDate,
                            endDate: referAndEarnController.endDate,
                            type: referAndEarnController.dateRange,
                            onApply: (dateRange, startDate, endDate) {
                              referAndEarnController.setDateRange(dateRange!, startDate: startDate, endDate: endDate);
                              referAndEarnController.getEarningHistoryList(1);
                            },
                            onReset: () {
                              Get.back();
                              referAndEarnController.setDateRange('this_year', startDate: null, endDate: null);
                              referAndEarnController.getEarningHistoryList(1);
                            },
                          ));
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 44, width: 44,
                          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.tileBorder, width: 1.5)),
                          child: Icon(Icons.filter_list_rounded, color: t.brandDark, size: 22),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 12),

                ])),
              ),

              if(hasList && !isEmpty) SliverPadding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + MediaQuery.of(context).padding.bottom),
                sliver: PaginatedSliverListViewWidget(
                  scrollController: referAndEarnController.scrollController,
                  totalSize: referAndEarnController.referralModel!.total,
                  offset: (referAndEarnController.referralModel?.offset != null) ? int.parse(referAndEarnController.referralModel!.offset.toString()) : null,
                  onPaginate: (int? offset) async {
                    await referAndEarnController.getEarningHistoryList(offset!);
                  },
                  itemCount: referAndEarnController.referralModel!.refrealEarnings!.length,
                  itemBuilder: (BuildContext context, int index) {
                    return EarningCartWidget(transaction: referAndEarnController.referralModel!.refrealEarnings![index]);
                  },
                ),
              ),

              if(isEmpty) SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 8, 32, 40),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      height: 84, width: 84,
                      decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                      child: Icon(Icons.receipt_long_rounded, size: 38, color: t.brandDark),
                    ),
                    const SizedBox(height: 16),
                    Text('no_transaction_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 16.5, color: t.text)),
                  ]),
                )),
              ),

              if(!hasList) const SliverFillRemaining(hasScrollBody: false, child: Center(child: CircularProgressIndicator())),

            ],
          );
        }),
      ),
    );
  }
}
