import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/earning_reports/controllers/earning_report_controller.dart';
import 'package:sixam_mart_delivery/features/earning_reports/domain/emun/filter_type.dart';
import 'package:sixam_mart_delivery/features/earning_reports/widgets/earning_card_widget.dart';
import 'package:sixam_mart_delivery/features/earning_reports/widgets/transaction_card_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';


/// The earning report: three totals (earning with admin commission, commission paid, net income) as white cards, then the
/// recent transactions, one white card each. The filter button in the top bar picks the period.
class EarningReportScreen extends StatefulWidget {
  const EarningReportScreen({super.key});

  @override
  State<EarningReportScreen> createState() => _EarningReportScreenState();
}

class _EarningReportScreenState extends State<EarningReportScreen> {
  final ScrollController scrollController = ScrollController();
  final Color earningColor = Color(0xFF04BB7B);
  final Color expenseColor = Color(0xFFE6A832);
  final Color profitColor = Color(0xFF245BD1);

  @override
  void initState() {
    super.initState();

    Get.find<EarningReportController>().setOffset(1);
    Get.find<EarningReportController>().initSetDate();
    Get.find<EarningReportController>().getEarningReport(offset: '1', from: Get.find<EarningReportController>().from, to: Get.find<EarningReportController>().to,);

    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent
          && Get.find<EarningReportController>().transactions != null && !Get.find<EarningReportController>().isLoading) {
        int pageSize = (Get.find<EarningReportController>().pageSize! / 10).ceil();
        if (Get.find<EarningReportController>().offset < pageSize) {
          Get.find<EarningReportController>().showBottomLoader();
          Get.find<EarningReportController>().getEarningReport(offset: (Get.find<EarningReportController>().offset + 1).toString(), from: Get.find<EarningReportController>().from, to: Get.find<EarningReportController>().to,);
        }
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<EarningReportController>(builder: (reportController) {
      return Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(
          title: 'earning_report'.tr,
          actionWidget: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: PopupMenuButton<FilterType>(
              position: PopupMenuPosition.under,
              initialValue: reportController.selectedFilter,
              color: t.card,
              surfaceTintColor: Colors.transparent,
              itemBuilder: (context) {
                return <PopupMenuEntry<FilterType>>[
                  PopupMenuItem<FilterType>(
                    value: FilterType.all,
                    child: SizedBox(width: 100, child: Text('all_the_time'.tr, style: robotoRegular.copyWith(color: t.text))),
                  ),

                  PopupMenuItem<FilterType>(
                    value: FilterType.thisYear,
                    child: Text('this_year'.tr, style: robotoRegular.copyWith(color: t.text)),
                  ),

                  PopupMenuItem<FilterType>(
                    value: FilterType.previousYear,
                    child: Text('previous_year'.tr, style: robotoRegular.copyWith(color: t.text)),
                  ),

                  PopupMenuItem<FilterType>(
                    value: FilterType.thisMonth,
                    child: Text('this_month'.tr, style: robotoRegular.copyWith(color: t.text)),
                  ),

                  PopupMenuItem<FilterType>(
                    value: FilterType.thisWeek,
                    child: Text('this_week'.tr, style: robotoRegular.copyWith(color: t.text)),
                  ),

                  PopupMenuItem<FilterType>(
                    value: FilterType.custom,
                    child: Text('custom'.tr, style: robotoRegular.copyWith(color: t.text)),
                  ),

                ];
              },
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: t.cardBorder)),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 38, width: 38,
                    decoration: BoxDecoration(
                      color: t.tileBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: reportController.isFiltered ? t.brand : t.tileBorder, width: reportController.isFiltered ? 1.5 : 1),
                    ),
                    child: Icon(Icons.tune_rounded, color: t.brandDark, size: 20),
                  ),

                  if(reportController.isFiltered)
                    Positioned(
                      top: -3, right: -3,
                      child: Container(
                        height: 12, width: 12,
                        decoration: BoxDecoration(color: t.danger, shape: BoxShape.circle, border: Border.all(color: t.card, width: 1.5)),
                      ),
                    ),
                ],
              ),
              onSelected: (FilterType value) {
                if (value == FilterType.all) {
                  reportController.setFilter(FilterType.all.name);
                }else if (value == FilterType.thisYear) {
                  reportController.setFilter(FilterType.thisYear.name);
                }else if (value == FilterType.previousYear) {
                  reportController.setFilter(FilterType.previousYear.name);
                }else if (value == FilterType.thisMonth) {
                  reportController.setFilter(FilterType.thisMonth.name);
                }else if (value == FilterType.thisWeek) {
                  reportController.setFilter(FilterType.thisWeek.name);
                } else{
                  reportController.showDatePicker(context);
                }
              },
            ),
          ),
        ),

        // note: remove from here static condition
        body: WalletPageWidth(
          maxWidth: 640,
          child: CustomScrollView(
            controller: scrollController,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(child: Column(children: [

              Column(children: [
                /// total earning
                EarningCardWidget(
                  cardColor: earningColor.withAlpha(30),
                  icon: Images.dollerIcon,
                  iconColor: earningColor,
                  title: 'total_earning_with_admin_commission'.tr,
                  amount:reportController.getEarningReportModel?.summary?.totalEarnings?.toDouble() ?? 0.0,
                  data: reportController.getEarningData(),
                ),
                const SizedBox(height: 14),

                // each card is as tall as the taller of the two
                LayoutBuilder(builder: (context, box) => IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  /// Commission Paid
                  Expanded(child: EarningCardWidget(
                    compact: box.maxWidth < 420,
                    cardColor: expenseColor.withAlpha(30),
                    icon: Images.dollerIcon,
                    iconColor: expenseColor,
                    title: 'commission_paid'.tr,
                    amount:reportController.getEarningReportModel?.summary?.totalExpenses?.toDouble() ?? 0.0,
                  )),
                  const SizedBox(width: 12),

                  /// Net Profit
                  Expanded(child: EarningCardWidget(
                    compact: box.maxWidth < 420,
                    cardColor: profitColor.withAlpha(30),
                    icon: Images.walletIconSign,
                    iconColor: profitColor,
                    title: 'net_income'.tr,
                    amount:reportController.getEarningReportModel?.summary?.netProfit?.toDouble() ?? 0.0,
                  )),
                ]))),
                const SizedBox(height: 22),

                /// Recent Transactions
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    AppConstants.appMode == AppMode.delivery ? "recent_transactions".tr : 'ride'.tr,
                    style: robotoBold.copyWith(fontSize: 18, color: t.text),
                  ),
                ),
                const SizedBox(height: 12),
              ]),
            ]))),

              reportController.transactions == null ?
              const SliverToBoxAdapter(child: WalletLoader(top: 24))
              : (reportController.transactions!.isEmpty) ?
                SliverToBoxAdapter(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: WalletListCard(children: [WalletEmpty(text: 'no_transaction_found'.tr)]),
                )) : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(delegate: SliverChildBuilderDelegate(
                    (context, index) {
                          final txn = reportController.transactions![index];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: OrderCard(
                              orderId: txn.orderId ?? txn.rideId ?? '',
                              dateTime: DateConverterHelper.isoStringToLocalDateTime(txn.date!),
                              rows: [
                                if ((txn.deliveryCharge ?? 0) > 0) OrderRow(label: 'delivery_charge', value: txn.deliveryCharge!),
                                if ((txn.incentive ?? 0) > 0) OrderRow(label: 'incentive', value: txn.incentive!),
                                if ((txn.rideCost ?? 0) > 0) OrderRow(label: 'ride_cost', value: txn.rideCost!),
                                if ((txn.commissionPaid ?? 0) > 0) OrderRow(label: 'commission_paid', value: txn.commissionPaid!),
                                if ((txn.vatTex ?? 0) > 0) OrderRow(label: 'vat_tax', value: txn.vatTex!),
                                if ((txn.tips ?? 0) > 0) OrderRow(label: 'tips', value: txn.tips!),
                              ],
                              netProfitLabel: 'net_income',
                              netProfitValue: txn.netProfit ?? 0,
                            ),
                          );
                        },
                    childCount: reportController.transactions!.length,
                  )),
                ),

              if (reportController.isLoading && reportController.transactions != null)
                const SliverToBoxAdapter(child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: SizedBox(height: 60, child: Center(child: CircularProgressIndicator())),
                )),

              SliverToBoxAdapter(child: SizedBox(height: 16 + MediaQuery.paddingOf(context).bottom)),
            ],
          ),
        ),
      );
    });
  }
}
