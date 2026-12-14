import 'package:country_code_picker/country_code_picker.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/helper/custom_validator_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  String? _countryDialCode;
  String? _countryCode;


  @override
  void initState() {
    super.initState();
    _countryDialCode = Get.find<AuthController>().getUserCountryDialCode().isNotEmpty ? Get.find<AuthController>().getUserCountryDialCode()
        : CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).dialCode;
    _countryCode = Get.find<AuthController>().getUserCountryCode().isNotEmpty ? Get.find<AuthController>().getUserCountryCode()
        : CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).code;
    _phoneController.text =  Get.find<AuthController>().getUserNumber();
    _passwordController.text = Get.find<AuthController>().getUserPassword();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final double topInset = MediaQuery.of(context).padding.top;

    bool isRideActive = AppConstants.appMode == AppMode.ride;
    final config = Get.find<SplashController>().configModel;
    bool isSelfRegistrationActive = isRideActive ? (config?.toggleRiderRegistration ?? false) : (config?.toggleDmRegistration ?? false);

    return Scaffold(
      backgroundColor: t.page,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Stack(children: [

                /// green header with faint circles; the white card below overlaps its lower edge
                Positioned(
                  top: 0, left: 0, right: 0, height: topInset + 230,
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF135B33), Color(0xFF2A9849)]),
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
                      boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x331F7A45), blurRadius: 18, offset: Offset(0, 8))],
                    ),
                    child: Stack(children: [
                      Positioned(top: -50, right: -40, child: Container(height: 170, width: 170, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.08)))),
                      Positioned(bottom: -30, left: -50, child: Container(height: 140, width: 140, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.07)))),
                    ]),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(20, topInset + 40, 20, 28),
                  child: Column(children: [

                    /// the logo in white lettering, on the green
                    Image.asset(Images.logoWhite, width: 190),
                    const SizedBox(height: 48),

                    /// the sign in card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                      decoration: BoxDecoration(
                        color: t.card, borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: t.cardBorder),
                        boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x1F14201A), blurRadius: 28, offset: Offset(0, 12))],
                      ),
                      child: GetBuilder<AuthController>(builder: (authController) {
                        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                          Text('login'.tr, style: robotoBold.copyWith(fontSize: 24, height: 1.2, color: t.text)),
                          const SizedBox(height: 4),

                          Text('welcome_back'.tr, style: robotoRegular.copyWith(fontSize: 14.5, height: 1.4, color: t.textMuted)),
                          const SizedBox(height: 22),

                          CustomTextFieldWidget(
                            hintText: 'xxx-xxxx-xxxx',
                            labelText: 'phone_number'.tr,
                            controller: _phoneController,
                            focusNode: _phoneFocus,
                            nextFocus: _passwordFocus,
                            inputType: TextInputType.phone,
                            isPhone: true,
                            isRequired: true,
                            onCountryChanged: (CountryCode countryCode) {
                              _countryDialCode = countryCode.dialCode;
                              _countryCode = countryCode.code;
                            },
                            countryDialCode: _countryCode ?? CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).code,
                          ),
                          const SizedBox(height: 18),

                          CustomTextFieldWidget(
                            hintText: '********',
                            labelText: 'password'.tr,
                            controller: _passwordController,
                            focusNode: _passwordFocus,
                            inputAction: TextInputAction.done,
                            inputType: TextInputType.visiblePassword,
                            prefixIcon: Icons.lock_outline_rounded,
                            iconSize: 22,
                            isPassword: true,
                            isRequired: true,
                            onSubmit: (text) => GetPlatform.isWeb ? _login(
                              authController, _phoneController, _passwordController, _countryDialCode!, _countryCode!, context,
                            ) : null,
                          ),
                          const SizedBox(height: 10),

                          /// "Remember me" on the left, "Forgot password?" on the right
                          Row(children: [

                            Expanded(
                              child: InkWell(
                                onTap: () => authController.toggleRememberMe(),
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(children: [
                                    Checkbox(
                                      activeColor: Theme.of(context).primaryColor,
                                      visualDensity: VisualDensity.compact,
                                      value: authController.isActiveRememberMe,
                                      onChanged: (bool? isChecked) => authController.toggleRememberMe(),
                                    ),
                                    Flexible(child: Text('remember_me'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: t.textSecondary))),
                                  ]),
                                ),
                              ),
                            ),

                            Flexible(
                              child: TextButton(
                                onPressed: () => Get.toNamed(RouteHelper.getForgotPassRoute()),
                                child: Text('${'forgot_password'.tr}?', maxLines: 2, textAlign: TextAlign.end, style: robotoBold.copyWith(fontSize: 14, color: t.brand)),
                              ),
                            ),

                          ]),
                          const SizedBox(height: 14),

                          CustomButtonWidget(
                            buttonText: 'log_in'.tr,
                            isLoading: authController.isLoading,
                            onPressed: () => _login(authController, _phoneController, _passwordController, _countryDialCode!, _countryCode!, context),
                          ),

                        ]);
                      }),
                    ),
                    SizedBox(height: isSelfRegistrationActive ? 18 : 0),

                    /// "Join as a delivery man": a whole-card button with a green icon tile and an arrow
                    isSelfRegistrationActive ? FlowCard(
                      radius: 22,
                      borderColor: t.tileBorder,
                      onTap: () => Get.toNamed(RouteHelper.getDeliverymanRegistrationRoute()),
                      child: Row(children: [
                        const FlowIconTile(icon: Icons.two_wheeler_rounded, size: 48),
                        const SizedBox(width: 14),
                        Expanded(child: Text(
                          '${'join_as_a'.tr} ${isRideActive ? 'rider'.tr : 'delivery_man'.tr}',
                          maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, height: 1.25, color: t.text),
                        )),
                        const SizedBox(width: 10),
                        Icon(Icons.arrow_forward_rounded, size: 22, color: t.brandDark),
                      ]),
                    ) : const SizedBox(),

                  ]),
                ),

              ]),
            ),
          ),
        ),
      ),
    );
  }

  void _login(AuthController authController, TextEditingController phoneText, TextEditingController passText, String countryDialCode, String countryCode, BuildContext context) async {
    String phone = phoneText.text.trim();
    String password = passText.text.trim();
    String type = AppConstants.appMode == AppMode.delivery ? AppConstants.isDelivery : AppConstants.isRide;

    String numberWithCountryCode = countryDialCode + phone;
    PhoneValid phoneValid = await CustomValidator.isPhoneValid(numberWithCountryCode);
    numberWithCountryCode = phoneValid.phone;

    if (phone.isEmpty) {
      showCustomSnackBar('enter_phone_number'.tr);
    }else if (!phoneValid.isValid) {
      showCustomSnackBar('invalid_phone_number'.tr);
    }else if (password.isEmpty) {
      showCustomSnackBar('enter_password'.tr);
    }else if (password.length < 6) {
      showCustomSnackBar('password_should_be'.tr);
    }else {
      authController.login(numberWithCountryCode, password, type).then((status) async {
        if (status.isSuccess) {
          if (authController.isActiveRememberMe) {
            authController.saveUserNumberAndPassword(phone, password, countryDialCode, countryCode);
          } else {
            authController.clearUserNumberAndPassword();
          }
          await Get.find<ProfileController>().getProfile();
          Get.offAllNamed(RouteHelper.getInitialRoute());
        }else {
          showCustomSnackBar(status.message);
        }
      });
    }
  }
}
