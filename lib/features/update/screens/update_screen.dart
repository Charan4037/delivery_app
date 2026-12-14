import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// Shown instead of the app when the installed version is older than the minimum the admin has set ([isUpdate] true), and - with the
/// same look - when the app is in maintenance mode ([isUpdate] false).
///
///            (  glowing disc with a rocket, rings pulsing  )
///                          Update
///              Your app is deprecated
///        [        Update now        ]   <- stays at the bottom
///
/// In maintenance mode the disc holds an hourglass, the admin's message is shown and, if the admin allows it, a card with the
/// phone number and e-mail to contact. Everything slides / fades in one after the other; the icon floats and the rings keep pulsing.
class UpdateScreen extends StatefulWidget {
  final bool isUpdate;
  const UpdateScreen({super.key, required this.isUpdate});

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen> with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..forward();
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat();

  @override
  void dispose() {
    _enter.dispose();
    _loop.dispose();
    super.dispose();
  }

  /// One part of the page, coming in during [from]..[to] of the entrance: fades in while rising a little.
  Widget _appear({required double from, required double to, required Widget child, double rise = 22}) {
    final Animation<double> curve = CurvedAnimation(parent: _enter, curve: Interval(from, to, curve: Curves.easeOutCubic));
    return AnimatedBuilder(
      animation: curve,
      child: child,
      builder: (context, child) => Opacity(
        opacity: curve.value.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, (1 - curve.value) * rise), child: child),
      ),
    );
  }

  Future<void> _updateNow() async {
    String? appUrl = 'https://google.com';

    if(GetPlatform.isAndroid) {
      appUrl = Get.find<SplashController>().configModel!.appUrlAndroid;
    }else if(GetPlatform.isIOS) {
      appUrl = Get.find<SplashController>().configModel!.appUrlIos;
    }
    if(await canLaunchUrlString(appUrl!)) {
      launchUrlString(appUrl, mode: LaunchMode.externalApplication);
    }else {
      showCustomSnackBar('${'can_not_launch'.tr} $appUrl');
    }
  }

  Future<void> _open(String address) async {
    if(await canLaunchUrlString(address)) {
      launchUrlString(address, mode: LaunchMode.externalApplication);
    }else {
      showCustomSnackBar('${'can_not_launch'.tr} ${address.split(':').last}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final ThemeData theme = Theme.of(context);
    final Color green = theme.primaryColor;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: t.dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: t.dark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: t.dark ? Brightness.light : Brightness.dark,
      ),
      child: GetBuilder<SplashController>(builder: (splashController) {
        final config = splashController.configModel;
        final String title = widget.isUpdate
            ? 'update'.tr
            : (config?.maintenanceModeData?.maintenanceMessageSetup?.maintenanceMessage ?? 'we_re_cooking_up_something_special'.tr);
        final String message = widget.isUpdate
            ? 'your_app_is_deprecated'.tr
            : (config?.maintenanceModeData?.maintenanceMessageSetup?.messageBody ?? 'maintenance_message'.tr);
        final bool showPhone = config?.maintenanceModeData?.maintenanceMessageSetup?.businessNumber == 1 && (config?.phone ?? '').isNotEmpty;
        final bool showEmail = config?.maintenanceModeData?.maintenanceMessageSetup?.businessEmail == 1 && (config?.email ?? '').isNotEmpty;

        return Scaffold(
          backgroundColor: t.page,
          body: Stack(children: [

            /// a soft green glow at the top
            Positioned(top: 0, left: 0, right: 0, height: MediaQuery.sizeOf(context).height * 0.55, child: DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [green.withValues(alpha: t.dark ? 0.22 : 0.14), green.withValues(alpha: 0)],
              )),
            )),

            SafeArea(
              child: Column(children: [

                Expanded(child: Center(child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [

                      _appear(from: 0.0, to: 0.5, rise: 0, child: ScaleTransition(
                        scale: Tween<double>(begin: 0.6, end: 1).animate(CurvedAnimation(parent: _enter, curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack))),
                        child: _Hero(loop: _loop, color: green, dark: t.dark, icon: widget.isUpdate ? Icons.rocket_launch_rounded : Icons.hourglass_top_rounded),
                      )),
                      const SizedBox(height: 30),

                      _appear(from: 0.25, to: 0.6, child: Text(
                        title, textAlign: TextAlign.center,
                        style: robotoBold.copyWith(fontSize: 25, height: 1.25, color: t.text),
                      )),
                      const SizedBox(height: 12),

                      _appear(from: 0.35, to: 0.7, child: Text(
                        message, textAlign: TextAlign.center,
                        style: robotoRegular.copyWith(fontSize: 15, height: 1.5, color: t.textMuted),
                      )),

                      if(!widget.isUpdate && (showPhone || showEmail)) ...[
                        const SizedBox(height: 26),
                        _appear(from: 0.45, to: 0.8, child: _ContactCard(
                          phone: showPhone ? config?.phone : null, email: showEmail ? config?.email : null,
                          onPhone: () => _open('tel:${config?.phone}'), onEmail: () => _open('mailto:${config?.email}'),
                        )),
                      ],
                    ]),
                  ),
                ))),

                /// bottom: the button
                if(widget.isUpdate)
                  _appear(from: 0.6, to: 1.0, rise: 40, child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 6, 24, 22),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: _UpdateButton(label: 'update_now'.tr, color: green, onTap: _updateNow, loop: _loop),
                    ),
                  ))
                else
                  const SizedBox(height: 14),
              ]),
            ),
          ]),
        );
      }),
    );
  }
}

/// The picture on top: a glowing disc with an icon that floats up and down, rings that spread out and fade, and a few sparkles.
class _Hero extends StatelessWidget {
  final Animation<double> loop;
  final Color color;
  final bool dark;
  final IconData icon;
  const _Hero({required this.loop, required this.color, required this.dark, required this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230, height: 230,
      child: AnimatedBuilder(
        animation: loop,
        builder: (context, _) {
          final double t = loop.value;
          final double float = math.sin(t * 2 * math.pi) * 6;

          Widget ring(double offset) {
            final double p = (t + offset) % 1.0;
            return Opacity(
              opacity: (1 - p) * 0.4,
              child: Container(
                width: 120 + 110 * p, height: 120 + 110 * p,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 2)),
              ),
            );
          }

          Widget sparkle(double dx, double dy, double size, double phase) {
            final double p = (t * 2 + phase) % 1.0;
            final double glow = math.sin(p * math.pi);
            return Positioned(
              left: 115 + dx - size / 2, top: 115 + dy - size / 2,
              child: Opacity(opacity: glow, child: Transform.scale(scale: 0.5 + 0.5 * glow, child: Icon(Icons.auto_awesome_rounded, size: size, color: color))),
            );
          }

          return Stack(alignment: Alignment.center, children: [
            ring(0), ring(0.5),
            /// the soft glow behind the disc
            Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: dark ? 0.2 : 0.12))),
            sparkle(-84, -50, 18, 0.0), sparkle(86, -30, 14, 0.4), sparkle(70, 70, 16, 0.75), sparkle(-66, 74, 12, 0.2),
            Transform.translate(
              offset: Offset(0, float),
              child: Container(
                width: 108, height: 108, alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(color, Colors.white, 0.18)!, Color.lerp(color, Colors.black, 0.22)!]),
                  boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 26, offset: Offset(0, 12 - float / 2))],
                ),
                child: Icon(icon, size: 54, color: Colors.white),
              ),
            ),
          ]);
        },
      ),
    );
  }
}

/// Maintenance mode: how to reach the business. Each line is tappable (calls the number / opens the mail app).
class _ContactCard extends StatelessWidget {
  final String? phone;
  final String? email;
  final VoidCallback onPhone;
  final VoidCallback onEmail;
  const _ContactCard({required this.phone, required this.email, required this.onPhone, required this.onEmail});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    Widget row(IconData icon, String value, VoidCallback onTap) => InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(children: [
          FlowIconTile(icon: icon, size: 38),
          const SizedBox(width: 14),
          Expanded(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14.5, color: t.brandDark))),
        ]),
      ),
    );

    return FlowCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('any_query_feel_free_to_contact'.tr, style: robotoMedium.copyWith(fontSize: 13.5, height: 1.35, color: t.textMuted)),
        const SizedBox(height: 6),
        if(phone != null) row(Icons.call_rounded, phone!, onPhone),
        if(email != null) row(Icons.mail_rounded, email!, onEmail),
      ]),
    );
  }
}

/// The big green "Update now" button: a light sweeps across it now and then, and it dips a little when pressed.
class _UpdateButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  final Animation<double> loop;
  const _UpdateButton({required this.label, required this.color, required this.onTap, required this.loop});

  @override
  State<_UpdateButton> createState() => _UpdateButtonState();
}

class _UpdateButtonState extends State<_UpdateButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(18);
    final Color from = Color.lerp(widget.color, Colors.white, 0.1)!;
    final Color to = Color.lerp(widget.color, Colors.black, 0.2)!;

    return Semantics(
      button: true, label: widget.label,
      child: GestureDetector(
        key: const ValueKey('update_now_button'),
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1, duration: const Duration(milliseconds: 120),
          child: AnimatedBuilder(
            animation: widget.loop,
            builder: (context, _) {
              /// the light sweeps over in the first 40% of every cycle
              final double sweep = (widget.loop.value / 0.4).clamp(0.0, 1.0);
              return Container(
                height: 58, width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [from, to]),
                  boxShadow: [BoxShadow(color: widget.color.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8))],
                ),
                child: ClipRRect(
                  borderRadius: radius,
                  child: Stack(alignment: Alignment.center, children: [
                    Positioned.fill(child: FractionallySizedBox(
                      alignment: Alignment(-1.6 + 3.2 * sweep, 0), widthFactor: 0.28,
                      child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [
                        Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: sweep > 0 && sweep < 1 ? 0.28 : 0), Colors.white.withValues(alpha: 0),
                      ]))),
                    )),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.download_rounded, size: 24, color: Colors.white),
                        const SizedBox(width: 10),
                        Flexible(child: Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, color: Colors.white))),
                      ]),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
