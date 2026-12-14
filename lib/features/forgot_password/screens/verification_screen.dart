import 'dart:async';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/forgot_password/controllers/forgot_password_controller.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class VerificationScreen extends StatefulWidget {
  final String? number;
  final String? firebaseSession;
  const VerificationScreen({super.key, required this.number, this.firebaseSession});

  @override
  VerificationScreenState createState() => VerificationScreenState();
}

class VerificationScreenState extends State<VerificationScreen> {
  String? _number;
  Timer? _timer;
  int _seconds = 0;
  bool _isError = false;

  @override
  void initState() {
    super.initState();

    _number = widget.number!.startsWith('+') ? widget.number : '+${widget.number!.substring(1, widget.number!.length)}';
    _startTimer();
  }

  void _startTimer() {
    _seconds = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds = _seconds - 1;
      if(_seconds == 0) {
        timer.cancel();
        _timer?.cancel();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    super.dispose();

    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Scaffold(
      backgroundColor: t.page,

      appBar: CustomAppBarWidget(title: 'otp_verification'.tr),

      body: SafeArea(child: Center(child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: GetBuilder<ForgotPasswordController>(builder: (forgotPasswordController) {
          return Column(children: [

            FlowCard(
              radius: 20,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Column(children: [

                const FlowIconTile(icon: Icons.mark_email_read_outlined, size: 68, round: true),
                const SizedBox(height: 16),

                Get.find<SplashController>().configModel!.demo! ? Text(
                  'for_demo_purpose'.tr, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 15, height: 1.45, color: t.textSecondary),
                ) : Text.rich(
                  textAlign: TextAlign.center,
                  TextSpan(children: [
                    TextSpan(text: 'we_have_sent_a_verification_code_to'.tr, style: robotoRegular.copyWith(fontSize: 15, height: 1.45, color: t.textMuted)),
                    TextSpan(text: ' $_number', style: robotoBold.copyWith(fontSize: 15, height: 1.45, color: t.text)),
                  ]),
                ),

                /// six code boxes; they get narrower on a small phone so they always fit the card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 26),
                  child: Column(children: [
                    LayoutBuilder(builder: (context, constraints) {
                      final double fieldWidth = (constraints.maxWidth / 6 - 6).clamp(32.0, 52.0);

                      return PinCodeTextField(
                        length: 6,
                        appContext: context,
                        keyboardType: TextInputType.number,
                        animationType: AnimationType.slide,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          fieldHeight: 58,
                          fieldWidth: fieldWidth,
                          borderWidth: 1,
                          activeBorderWidth: 1.6,
                          selectedBorderWidth: 1.6,
                          inactiveBorderWidth: 1,
                          disabledBorderWidth: 1,
                          borderRadius: BorderRadius.circular(14),
                          selectedColor: _isError ? t.danger : t.brand,
                          selectedFillColor: t.card,
                          inactiveFillColor: t.neutralTileBg,
                          inactiveColor: _isError ? t.danger : t.neutralTileBorder,
                          activeColor: _isError ? t.danger : t.brand,
                          activeFillColor: _isError ? t.danger.withValues(alpha: t.dark ? 0.12 : 0.06) : t.tileBg,
                        ),
                        textStyle: robotoBold.copyWith(fontSize: 20, color: t.text),
                        cursorColor: t.brand,
                        animationDuration: const Duration(milliseconds: 300),
                        backgroundColor: Colors.transparent,
                        enableActiveFill: true,
                        onChanged: (value) {
                          forgotPasswordController.updateVerificationCode(value);
                          setState(() {
                            _isError = false;
                          });
                        },
                        beforeTextPaste: (text) => true,
                      );
                    }),

                    if(_isError) Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text('incorrect_otp'.tr, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 13.5, color: t.danger)),
                    ),
                  ]),
                ),

                Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [

                  Text(
                    'did_not_receive_the_code'.tr,
                    style: robotoRegular.copyWith(fontSize: 14, color: t.textMuted),
                  ),

                  !forgotPasswordController.resendOtpLoading ? TextButton(
                    onPressed: _seconds < 1 ? () async {
                      ///Firebase OTP
                      if(widget.firebaseSession != null) {
                        await forgotPasswordController.firebaseVerifyPhoneNumber(_number!, canRoute: false);
                        _startTimer();

                      } else {
                        forgotPasswordController.forgetPassword(_number).then((value) {
                          if (value.isSuccess) {
                            _startTimer();
                            showCustomSnackBar('resend_code_successful'.tr, isError: false);
                          } else {
                            showCustomSnackBar(value.message);
                          }
                        });
                      }
                    } : null,
                    child: Text('${'resend'.tr}${_seconds > 0 ? ' ($_seconds)' : ''}', style: robotoBold.copyWith(fontSize: 14)),
                  ) : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: t.brand),
                    ),
                  ),

                ]),

              ]),
            ),
            const SizedBox(height: 20),

            CustomButtonWidget(
              buttonText: 'verify'.tr,
              isLoading: forgotPasswordController.isLoading,
              onPressed: forgotPasswordController.verificationCode.length != 6 ? null : () {
                if(widget.firebaseSession != null) {
                  forgotPasswordController.verifyFirebaseOtp(phoneNumber: _number!, session: widget.firebaseSession!, otp: forgotPasswordController.verificationCode).then((value) {
                    if(value.isSuccess) {
                      Get.toNamed(RouteHelper.getResetPasswordRoute(_number, forgotPasswordController.verificationCode, 'reset-password'));
                    }
                  });
                } else {
                  forgotPasswordController.verifyToken(_number).then((value) {
                    if(value.isSuccess) {
                      Get.toNamed(RouteHelper.getResetPasswordRoute(_number, forgotPasswordController.verificationCode, 'reset-password'));
                    }else {
                      setState(() {
                        _isError = true;
                      });
                      showCustomSnackBar(value.message);
                    }
                  });
                }
              },
            ),

          ]);
        })),
      ))),
    );
  }
}
