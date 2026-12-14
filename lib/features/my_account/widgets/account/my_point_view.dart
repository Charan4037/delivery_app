import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/paginated_sliver_list_view_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/account/point_filter_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/account/point_to_wallet_money_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The loyalty points page: a green panel with the points that can be turned into wallet money, then the history of points.
class MyPointView extends StatefulWidget {
  const MyPointView({super.key});

  @override
  State<MyPointView> createState() => _MyPointViewState();
}

class _MyPointViewState extends State<MyPointView> {
  final ScrollController scrollController = ScrollController();
  bool isRideActive = AppConstants.appMode == AppMode.ride;

  @override
  void initState() {
    super.initState();

    Get.find<MyAccountController>().resetEarningFilter();
    Get.find<MyAccountController>().getLoyaltyPointList(
      offset: 1,
      startDate: Get.find<MyAccountController>().from, endDate: Get.find<MyAccountController>().to,
      fromFilter: false,
      dateRange: Get.find<MyAccountController>().selectedDateType,
      transactionType: Get.find<MyAccountController>().selectedTransactionType ?? 'both',
    );
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    var config = Get.find<SplashController>().configModel;
    bool loyaltyPointStatus = isRideActive ? (config!.riderLoyalityPointData?.loyalityPointStatus ?? false) : ((config!.dmLoyalityPointData?.loyalityPointStatus ?? false)) ;

    if(!loyaltyPointStatus) {
      return Expanded(child: _EmptyView(text: 'your_loyalty_points_are_safe'.tr));
    }
    return Expanded(
      child: GetBuilder<ProfileController>(builder: (profileController){
          return GetBuilder<MyAccountController>(builder: (myAccountController){
            if(myAccountController.loyaltyPointModel == null || myAccountController.isLoading) {
              return const WalletLoader(top: 0);
            } else if (!myAccountController.isFiltered && myAccountController.loyaltyPointModel!.loyalityPoints != null && myAccountController.loyaltyPointModel!.loyalityPoints!.isEmpty) {
              return _EmptyView(text: 'our_loyalty_program_is_temporary_paused'.tr);
            }
            return CustomScrollView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                /// the points that can be turned into wallet money
                WalletHeroCard(
                  label: 'convert_able_point'.tr,
                  hint: 'convert_loyalty_point_to_wallet_money_once_you_have_enough_balance'.tr,
                  amountText: '${profileController.profileModel?.loyaltyPoint ?? "0"}',
                  icon: Icons.stars_rounded,
                  actions: [
                    WalletHeroButton(
                      label: 'convert_point'.tr, icon: Icons.swap_horiz_rounded, primary: true,
                      onTap: () {

                        var config = Get.find<SplashController>().configModel;
                        bool loyaltyPointStatus = isRideActive ? (config!.riderLoyalityPointData?.loyalityPointStatus ?? false) : ((config!.dmLoyalityPointData?.loyalityPointStatus ?? false)) ;

                        if(loyaltyPointStatus){
                          showDialog(barrierDismissible: false,
                            context: context, builder: (_) =>  PointToWalletMoneyWidget(isRideActive: isRideActive),
                          );
                        }else{
                          showCustomSnackBar('point_conversion_is_currently_unavailable'.tr);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                /// the history title with the filter button
                WalletSectionHeader(
                  text: 'point_history'.tr,
                  padding: const EdgeInsets.only(bottom: 12),
                  trailing: WalletBarButton(
                    icon: Icons.tune_rounded,
                    dot: myAccountController.isFiltered,
                    onTap: () {
                      showCustomBottomSheet(child: PointFilterBottomSheetWidget(
                        startDate: myAccountController.from,
                        endDate: myAccountController.to,
                        type: myAccountController.selectedDateType,
                        onApply: (dateRange, startDate, endDate) async {
                          if(startDate != null && endDate != null) {
                            await myAccountController.setDateRange(from: startDate, to: endDate);
                          }
                          if(dateRange != null) {
                            myAccountController.setDateType(dateRange);
                            Get.find<MyAccountController>().setOffset(1);
                            myAccountController.getLoyaltyPointList(
                              offset: myAccountController.offset,
                              startDate: myAccountController.from, endDate: myAccountController.to,
                              fromFilter: true,
                              dateRange: myAccountController.selectedDateType,
                              transactionType: myAccountController.selectedTransactionType ?? 'both',
                            );
                          }
                        },
                        onReset: () {
                          myAccountController.resetEarningFilter();
                          Get.back();
                          myAccountController.getLoyaltyPointList(
                            offset: myAccountController.offset,
                            startDate: myAccountController.from, endDate: myAccountController.to,
                            fromFilter: false,
                            dateRange: myAccountController.selectedDateType,
                            transactionType: 'both',
                          );
                        },
                      ));
                    },
                  ),
                ),

                ]))),

                myAccountController.loyaltyPointModel != null ? (myAccountController.loyaltyPointModel?.loyalityPoints?.isNotEmpty ?? false) ? SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  // DecoratedSliver keeps the white card look while the rows stay a lazy, paginated SliverList.
                  sliver: DecoratedSliver(
                    decoration: walletCardDecoration(t),
                    sliver: PaginatedSliverListViewWidget(
                    scrollController: scrollController,
                    totalSize: myAccountController.loyaltyPointModel?.total,
                    offset: int.tryParse(myAccountController.loyaltyPointModel?.offset??'1'),
                    onPaginate: (int? offset) async => await myAccountController.getLoyaltyPointList(
                      offset: Get.find<MyAccountController>().offset,
                      startDate: Get.find<MyAccountController>().from, endDate: Get.find<MyAccountController>().to,
                      fromFilter: Get.find<MyAccountController>().isFiltered,
                      dateRange: Get.find<MyAccountController>().selectedDateType,
                      transactionType: Get.find<MyAccountController>().selectedTransactionType ?? 'both',
                    ),
                    itemCount:  myAccountController.loyaltyPointModel?.loyalityPoints?.length ?? 0,
                    itemBuilder: (context, index) {

                        var point = myAccountController.loyaltyPointModel?.loyalityPoints?[index];
                        bool isCredit = point?.type == 'credit';
                        bool isOrder = point?.transactionType == 'earn_on_order_completion';

                        return WalletTxnRow(
                          amount: '${isCredit ? '+' : '-'} ${point?.point ?? 0}',
                          amountColor: isCredit ? walletStatusColor(t, 'approved') : t.danger,
                          subtitle: '${isOrder ? 'order_id'.tr : "transaction_id".tr}: ${isOrder ? point?.reference : point?.transactionId}',
                          date: DateConverterHelper.formatUtcTime(point!.createdAt!),
                          caption: point.transactionType?.tr ?? '',
                          icon: isCredit ? Icons.south_west_rounded : Icons.north_east_rounded,
                          tone: isCredit ? WalletTone.green : WalletTone.red,
                          showDivider: index != (myAccountController.loyaltyPointModel?.loyalityPoints?.length ?? 0) - 1,
                        );
                      },
                    ),
                  ),
                ) : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(child: WalletListCard(children: [WalletEmpty(text: 'no_point_history_found'.tr, icon: Icons.stars_rounded)])),
                ) : const SliverToBoxAdapter(child: WalletLoader(top: 50)),

                SliverToBoxAdapter(child: SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom)),

              ],
            );
          });
        }),
    );
  }

}

/// "Stay tuned to earn points": a calm page with the coin picture in a soft green circle.
class _EmptyView extends StatelessWidget {
  final String text;
  const _EmptyView({required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Center(child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        Container(
          height: 96, width: 96, padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
          child: Image.asset(Images.payMoneyImage, fit: BoxFit.contain),
        ),
        const SizedBox(height: 18),

        Text(
          'stay_tuned_to_earn_points'.tr,
          textAlign: TextAlign.center,
          style: robotoBold.copyWith(fontSize: 17, color: t.text),
        ),
        const SizedBox(height: 8),

        Text(
          text,
          textAlign: TextAlign.center,
          style: robotoRegular.copyWith(fontSize: 14, height: 1.45, color: t.textMuted),
        ),

      ]),
    ));
  }
}
