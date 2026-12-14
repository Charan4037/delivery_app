import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/disbursement/controllers/disbursement_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/account/income_statement_view.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/account/my_point_view.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/account/wallet_overview_widget.dart';
import 'package:sixam_mart_delivery/features/my_account/widgets/wallet_design_widgets.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';

class MyAccountScreen extends StatefulWidget {
  const MyAccountScreen({super.key});

  @override
  State<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends State<MyAccountScreen> {

  late final MyAccountController _accountController;
  late final ProfileController _profileController;

  List<String> types = [
    'wallet_overview',
    'my_point',
    'income_statement',
  ];
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadInitialData();
  }

  void _initializeControllers() {
    _accountController = Get.find<MyAccountController>();
    _profileController = Get.find<ProfileController>();
  }

  void _loadInitialData() {
    Get.find<SplashController>().refreshConfigData();
    _profileController.getProfile();
    _accountController.getWithdrawRequestList();
    _accountController.getWalletPaymentList();
    _accountController.getWalletProvidedEarningList();
    Get.find<DisbursementController>().getDisbursementMethodList();
    Get.find<DisbursementController>().getWithdrawMethodList();
    _accountController.getLoyaltyPointList(
      offset: 1,
      startDate: Get.find<MyAccountController>().from, endDate: Get.find<MyAccountController>().to,
      fromFilter: false,
      dateRange: Get.find<MyAccountController>().selectedDateType,
      transactionType: Get.find<MyAccountController>().selectedTransactionType ?? 'both',
    );
    if (AppConstants.appMode == AppMode.ride) {
      _accountController.getRideIncomeStatement(1);
    } else {
      _accountController.getDeliveryIncomeStatement(1);
    }
  }

  Future<void> _refreshData() async {
    if(selectedIndex == 0) {
      await Future.wait([
        Get.find<SplashController>().refreshConfigData(),
        _profileController.getProfile(),
        _accountController.getWithdrawRequestList(),
        _accountController.getWalletPaymentList(),
        _accountController.getWalletProvidedEarningList(),
      ]);
    } else {
      await _accountController.getLoyaltyPointList(
        offset: 1,
        startDate: Get.find<MyAccountController>().from, endDate: Get.find<MyAccountController>().to,
        fromFilter: false,
        dateRange: Get.find<MyAccountController>().selectedDateType,
        transactionType: Get.find<MyAccountController>().selectedTransactionType ?? 'both',
      );
    }

  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,
      appBar: CustomAppBarWidget(title: 'my_account'.tr),

      body: RefreshIndicator(
        onRefresh: () async {
          return await _refreshData();
        },
        child: WalletPageWidth(
          maxWidth: 600,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            /// the three pages of the account, as a sliding switch
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: WalletSegmented(
                labels: [for(final String type in types) type.tr],
                selected: selectedIndex,
                onChanged: (int index) {
                  if(selectedIndex != index) {
                    setState(() {
                      selectedIndex = index;
                    });
                  }
                },
              ),
            ),

            selectedIndex == 0 ? const WalletOverviewWidget() : selectedIndex == 1 ? const MyPointView() : const IncomeStatementView(),
          ]),
        ),
      ),

    );
  }
}
