import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/paginated_sliver_list_view_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/domain/models/delivery_income_statement_model.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/delivery_income_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/pricing_card.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/ride_income_bottom_sheet.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/ride_module/ride_order/domain/models/trip_details_model.dart';
import 'package:sixam_mart_delivery/features/ride_module/trip/domain/models/trip_model.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/images.dart';

class Income {
  String title;
  String image;
  double amount;

  Income({required this.title, required this.image, required this.amount});
}

/// The income statement page: the income totals as small cards, the delivery / ride switch (when both are on) and the list of
/// incomes, one row each; tapping a row opens its breakdown.
class IncomeStatementView extends StatefulWidget {

  const IncomeStatementView({super.key});

  @override
  State<IncomeStatementView> createState() => _IncomeStatementViewState();
}

class _IncomeStatementViewState extends State<IncomeStatementView> {

  final ScrollController scrollController = ScrollController();

  List<Income> incomeList = [];

  int _selectedIndex = 0;

  bool isActiveDelivery = (Get.find<ProfileController>().profileModel?.isDeliveryOn ?? false);
  bool isActiveRide = (Get.find<ProfileController>().profileModel?.isRideOn ?? false);

  @override
  void initState() {
    super.initState();

    var profileModel = Get.find<ProfileController>().profileModel;
    incomeList = [
      Income(title: 'total_earning'.tr, image: Images.totalEarning, amount: profileModel?.totalEarning ?? 0),
      Income(title: 'total_income'.tr, image: Images.totalIncome, amount: profileModel?.totalIncome ?? 0),
      if(isActiveRide && isActiveDelivery) Income(title: 'ride_income'.tr, image: Images.rideIncome, amount:profileModel?.tripIncome ?? 0),
      if(isActiveRide && isActiveDelivery) Income(title: 'delivery_income'.tr, image: Images.deliveryIncome, amount: profileModel?.deliveryIncome ?? 0),
      Income(title: 'total_tips'.tr, image: Images.totalTips, amount:profileModel?.totalTips ?? 0),
    ];

    _selectedIndex = isActiveRide ? 1 : 0;
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _changeTabIndex(int index){
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GetBuilder<MyAccountController>(builder: (transactionController){
        return CustomScrollView(
          controller : scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              sliver: SliverToBoxAdapter(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                FlowSectionTitle(text: 'income_statements'.tr),

                /// the income totals, two to a row (each pair is as tall as its taller card)
                for(int i = 0; i < incomeList.length; i += 2) Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: WalletTilePair(
                    left: PricingCard(image: incomeList[i].image, title: incomeList[i].title, amount: incomeList[i].amount),
                    right: i + 1 < incomeList.length
                        ? PricingCard(image: incomeList[i + 1].image, title: incomeList[i + 1].title, amount: incomeList[i + 1].amount)
                        : const SizedBox(),
                  ),
                ),

                if(isActiveDelivery && isActiveRide) Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 6),
                  child: WalletSegmented(
                    labels: ['delivery_statement'.tr, 'ride_statement'.tr],
                    selected: _selectedIndex,
                    onChanged: (int index) {
                      if(_selectedIndex != index) {
                        _changeTabIndex(index);
                      }
                    },
                  ),
                ),

                FlowSectionTitle(text: 'transaction_history'.tr, padding: const EdgeInsets.only(top: 16, bottom: 12)),

              ])),
            ),

            _selectedIndex == 1
                ? _RideStatementPaginatedView(transactionController, scrollController)
                : _DeliveryStatementPaginatedView(transactionController, scrollController),

            SliverToBoxAdapter(child: SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom)),

          ],
        );
      }),
    );
  }
}


class _RideStatementPaginatedView extends StatelessWidget {
  final MyAccountController transactionController;
  final ScrollController scrollController;
  const _RideStatementPaginatedView(this.transactionController, this.scrollController);

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    TripModel? tripModel = transactionController.rideIncomeStatement;

    return tripModel != null && tripModel.tripList != null && tripModel.tripList!.isNotEmpty ? SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      // DecoratedSliver keeps the white card look while the rows stay a lazy, paginated SliverList.
      sliver: DecoratedSliver(
        decoration: walletCardDecoration(t),
        sliver: PaginatedSliverListViewWidget(
          scrollController: scrollController,
          totalSize: transactionController.rideIncomeStatement?.totalSize,
          offset: transactionController.rideIncomeStatement?.offset,
          onPaginate: (int? offset) async => await transactionController.getRideIncomeStatement(offset!),
          itemCount: transactionController.rideIncomeStatement?.tripList?.length ?? 0,
          itemBuilder: (context, index) {
            return  _RideStatementCard(
              tripDetails:  transactionController.rideIncomeStatement?.tripList?[index],
              showDivider: index != (transactionController.rideIncomeStatement?.tripList?.length ?? 0) - 1,
            );
          },
        ),
      ),
    ) : tripModel != null && tripModel.tripList != null && tripModel.tripList!.isEmpty ?
    SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 16), sliver: SliverToBoxAdapter(child: WalletListCard(children: [WalletEmpty(text: 'no_transaction_found'.tr)])))
        : const SliverToBoxAdapter(child: WalletLoader(top: 50));
  }
}


class _DeliveryStatementPaginatedView extends StatelessWidget {
  final MyAccountController transactionController;
  final ScrollController scrollController;
  const _DeliveryStatementPaginatedView(this.transactionController, this.scrollController);

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    DeliveryIncomeStatementModel? deliveryStatement = transactionController.deliveryIncomeStatementModel;

    return deliveryStatement != null && deliveryStatement.transactions != null && deliveryStatement.transactions!.isNotEmpty ? SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      // DecoratedSliver keeps the white card look while the rows stay a lazy, paginated SliverList.
      sliver: DecoratedSliver(
        decoration: walletCardDecoration(t),
        sliver: PaginatedSliverListViewWidget(
          scrollController: scrollController,
          totalSize: transactionController.deliveryIncomeStatementModel?.totalSize,
          offset: transactionController.deliveryIncomeStatementModel?.offset,
          onPaginate: (int? offset) async => await transactionController.getDeliveryIncomeStatement(offset!),
          itemCount: transactionController.deliveryIncomeStatementModel?.transactions?.length ?? 0,
          itemBuilder: (context, index) {
            return  _DeliveryStatementCard(
              statement:  transactionController.deliveryIncomeStatementModel?.transactions?[index],
              showDivider: index != (transactionController.deliveryIncomeStatementModel?.transactions?.length ?? 0) - 1,
            );
          },
        ),
      ),
    ) : deliveryStatement != null && deliveryStatement.transactions != null && deliveryStatement.transactions!.isEmpty ?
    SliverPadding(padding: const EdgeInsets.symmetric(horizontal: 16), sliver: SliverToBoxAdapter(child: WalletListCard(children: [WalletEmpty(text: 'no_transaction_found'.tr)])))
        : const SliverToBoxAdapter(child: WalletLoader(top: 50));
  }
}


class _DeliveryStatementCard extends StatelessWidget {
  final DeliveryIncomeStatement? statement;
  final bool showDivider;
  const _DeliveryStatementCard({this.statement, this.showDivider = true});
  @override
  Widget build(BuildContext context) {
    return WalletTxnRow(
      amount: PriceConverterHelper.convertPrice(_calculateDriverIncome(
        statement?.originalDeliveryCharge  ?? 0, statement?.deliveryFeeComission ?? 0 , statement?.dmTips ?? 0
      )),
      subtitle: 'delivery_income'.tr,
      date: DateConverterHelper.formatUtcTime(statement!.createdAt!),
      icon: Icons.local_shipping_outlined,
      tone: WalletTone.green,
      showDivider: showDivider,
      onTap: (){
        showCustomBottomSheet(child: DeliveryIncomeBottomSheet(statement: statement!,));
      },
    );
  }

  double _calculateDriverIncome(double originalDeliveryCharge, double deliveryFeeCommission, double dmTips){
    return originalDeliveryCharge + dmTips - deliveryFeeCommission;
  }
}

class _RideStatementCard extends StatelessWidget {
  final RideDetails? tripDetails;
  final bool showDivider;
  const _RideStatementCard({this.tripDetails, this.showDivider = true});
  @override
  Widget build(BuildContext context) {
    return WalletTxnRow(
      amount: PriceConverterHelper.convertPrice(_calculateDriverIncome(
        tripDetails?.paidFare ?? 0,
        tripDetails?.adminCommission ?? 0,
        tripDetails?.couponAmount ?? 0,
        tripDetails?.discountAmount ?? 0,
      )),
      subtitle: 'ride_income'.tr,
      date: DateConverterHelper.formatUtcTime(tripDetails!.createdAt!),
      icon: Icons.directions_car_filled_outlined,
      tone: WalletTone.green,
      showDivider: showDivider,
      onTap: (){
        showCustomBottomSheet(child: RideIncomeBottomSheet(tripDetail: tripDetails!));
      },
    );
  }

  double _calculateDriverIncome(double paidFare, double adminCommission, double coupon, double discount){
    return paidFare + coupon + discount  - adminCommission;
  }
}
