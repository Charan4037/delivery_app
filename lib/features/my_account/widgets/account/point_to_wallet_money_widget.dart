import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/my_account/controllers/my_account_controller.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Convert points to wallet money": the points to convert in a big soft box, what they become, quick amounts and the Convert button.
class PointToWalletMoneyWidget extends StatefulWidget {
  final bool isRideActive;
  const PointToWalletMoneyWidget({super.key, required this.isRideActive});

  @override
  State<PointToWalletMoneyWidget> createState() =>
      _PointToWalletMoneyWidgetState();
}

class _PointToWalletMoneyWidgetState extends State<PointToWalletMoneyWidget> {
  int selectedIndex = -1;

  final List<int> _suggestedAmount = [100, 200, 300, 400, 500];
  final TextEditingController amountController = TextEditingController();

  @override
  void initState() {
    amountController.text = Get.find<ProfileController>().profileModel?.loyaltyPoint.toString() ?? '0';
    super.initState();
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AppDialogShell(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: GetBuilder<MyAccountController>(builder: (myAccountController) {
        bool isRideActive = AppConstants.appMode == AppMode.ride;
        final config = Get.find<SplashController>().configModel;
        final int enteredPoint = int.tryParse(amountController.text) ?? 0;
        final int minPoint = isRideActive ? (config?.riderLoyalityPointData?.minLoyalityPointToConvert ?? 0) : (config?.dmLoyalityPointData?.minLoyalityPointToConvert ?? 0);
        final int availablePoint = Get.find<ProfileController>().profileModel?.loyaltyPoint ?? 0;
        final int conversionRate = isRideActive ? (config?.riderLoyalityPointData?.loyalityPointConversionRate ?? 1) : (config?.dmLoyalityPointData?.loyalityPointConversionRate ?? 1);
        final bool isValid = enteredPoint >= minPoint && enteredPoint <= availablePoint && enteredPoint > 0;
        final bool tooMany = enteredPoint > availablePoint;

        return SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [

            /// title and close button
            Row(children: [
              Expanded(child: Text(
                'convert_point_to_wallet_money'.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: 18, height: 1.25, color: t.text),
              )),
              const SizedBox(width: 8),
              InkWell(
                onTap: Get.back,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 34, width: 34,
                  decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.neutralTileBorder)),
                  child: Icon(Icons.close_rounded, size: 19, color: t.textMuted),
                ),
              ),
            ]),
            const SizedBox(height: 6),

            /// conversion rate
            Text(
              '${'conversion_rate_is'.tr}: ''${conversionRate}pt = ''${Get.find<SplashController>().configModel?.currencySymbol}1',
              style: robotoMedium.copyWith(fontSize: 13, height: 1.35, color: t.textMuted),
            ),
            const SizedBox(height: 16),

            /// the points to convert
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: t.neutralTileBg, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tooMany ? t.danger : t.neutralTileBorder, width: tooMany ? 1.5 : 1),
              ),
              child: TextFormField(
                controller: amountController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                cursorColor: t.brand,
                decoration: InputDecoration(
                  hintText: 'enter_point'.tr,
                  hintStyle: robotoRegular.copyWith(fontSize: 16, color: t.textMuted),
                  border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
                  filled: false,
                ),
                style: robotoBold.copyWith(
                  fontSize: 30,
                  color: !tooMany ? t.brandDark : t.danger,
                ),
                onChanged: (_) {
                  selectedIndex = -1;
                  setState(() {});
                },
              ),
            ),
            const SizedBox(height: 12),

            /// converted amount
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.tileBorder)),
              child: Row(children: [
                Icon(Icons.swap_vert_rounded, size: 20, color: t.brandDark),
                const SizedBox(width: 8),
                Expanded(child: Text('convertible_amount'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13.5, color: t.brandDark))),
                const SizedBox(width: 8),
                Flexible(child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(PriceConverterHelper.convertPrice(enteredPoint / conversionRate), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 16, color: t.brandDark)),
                )),
              ]),
            ),
            const SizedBox(height: 14),

            /// quick amounts
            Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
              for(int index = 0; index < _suggestedAmount.length; index++) InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () {
                  amountController.text = _suggestedAmount[index].toString();
                  selectedIndex = index;
                  setState(() {});
                },
                child: Container(
                  constraints: const BoxConstraints(minWidth: 56),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: index == selectedIndex ? t.brand : t.card,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: index == selectedIndex ? t.brand : t.neutralTileBorder),
                  ),
                  child: Text(
                    _suggestedAmount[index].toString(), textAlign: TextAlign.center,
                    style: robotoBold.copyWith(fontSize: 13.5, color: index == selectedIndex ? Colors.white : t.brandDark),
                  ),
                ),
              ),
            ]),

            /// validation messages
            if (enteredPoint < minPoint)
              _ErrorText(text: '${'conversion_point_must_be_at_least'.tr} $minPoint')
            else if (enteredPoint > availablePoint)
              _ErrorText(text: '${'you_can_convert_up_to'.tr} $availablePoint ${'points'.tr}'),
            const SizedBox(height: 20),

            /// convert button
            CustomButtonWidget(
              buttonText: 'convert_point'.tr,
              isLoading: myAccountController.isLoading,
              onPressed: isValid ? () {
                myAccountController.convertPoint(enteredPoint.toString(), isRideActive: isRideActive).then((value) {
                  if (value.statusCode == 200) {
                    Get.back();
                    showCustomSnackBar('successfully_converted_to_wallet_money'.tr, isError: false);
                  }
                });
              } : null,
            ),
          ]),
        );
      }),
    );
  }

}

class _ErrorText extends StatelessWidget {
  final String text;
  const _ErrorText({required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        text,
        textAlign: TextAlign.center, style: robotoMedium.copyWith(color: t.danger, fontSize: 13, height: 1.35),
      ),
    );
  }
}
