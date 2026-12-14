import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/account/point_filter_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/reports/loyalty_view_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/reports/order_view_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/reports/refer_view_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

class MyEarningScreen extends StatefulWidget {
  const MyEarningScreen({super.key});

  @override
  State<MyEarningScreen> createState() => _MyEarningScreenState();
}

class _MyEarningScreenState extends State<MyEarningScreen> {

  final ScrollController scrollController = ScrollController();
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();

    Get.find<MyAccountController>().resetEarningFilter(isUpdate: false);
    Get.find<MyAccountController>().setOffset(1);
    Get.find<MyAccountController>().setEarningType('all_types_earning');
    _getFilteredEarnings();

    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent
          && Get.find<MyAccountController>().earningList != null
          && !Get.find<MyAccountController>().isLoading) {
        int pageSize = (Get.find<MyAccountController>().pageSize! / 10).ceil();
        if (Get.find<MyAccountController>().offset < pageSize) {
          Get.find<MyAccountController>().setOffset(Get.find<MyAccountController>().offset+1);
          debugPrint('end of the page');
          Get.find<MyAccountController>().showBottomLoader();
          _getFilteredEarnings();
        }
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
    Get.find<MyAccountController>().resetEarningFilter();
    Get.find<MyAccountController>().setOffset(1);
    Get.find<MyAccountController>().setEarningType('all_types_earning');
    _getFilteredEarnings();
  }

  void _getFilteredEarnings({bool fromFilter = false}) {
    final MyAccountController controller = Get.find<MyAccountController>();
    final bool isCustom = controller.selectedDateType == 'custom';
    final String? startDate = isCustom ? controller.from : null;
    final String? endDate = isCustom ? controller.to : null;

    if (_selectedTabIndex == 0) {
      controller.getEarningReport(
        offset: controller.offset.toString(),
        startDate: startDate, endDate: endDate,
        type: controller.selectedEarningType,
        dateRange: controller.selectedDateType,
        fromFilter: fromFilter,
      );
    } else if (_selectedTabIndex == 1) {
      controller.getReferralReport(
        offset: controller.offset.toString(),
        startDate: startDate, endDate: endDate,
        type: controller.selectedEarningType,
        fromFilter: fromFilter,
        dateRange: controller.selectedDateType,
      );
    } else {
      controller.getLoyaltyReport(
        offset: controller.offset.toString(),
        startDate: startDate, endDate: endDate,
        type: controller.selectedEarningType,
        fromFilter: fromFilter,
        dateRange: controller.selectedDateType,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<MyAccountController>(builder: (myAccountController) {
      return Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(
          title: 'my_earning'.tr,
          actionWidget: Row(children: [

            /// download the invoice
            WalletBarButton(
              icon: Icons.download_rounded,
              loading: myAccountController.downloadLoading ?? false,
              onTap: () {
                myAccountController.downloadEarningInvoice(
                  dmId: Get.find<ProfileController>().profileModel!.id!,
                  earningType: _selectedTabIndex == 0 ? null : _selectedTabIndex == 1 ? 'referral_earning' : 'loyalty_earning',
                );
              },
            ),
            const SizedBox(width: 10),

            /// filter (a red dot shows while a filter is on)
            WalletBarButton(
              icon: Icons.tune_rounded,
              dot: myAccountController.isFiltered,
              onTap: () {
                showCustomBottomSheet(child: PointFilterBottomSheetWidget(
                  showTransactionType: false,
                  startDate: myAccountController.from,
                  endDate: myAccountController.to,
                  type: myAccountController.selectedDateType,
                  onApply: (dateRange, startDate, endDate) async {
                    if(startDate != null && endDate != null) {
                      await myAccountController.setDateRange(from: startDate, to: endDate);
                    }
                    if(dateRange != null) {
                      myAccountController.setDateType(dateRange);
                      myAccountController.setOffset(1);
                      _getFilteredEarnings(fromFilter: true);
                    }
                  },
                  onReset: () {
                    myAccountController.resetEarningFilter();
                    myAccountController.setOffset(1);
                    _getFilteredEarnings();
                  },
                ));
              },
            ),
            SizedBox(width: Get.find<LocalizationController>().isLtr ? 0 : 10),
          ]),
        ),

        body: GetBuilder<MyAccountController>(builder: (myAccountController) {
          double totalEarning = (myAccountController.earningReportModel?.totalDeliveryCharge ?? 0) + (myAccountController.earningReportModel?.totalDmTips ?? 0) + (myAccountController.earningReportModel?.totalReferal ?? 0) + (myAccountController.earningReportModel?.totalLoyaltyPointEarning ?? 0);

          return WalletPageWidth(
            maxWidth: 600,
            child: CustomScrollView(
              controller: scrollController,
              slivers: [

                /// the total, and where it comes from
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                    WalletHeroCard(label: 'total_earning'.tr, amount: totalEarning, icon: Icons.trending_up_rounded),
                    const SizedBox(height: 14),

                    WalletTilePair(
                      left: WalletStatTile(label: 'delivery_fee_earned'.tr, value: myAccountController.earningReportModel?.totalDeliveryCharge ?? 0, icon: Icons.local_shipping_outlined, tone: WalletTone.green),
                      right: WalletStatTile(label: 'delivery_tips_earned'.tr, value: myAccountController.earningReportModel?.totalDmTips ?? 0, icon: Icons.volunteer_activism_outlined, tone: WalletTone.amber),
                    ),
                    const SizedBox(height: 12),
                    WalletTilePair(
                      left: WalletStatTile(label: 'referral'.tr, value: myAccountController.earningReportModel?.totalReferal ?? 0, icon: Icons.group_add_outlined, tone: WalletTone.purple),
                      right: WalletStatTile(label: 'loyalty_point'.tr, value: myAccountController.earningReportModel?.totalLoyaltyPointEarning ?? 0, icon: Icons.stars_outlined, tone: WalletTone.blue),
                    ),
                    const SizedBox(height: 22),

                    WalletSectionHeader(
                      text: 'earning_statement'.tr,
                      padding: const EdgeInsets.only(bottom: 4),
                      trailing: Text('${myAccountController.pageSize ?? 0} ${'result_found'.tr}', style: robotoMedium.copyWith(fontSize: 13, color: t.textMuted)),
                    ),

                  ])),
                ),

                /// the tabs stay at the top while the list scrolls
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyTabBarDelegate(
                    child: Container(
                      color: t.page,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: WalletSegmented(
                        labels: ['order'.tr, 'referral'.tr, 'loyalty_point'.tr],
                        selected: _selectedTabIndex,
                        onChanged: (int index) {
                          if(index != _selectedTabIndex) {
                            _onTabChanged(index);
                          }
                        },
                      ),
                    ),
                  ),
                ),

                // Earnings List - DecoratedSliver draws the white card while the inner list stays a lazy SliverList.
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  sliver: DecoratedSliver(
                    decoration: walletCardDecoration(t),
                    sliver: _selectedTabIndex == 0 ? OrderViewWidget(myAccountController: myAccountController)
                        : _selectedTabIndex == 1 ? ReferViewWidget(myAccountController: myAccountController)
                        : LoyaltyViewWidget(myAccountController: myAccountController),
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom)),
              ],
            ),
          );
        }),
      );
    });
  }

}

// Sticky Tab Bar Delegate
class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickyTabBarDelegate({required this.child});

  @override
  double get minExtent => 66;

  @override
  double get maxExtent => 66;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) {
    return true;
  }
}
