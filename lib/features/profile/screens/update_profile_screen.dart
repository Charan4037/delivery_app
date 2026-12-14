import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/profile/domain/models/profile_model.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {

  final FocusNode _firstNameFocus = FocusNode();
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if(Get.find<ProfileController>().profileModel == null) {
      Get.find<ProfileController>().getProfile();
    }
    Get.find<ProfileController>().initData();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      /// the green top sits under the status bar, so its icons stay white
      value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light, statusBarBrightness: Brightness.dark),
      child: Scaffold(
        backgroundColor: t.page,
        body: GetBuilder<ProfileController>(builder: (profileController) {

          if(profileController.profileModel != null && _firstNameController.text.isEmpty) {
            _firstNameController.text = profileController.profileModel!.fName ?? '';
            _lastNameController.text = profileController.profileModel!.lName ?? '';
            _phoneController.text = profileController.profileModel!.phone ?? '';
            _emailController.text = profileController.profileModel!.email ?? '';
          }

          if(profileController.profileModel == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final String fullName = '${profileController.profileModel!.fName ?? ''} ${profileController.profileModel!.lName ?? ''}'.trim();
          final String initials = ((profileController.profileModel!.fName ?? '').isNotEmpty ? profileController.profileModel!.fName![0] : '')
              + ((profileController.profileModel!.lName ?? '').isNotEmpty ? profileController.profileModel!.lName![0] : '');

          return Column(children: [

            Expanded(child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(children: [

                /// the deep-green top: back button and title, the round photo with its camera, the name
                _Header(
                  title: 'edit_profile'.tr, name: fullName,
                  hint: 'tap_the_camera_to_change_your_photo'.tr,
                  onBack: () => Get.back(),
                  avatar: GestureDetector(
                    onTap: () => profileController.pickImage(),
                    child: SizedBox(height: 104, width: 106, child: Stack(clipBehavior: Clip.none, children: [

                      Container(
                        height: 104, width: 104,
                        decoration: BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle,
                          border: Border.all(color: t.page, width: 4),
                        ),
                        child: ClipOval(child: _avatarImage(profileController, initials)),
                      ),

                      Positioned(
                        right: -4, bottom: -2,
                        child: Container(
                          height: 44, width: 44,
                          decoration: BoxDecoration(
                            color: t.dark ? const Color(0xFF4CC38A) : t.brand, shape: BoxShape.circle,
                            border: Border.all(color: t.page, width: 3),
                          ),
                          child: Icon(Icons.photo_camera_outlined, size: 20, color: t.dark ? const Color(0xFF04140B) : Colors.white),
                        ),
                      ),

                    ])),
                  ),
                ),

                /// the details
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                  child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                    decoration: BoxDecoration(
                      color: t.dark ? const Color(0xFF1B2620) : t.card, borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: t.dark ? const Color(0xFF2A3A30) : t.cardBorder),
                      boxShadow: t.cardShadow,
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                      /// first and last name side by side (one under the other on a very narrow screen)
                      LayoutBuilder(builder: (context, box) {
                        final Widget first = _Field(
                          label: 'first_name'.tr, controller: _firstNameController, focusNode: _firstNameFocus, nextFocus: _lastNameFocus,
                          keyboardType: TextInputType.name, capitalization: TextCapitalization.words,
                        );
                        final Widget last = _Field(
                          label: 'last_name'.tr, controller: _lastNameController, focusNode: _lastNameFocus, nextFocus: _emailFocus,
                          keyboardType: TextInputType.name, capitalization: TextCapitalization.words,
                        );
                        if(box.maxWidth < 260) {
                          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [first, const SizedBox(height: 16), last]);
                        }
                        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: first), const SizedBox(width: 12), Expanded(child: last)]);
                      }),
                      const SizedBox(height: 16),

                      _Field(
                        label: 'email'.tr, controller: _emailController, focusNode: _emailFocus,
                        keyboardType: TextInputType.emailAddress, action: TextInputAction.done,
                      ),
                      const SizedBox(height: 16),

                      /// the phone number is the login: shown, but locked
                      _Field(
                        label: 'phone'.tr, controller: _phoneController, focusNode: _phoneFocus,
                        keyboardType: TextInputType.phone, locked: true,
                        note: 'your_phone_number_is_your_login_and_cant_be_changed'.tr,
                      ),

                    ]),
                  ))),
                ),

              ]),
            )),

            /// the save button waits at the bottom, above the keyboard
            Container(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 14 + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(color: t.page, border: Border(top: BorderSide(color: t.dark ? const Color(0xFF1E2B23) : t.divider))),
              child: Center(child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: _SaveButton(
                  label: 'save_changes'.tr, loading: profileController.isLoading,
                  onTap: () => _updateProfile(profileController),
                ),
              )),
            ),

          ]);
        }),
      ),
    );
  }

  /// The photo he just picked, else his picture from the server, else his initials on white.
  Widget _avatarImage(ProfileController profileController, String initials) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Widget initialsView = Center(child: Text(
      initials.toUpperCase(), maxLines: 1,
      style: robotoBold.copyWith(fontSize: 34, color: const Color(0xFF146B3A)),
    ));

    if(profileController.pickedFile != null) {
      return GetPlatform.isWeb
          ? Image.network(profileController.pickedFile!.path, width: 96, height: 96, fit: BoxFit.cover)
          : Image.file(File(profileController.pickedFile!.path), width: 96, height: 96, fit: BoxFit.cover);
    }
    final String url = profileController.profileModel?.imageFullUrl ?? '';
    if(url.isEmpty) {
      return ColoredBox(color: t.dark ? Colors.white : Colors.white, child: initialsView);
    }
    return CachedNetworkImage(
      imageUrl: url, width: 96, height: 96, fit: BoxFit.cover,
      placeholder: (context, _) => initialsView,
      errorWidget: (context, url, error) => initialsView,
    );
  }

  void _updateProfile(ProfileController profileController) async {
    String firstName = _firstNameController.text.trim();
    String lastName = _lastNameController.text.trim();
    String email = _emailController.text.trim();
    String phoneNumber = _phoneController.text.trim();
    if (profileController.profileModel!.fName == firstName &&
        profileController.profileModel!.lName == lastName && profileController.profileModel!.phone == phoneNumber &&
        profileController.profileModel!.email == _emailController.text && profileController.pickedFile == null) {
      showCustomSnackBar('change_something_to_update'.tr);
    }else if (firstName.isEmpty) {
      showCustomSnackBar('enter_your_first_name'.tr);
    }else if (lastName.isEmpty) {
      showCustomSnackBar('enter_your_last_name'.tr);
    }else if (email.isEmpty) {
      showCustomSnackBar('enter_email_address'.tr);
    }else if (!GetUtils.isEmail(email)) {
      showCustomSnackBar('enter_a_valid_email_address'.tr);
    }else if (phoneNumber.isEmpty) {
      showCustomSnackBar('enter_phone_number'.tr);
    }else if (phoneNumber.length < 6) {
      showCustomSnackBar('enter_a_valid_phone_number'.tr);
    } else {
      ProfileModel updatedUser = ProfileModel(fName: firstName, lName: lastName, email: email, phone: phoneNumber);
      profileController.updateUserInfo(updatedUser, Get.find<AuthController>().getUserToken()).then((isSuccess) async {
        if(isSuccess){
          await profileController.getProfile();
        }
      });
    }
  }
}

/// The deep-green top of the page, with rounded bottom corners.
class _Header extends StatelessWidget {
  final String title;
  final String name;
  final String hint;
  final VoidCallback onBack;
  final Widget avatar;
  const _Header({required this.title, required this.name, required this.hint, required this.onBack, required this.avatar});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 16, 16, 22),
      decoration: BoxDecoration(
        color: t.dark ? const Color(0xFF123824) : null,
        gradient: t.dark ? null : const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF135B33), Color(0xFF2A9849)]),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(children: [

        Row(children: [
          Semantics(
            button: true, label: 'back'.tr,
            child: Material(
              color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: onBack, borderRadius: BorderRadius.circular(14),
                child: const SizedBox(height: 44, width: 44, child: Icon(Icons.chevron_left_rounded, size: 28, color: Colors.white)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 20, color: Colors.white))),
        ]),
        const SizedBox(height: 20),

        avatar,
        const SizedBox(height: 12),

        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 18, color: Colors.white)),
        const SizedBox(height: 2),
        Text(hint, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 13, color: Colors.white.withValues(alpha: 0.78))),

      ]),
    );
  }
}

/// A label above a rounded field. A [locked] field is dashed and dimmed, with a lock, and cannot be edited.
class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? nextFocus;
  final TextInputType keyboardType;
  final TextCapitalization capitalization;
  final TextInputAction? action;
  final bool locked;
  final String? note;
  const _Field({
    required this.label, required this.controller, required this.focusNode, this.nextFocus, required this.keyboardType,
    this.capitalization = TextCapitalization.none, this.action, this.locked = false, this.note,
  });

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color border = t.dark ? const Color(0xFF2E3E34) : const Color(0xFFD3DCD6);
    final Color fill = locked ? (t.dark ? const Color(0xFF17201B) : const Color(0xFFEEF1EF)) : (t.dark ? const Color(0xFF111915) : const Color(0xFFF7F9F8));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13, color: t.textSecondary)),
      const SizedBox(height: 6),

      SizedBox(height: 52, child: CustomPaint(
        foregroundPainter: locked ? _DashedBorderPainter(color: border, radius: 14) : null,
        child: TextField(
          controller: controller, focusNode: focusNode, readOnly: locked, enabled: true,
          expands: true, maxLines: null, minLines: null, textAlignVertical: TextAlignVertical.center,
          keyboardType: keyboardType, textCapitalization: capitalization,
          textInputAction: action ?? (nextFocus != null ? TextInputAction.next : TextInputAction.done),
          onSubmitted: (_) {
            if(nextFocus != null) {
              FocusScope.of(context).requestFocus(nextFocus);
            }
          },
          cursorColor: t.brand,
          style: robotoRegular.copyWith(fontSize: 16, color: locked ? t.textMuted : t.text),
          decoration: InputDecoration(
            filled: true, fillColor: fill, isDense: true,
            contentPadding: EdgeInsets.fromLTRB(14, 0, locked ? 44 : 14, 0),
            suffixIcon: locked ? Padding(padding: const EdgeInsetsDirectional.only(end: 14), child: Icon(Icons.lock_outline_rounded, size: 20, color: t.textMuted)) : null,
            suffixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 20),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: locked ? BorderSide.none : BorderSide(color: border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: t.brand, width: 1.6)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: border)),
          ),
        ),
      )),

      if(note != null) ...[
        const SizedBox(height: 6),
        Text(note!, style: robotoRegular.copyWith(fontSize: 12, height: 1.35, color: t.textMuted)),
      ],

    ]);
  }
}

/// A dashed rounded outline (the locked phone field).
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.2;
    final Path path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for(final metric in path.computeMetrics()) {
      double distance = 0;
      while(distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 5), paint);
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) => old.color != color || old.radius != radius;
}

/// The big save button: solid green (a soft mint with dark text in dark mode), 54 high.
class _SaveButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onTap;
  const _SaveButton({required this.label, required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final Color fg = t.dark ? const Color(0xFF04140B) : Colors.white;
    final BorderRadius r = BorderRadius.circular(16);

    return Container(
      height: 54,
      decoration: BoxDecoration(
        borderRadius: r,
        color: t.dark ? const Color(0xFF4CC38A) : null,
        gradient: t.dark ? null : const LinearGradient(colors: [Color(0xFF2A9849), Color(0xFF1B7A3F)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x401F7A45), blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: loading ? null : onTap, borderRadius: r,
          child: Center(child: loading
              ? SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg))
              : Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, color: fg))),
        ),
      ),
    );
  }
}
