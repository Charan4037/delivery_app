import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_drop_down_button.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/features/address/controllers/address_controller.dart';
import 'package:sixam_mart_delivery/features/language/controllers/language_controller.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/auth/domain/models/delivery_man_body_model.dart';
import 'package:sixam_mart_delivery/helper/custom_validator_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_text_field_widget.dart';
import 'package:sixam_mart_delivery/features/auth/widgets/pass_view_widget.dart';

class DmRegistrationScreen extends StatefulWidget {
  const DmRegistrationScreen({super.key});

  @override
  State<DmRegistrationScreen> createState() => _DmRegistrationScreenState();
}

class _DmRegistrationScreenState extends State<DmRegistrationScreen> {

  final TextEditingController _fNameController = TextEditingController();
  final TextEditingController _lNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _referTextController = TextEditingController();
  final TextEditingController _identityNumberController = TextEditingController();

  final FocusNode _fNameNode = FocusNode();
  final FocusNode _lNameNode = FocusNode();
  final FocusNode _emailNode = FocusNode();
  final FocusNode _phoneNode = FocusNode();
  final FocusNode _passwordNode = FocusNode();
  final FocusNode _confirmPasswordNode = FocusNode();
  final FocusNode _identityNumberNode = FocusNode();

  String? _countryDialCode;
  bool isRideActive = AppConstants.appMode == AppMode.ride;

  @override
  void initState() {
    super.initState();
    _countryDialCode = CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).dialCode;
    Get.find<AuthController>().resetDmRegistrationData();
    Get.find<AddressController>().resetSelectedDeliveryZone();
    Get.find<AddressController>().getZoneList();
    Get.find<AuthController>().getVehicleList();
  }

  @override
  void dispose() {
    _fNameController.dispose();
    _lNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _referTextController.dispose();
    _identityNumberController.dispose();
    _fNameNode.dispose();
    _lNameNode.dispose();
    _emailNode.dispose();
    _phoneNode.dispose();
    _passwordNode.dispose();
    _confirmPasswordNode.dispose();
    _identityNumberNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async{
        if(Get.find<AuthController>().dmStatus != 0.4 && !didPop) {
          Get.find<AuthController>().dmStatusChange(0.4);
        }else{
          Future.delayed(const Duration(milliseconds: 0), () {
            Get.offAllNamed(RouteHelper.getSignInRoute());
          });
        }
      },
      child: Scaffold(
        backgroundColor: t.page,

        appBar: CustomAppBarWidget(
          title: isRideActive ? "rider_registration".tr : 'delivery_man_registration'.tr,
          onBackPressed: () async {
            if(Get.find<AuthController>().dmStatus != 0.4){
              Get.find<AuthController>().dmStatusChange(0.4);
            }else{
              Get.back();
            }
          },
        ),

        body: GetBuilder<AuthController>(builder: (authController) {
          return GetBuilder<AddressController>(builder: (addressController) {

            var config = Get.find<SplashController>().configModel;
            bool isRiderReferralActive = config?.riderReferralData?.referalStatus ?? false;
            bool isDmReferralActive = config?.dmReferralData?.referalStatus ?? false;

            return Column(children: [

              /// two segments, one per step (about you, then setup and identity)
              _buildStepProgress(t, authController.dmStatus),

              Expanded(child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                    Visibility(
                      visible: authController.dmStatus == 0.4,
                      child: Column( crossAxisAlignment: CrossAxisAlignment.start, children: [

                        FlowSectionTitle(text: 'basic_information'.tr),
                        FlowCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(children: [
                            CustomTextFieldWidget(
                              labelText: 'first_name'.tr,
                              hintText: 'ex_jhon'.tr,
                              isRequired: true,
                              controller: _fNameController,
                              capitalization: TextCapitalization.words,
                              inputType: TextInputType.name,
                              focusNode: _fNameNode,
                              nextFocus: _lNameNode,
                            ),
                            const SizedBox(height: 18),

                            CustomTextFieldWidget(
                              labelText: 'last_name'.tr,
                              hintText: 'ex_doe'.tr,
                              isRequired: true,
                              controller: _lNameController,
                              capitalization: TextCapitalization.words,
                              inputType: TextInputType.name,
                              focusNode: _lNameNode,
                              nextFocus: _emailNode,
                            ),
                            const SizedBox(height: 18),

                            CustomTextFieldWidget(
                              labelText: 'email'.tr,
                              hintText: 'enter_email'.tr,
                              controller: _emailController,
                              focusNode: _emailNode,
                              nextFocus: _phoneNode,
                              isRequired: true,
                              inputType: TextInputType.emailAddress,
                            ),
                          ]),
                        ),
                        const SizedBox(height: 20),

                        FlowSectionTitle(text: 'account_information'.tr),
                        FlowCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(children: [
                            CustomTextFieldWidget(
                              labelText: 'phone'.tr,
                              hintText: 'xxx-xxx-xxxxx'.tr,
                              isRequired: true,
                              controller: _phoneController,
                              focusNode: _phoneNode,
                              nextFocus: _passwordNode,
                              inputType: TextInputType.phone,
                              isPhone: true,
                              onCountryChanged: (CountryCode countryCode) {
                                _countryDialCode = countryCode.dialCode;
                              },
                              countryDialCode: _countryDialCode != null ? CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).code
                                  : Get.find<LocalizationController>().locale.countryCode,
                            ),
                            const SizedBox(height: 18),

                            CustomTextFieldWidget(
                              labelText: 'password'.tr,
                              hintText: 'eight_characters'.tr,
                              isRequired: true,
                              controller: _passwordController,
                              focusNode: _passwordNode,
                              nextFocus: _confirmPasswordNode,
                              inputType: TextInputType.visiblePassword,
                              prefixIcon: Icons.lock_outline_rounded,
                              iconSize: 22,
                              isPassword: true,
                              onChanged: (value){
                                if(value != null && value.isNotEmpty){
                                  if(!authController.showPassView){
                                    authController.showHidePass();
                                  }
                                  authController.validPassCheck(value);
                                }else{
                                  if(authController.showPassView){
                                    authController.showHidePass();
                                  }
                                }
                              },
                            ),

                            authController.showPassView ? const Align(alignment: Alignment.centerLeft, child: PassViewWidget()) : const SizedBox(),
                            const SizedBox(height: 18),

                            CustomTextFieldWidget(
                              labelText: 'confirm_password'.tr,
                              hintText: 're_enter_your_password'.tr,
                              isRequired: true,
                              controller: _confirmPasswordController,
                              focusNode: _confirmPasswordNode,
                              inputAction: TextInputAction.done,
                              inputType: TextInputType.visiblePassword,
                              prefixIcon: Icons.lock_outline_rounded,
                              iconSize: 22,
                              isPassword: true,
                            ),
                          ]),
                        ),
                        const SizedBox(height: 20),

                        /// the profile picture: a dashed green box to tap
                        FlowCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                            _requiredTitle(t, 'profile_picture'.tr),
                            const SizedBox(height: 4),

                            Text('image_format_and_ratio_for_profile'.tr, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.3, color: t.textMuted)),
                            const SizedBox(height: 16),

                            Align(alignment: Alignment.center, child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => authController.pickDmImageForRegistration(true, false),
                              child: DottedBorder(
                                options: RoundedRectDottedBorderOptions(
                                  color: t.brand,
                                  strokeWidth: 1.2,
                                  strokeCap: StrokeCap.butt,
                                  dashPattern: const [6, 5],
                                  padding: const EdgeInsets.all(0),
                                  radius: const Radius.circular(16),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: authController.pickedImage != null ? GetPlatform.isWeb ? Image.network(
                                    authController.pickedImage!.path, width: 120, height: 120, fit: BoxFit.cover,
                                  ) : Image.file(
                                    File(authController.pickedImage!.path), width: 120, height: 120, fit: BoxFit.cover,
                                  ) : Container(
                                    width: 120, height: 120,
                                    color: _pickerFill(t),
                                    padding: const EdgeInsets.all(8),
                                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

                                      CustomAssetImageWidget(image: Images.pictureIcon, height: 30, width: 30, color: t.brand),
                                      const SizedBox(height: 8),

                                      Text(
                                        'click_to_add'.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
                                        style: robotoMedium.copyWith(color: t.brandDark, fontSize: 12.5), textAlign: TextAlign.center,
                                      ),

                                    ]),
                                  ),
                                ),
                              ),
                            )),

                          ]),
                        ),

                      ]),
                    ),

                    Visibility(
                      visible: authController.dmStatus != 0.4,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                        FlowSectionTitle(text: 'setup'.tr),
                        FlowCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(children: [

                            addressController.zoneList != null ? _floatingLabel(
                              t, 'select_delivery_zone'.tr,
                              CustomDropdownButton(
                                hintText: 'select_delivery_zone'.tr,
                                borderRadius: 14,
                                dropdownMenuItems: addressController.zoneList!.map((zone) => DropdownMenuItem<String>(
                                  value: zone.id.toString(),
                                  child: Text(zone.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(color: t.text, fontSize: 14)),
                                )).toList(),
                                selectedValue: addressController.selectedDeliveryZoneId,
                                onChanged: (value) {
                                  addressController.setSelectedDeliveryZone(zoneId: value);
                                },
                              ),
                            ) : _dropdownShimmer(),

                            SizedBox(height: isRideActive ? 0: 18),

                            isRideActive ? const SizedBox() : authController.vehicleIds != null ? _floatingLabel(
                              t, 'select_vehicle_type'.tr,
                              CustomDropdownButton(
                                hintText: 'select_vehicle_type'.tr,
                                borderRadius: 14,
                                dropdownMenuItems: authController.vehicles!.map((vehicle) => DropdownMenuItem<String>(
                                  value: vehicle.id.toString(),
                                  child: Text(vehicle.type ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(color: t.text, fontSize: 14)),
                                )).toList(),
                                selectedValue: authController.selectedVehicleId,
                                onChanged: (value) {
                                  authController.setSelectedVehicleType(vehicleId: value);
                                },
                              ),
                            ) : _dropdownShimmer(),

                            if(!isRideActive) Padding(
                              padding: const EdgeInsets.only(top: 18),
                              child: _floatingLabel(
                                t, 'select_delivery_type'.tr,
                                CustomDropdownButton(
                                  hintText: 'select_delivery_type'.tr,
                                  borderRadius: 14,
                                  items: authController.dmTypeList,
                                  selectedValue: authController.selectedDmType,
                                  onChanged: (value) {
                                    authController.setSelectedDmType(value);
                                  },
                                ),
                              ),
                            ),

                            ((isRideActive && isRiderReferralActive) || ( !isRideActive && isDmReferralActive && authController.selectedDmType == 'freelancer')) ? Padding(
                              padding: const EdgeInsets.only(top: 18),
                              child: CustomTextFieldWidget(
                                hintText: 'Ex: SPECIAL2025',
                                labelText: 'referral_code'.tr,
                                controller: _referTextController,
                                inputAction: TextInputAction.done,
                              ),
                            ) : const SizedBox(),

                          ]),
                        ),
                        const SizedBox(height: 20),

                        FlowSectionTitle(text: 'identity_information'.tr),
                        FlowCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(children: [

                            _floatingLabel(
                              t, 'select_identity_type'.tr,
                              CustomDropdownButton(
                                hintText: 'select_identity_type'.tr,
                                borderRadius: 14,
                                items: authController.identityTypeList,
                                selectedValue: authController.selectedIdentityType,
                                onChanged: (value) {
                                  authController.setSelectedIdentityType(value);
                                },
                              ),
                            ),
                            const SizedBox(height: 18),

                            CustomTextFieldWidget(
                              hintText: 'Ex: xxx-xxxx-xxxxx',
                              labelText: authController.selectedIdentityType != null ? '${authController.selectedIdentityType?.tr} ${'number'.tr}' : 'identity_number'.tr,
                              controller: _identityNumberController,
                              focusNode: _identityNumberNode,
                              inputAction: TextInputAction.done,
                              isRequired: true,
                            ),
                          ]),
                        ),
                        const SizedBox(height: 20),

                        /// the identity pictures: dashed green "add" box, and the added pictures with a delete button
                        FlowCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                            _requiredTitle(t, 'identity_image'.tr),
                            const SizedBox(height: 4),

                            Text('image_format_and_ratio_for_profile'.tr, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.3, color: t.textMuted)),
                            const SizedBox(height: 16),

                            Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 220),
                                child: GridView.builder(
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 1, mainAxisExtent: 130,
                                    mainAxisSpacing: 10, crossAxisSpacing: 10,
                                  ),
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  itemCount: authController.pickedIdentities.length + 1,
                                  itemBuilder: (context, index) {

                                    XFile? file = index == authController.pickedIdentities.length ? null : authController.pickedIdentities[index];

                                    if(index == authController.pickedIdentities.length) {
                                      return InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () {
                                          if((authController.pickedIdentities.length) < 6) {
                                            authController.pickDmImageForRegistration(false, false);
                                          }else {
                                            showCustomSnackBar('maximum_image_limit_is_6'.tr);
                                          }
                                        },
                                        child: DottedBorder(
                                          options: RoundedRectDottedBorderOptions(
                                            radius: const Radius.circular(16),
                                            dashPattern: const [6, 5],
                                            strokeWidth: 1.2,
                                            color: t.brand,
                                          ),
                                          child: Container(
                                            height: 130, width: double.infinity,
                                            padding: const EdgeInsets.symmetric(horizontal: 8),
                                            decoration: BoxDecoration(color: _pickerFill(t), borderRadius: BorderRadius.circular(16)),
                                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

                                              CustomAssetImageWidget(image: Images.pictureIcon, height: 34, width: 34, color: t.brand),
                                              const SizedBox(height: 10),

                                              Text(
                                                'upload_identity_image'.tr, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                                                style: robotoMedium.copyWith(fontSize: 12.5, height: 1.3, color: t.brandDark),
                                              ),

                                            ]),
                                          ),
                                        ),
                                      );
                                    }
                                    return DottedBorder(
                                      options: RoundedRectDottedBorderOptions(
                                        radius: const Radius.circular(16),
                                        dashPattern: const [6, 5],
                                        strokeWidth: 1.2,
                                        color: t.tileBorder,
                                      ),
                                      child: SizedBox(
                                        width: double.infinity, height: 130,
                                        child: Stack(children: [

                                          Positioned.fill(child: ClipRRect(
                                            borderRadius: BorderRadius.circular(16),
                                            child: GetPlatform.isWeb ? Image.network(
                                              file!.path, fit: BoxFit.cover,
                                            ) : Image.file(
                                              File(file!.path), fit: BoxFit.cover,
                                            ),
                                          )),

                                          /// round delete button on the picture
                                          Positioned(
                                            right: 8, top: 8,
                                            child: InkWell(
                                              borderRadius: BorderRadius.circular(20),
                                              onTap: () {
                                                authController.removeIdentityImage(index);
                                              },
                                              child: Container(
                                                height: 32, width: 32,
                                                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black.withValues(alpha: 0.55)),
                                                child: const Icon(Icons.delete_outline_rounded, size: 19, color: Colors.white),
                                              ),
                                            ),
                                          ),

                                        ]),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),

                          ]),
                        ),

                      ]),
                    ),

                  ]),
                )),
              )),

              FlowActionBar(
                child: Center(heightFactor: 1, child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: CustomButtonWidget(
                    buttonText: authController.dmStatus == 0.4 ? 'next'.tr : 'submit'.tr,
                    isLoading: authController.isLoading,
                    onPressed: !authController.acceptTerms ? null : () async {

                      String fName = _fNameController.text.trim();
                      String lName = _lNameController.text.trim();
                      String email = _emailController.text.trim();
                      String phone = _phoneController.text.trim();
                      String password = _passwordController.text.trim();
                      String confirmPass = _confirmPasswordController.text.trim();
                      String identityNumber = _identityNumberController.text.trim();

                      String numberWithCountryCode = _countryDialCode! + phone;
                      PhoneValid phoneValid = await CustomValidator.isPhoneValid(numberWithCountryCode);
                      numberWithCountryCode = phoneValid.phone;

                      String type = AppConstants.appMode == AppMode.delivery ? AppConstants.isDelivery : AppConstants.isRide;

                      if(authController.dmStatus == 0.4){
                        if(fName.isEmpty) {
                          showCustomSnackBar('enter_delivery_man_first_name'.tr);
                        }else if(lName.isEmpty) {
                          showCustomSnackBar('enter_delivery_man_last_name'.tr);
                        }else if(email.isEmpty) {
                          showCustomSnackBar('enter_delivery_man_email_address'.tr);
                        }else if(!GetUtils.isEmail(email)) {
                          showCustomSnackBar('enter_a_valid_email_address'.tr);
                        }else if(phone.isEmpty) {
                          showCustomSnackBar('enter_delivery_man_phone_number'.tr);
                        }else if(!phoneValid.isValid) {
                          showCustomSnackBar('enter_a_valid_phone_number'.tr);
                        }else if(password.isEmpty) {
                          showCustomSnackBar('enter_password_for_delivery_man'.tr);
                        }else if(!authController.spatialCheck || !authController.lowercaseCheck || !authController.uppercaseCheck || !authController.numberCheck || !authController.lengthCheck) {
                          showCustomSnackBar('provide_valid_password'.tr);
                        }else if(password != confirmPass) {
                          showCustomSnackBar('password_does_not_matched'.tr);
                        }else if(authController.pickedImage == null) {
                          showCustomSnackBar('pick_delivery_man_profile_image'.tr);
                        }else {
                          authController.dmStatusChange(0.8);
                        }
                      }else{
                        if(authController.selectedDmTypeId == null && !isRideActive) {
                          showCustomSnackBar('select_delivery_type'.tr);
                        }else if(addressController.selectedDeliveryZoneId == null){
                          showCustomSnackBar('select_delivery_zone'.tr);
                        }else if(authController.selectedVehicleId == null && !isRideActive){
                          showCustomSnackBar('select_vehicle_type'.tr);
                        }else if(authController.selectedIdentityType == null){
                          showCustomSnackBar('select_identity_type'.tr);
                        }else if(identityNumber.isEmpty) {
                          showCustomSnackBar('enter_delivery_man_identity_number'.tr);
                        }else if(authController.pickedIdentities.isEmpty) {
                          showCustomSnackBar('please_upload_identity_image'.tr);
                        }else {
                          String earningType = isRideActive ? '1' : authController.selectedDmTypeId!;

                          authController.registerDeliveryMan(DeliveryManBodyModel(
                            fName: fName, lName: lName, password: password, phone: numberWithCountryCode, email: email,
                            identityNumber: identityNumber, identityType: authController.selectedIdentityType,
                            earning: earningType, zoneId: addressController.selectedDeliveryZoneId,
                            vehicleId: authController.selectedVehicleId, referCode: _referTextController.text,
                            type: type
                          ));
                        }
                      }
                    },
                  ),
                )),
              ),

            ]);
          });
        }),
      ),
    );
  }

  /// The strip under the app bar: one green segment for step 1, and a second one lit when step 2 is reached.
  Widget _buildStepProgress(ProfileTokens t, double dmStatus) {
    const int stepCount = 2;
    final int currentIndex = dmStatus == 0.4 ? 0 : 1;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      decoration: BoxDecoration(color: t.card, border: Border(bottom: BorderSide(color: t.cardBorder))),
      child: Row(children: List.generate(stepCount, (int index) {
        return Expanded(child: Container(
          height: 6,
          margin: EdgeInsets.only(right: index == stepCount - 1 ? 0 : 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            color: index <= currentIndex ? t.brand : t.tileBg,
          ),
        ));
      })),
    );
  }

  /// A bold card title with the red star of a required field.
  Widget _requiredTitle(ProfileTokens t, String text) {
    return Text.rich(TextSpan(children: [
      TextSpan(text: text, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
      TextSpan(text: ' *', style: robotoRegular.copyWith(fontSize: 15, color: Theme.of(context).colorScheme.error)),
    ]));
  }

  /// The soft green fill inside a dashed "add a picture" box.
  Color _pickerFill(ProfileTokens t) => t.dark ? t.brand.withValues(alpha: 0.08) : const Color(0xFFF1F9F4);

  /// A dropdown with its small label sitting on the top border, like the text fields.
  Widget _floatingLabel(ProfileTokens t, String label, Widget child) {
    return Stack(clipBehavior: Clip.none, children: [
      child,

      Positioned(
        left: 12, top: -9, right: 12,
        child: Align(alignment: Alignment.centerLeft, child: Container(
          color: t.card,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: label, style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted)),
              TextSpan(text: ' *', style: robotoRegular.copyWith(fontSize: 12, color: Theme.of(context).colorScheme.error)),
            ]),
            maxLines: 1, overflow: TextOverflow.ellipsis,
          ),
        )),
      ),
    ]);
  }

  /// The grey shimmer bar shown while the zones or vehicles are still loading.
  Widget _dropdownShimmer() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Shimmer(
        child: Container(height: 50, color: Theme.of(context).shadowColor),
      ),
    );
  }
}
