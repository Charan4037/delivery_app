import 'package:country_code_picker/country_code_picker.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/forgot_password/controllers/forgot_password_controller.dart';
import 'package:sixam_mart_delivery/helper/custom_validator_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgetPassScreen extends StatefulWidget {
  const ForgetPassScreen({super.key});

  @override
  State<ForgetPassScreen> createState() => _ForgetPassScreenState();
}

class _ForgetPassScreenState extends State<ForgetPassScreen> {
  final TextEditingController _numberController = TextEditingController();
  String? _countryDialCode = CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).dialCode;
  String? _countryCode = CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).code;

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: 'forgot_password'.tr),

      body: SafeArea(child: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(children: [

            /// a card with a round green icon, the short explanation and the phone field
            FlowCard(
              radius: 20,
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 22),
              child: Column(children: [

                const FlowIconTile(icon: Icons.lock_reset_rounded, size: 68, round: true),
                const SizedBox(height: 16),

                Text('please_enter_mobile'.tr, style: robotoMedium.copyWith(fontSize: 15, height: 1.45, color: t.textSecondary), textAlign: TextAlign.center),
                const SizedBox(height: 24),

                CustomTextFieldWidget(
                  hintText: 'xxx-xxxx-xxxx',
                  labelText: 'phone_number'.tr,
                  controller: _numberController,
                  inputType: TextInputType.phone,
                  inputAction: TextInputAction.done,
                  isPhone: true,
                  isRequired: true,
                  onCountryChanged: (CountryCode countryCode) {
                    _countryDialCode = countryCode.dialCode;
                    _countryCode = countryCode.code;
                  },
                  countryDialCode: _countryCode ?? CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).code,
                ),

              ]),
            ),
            const SizedBox(height: 20),

            GetBuilder<ForgotPasswordController>(builder: (forgotPasswordController) {
              return CustomButtonWidget(
                buttonText: 'next'.tr,
                isLoading: forgotPasswordController.isLoading,
                onPressed: () => _forgetPass(_countryDialCode!),
              );
            }),

          ])),
        ),
      )),
    );
  }

  void _forgetPass(String countryCode) async {
    String phone = _numberController.text.trim();

    String numberWithCountryCode = countryCode+phone;
    PhoneValid phoneValid = await CustomValidator.isPhoneValid(numberWithCountryCode);
    numberWithCountryCode = phoneValid.phone;

    if (phone.isEmpty) {
      showCustomSnackBar('enter_phone_number'.tr);
    }else if (!phoneValid.isValid) {
      showCustomSnackBar('invalid_phone_number'.tr);
    }else {
      Get.find<ForgotPasswordController>().forgetPassword(numberWithCountryCode).then((status) async {
        if (status.isSuccess) {
          if(Get.find<SplashController>().configModel!.firebaseOtpVerification!) {
            Get.find<ForgotPasswordController>().firebaseVerifyPhoneNumber(numberWithCountryCode);
          } else {
            Get.toNamed(RouteHelper.getVerificationRoute(numberWithCountryCode));
          }
        }else {
          showCustomSnackBar(status.message);
        }
      });
    }
  }
}
