import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/features/profile/helper/online_status_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The online / offline card at the top of Home, so the delivery man does not have to open Profile to start or stop work.
///  - offline: a quiet card saying he is offline, with a big green "Go online now" button;
///  - online: a soft green card saying requests are coming in, with the switch to go offline.
/// Both go through [OnlineStatusHelper], so the rules (no going offline with a running order, location permission, "are you sure")
/// are exactly the same as the Profile switch.
class OnlineStatusCardWidget extends StatefulWidget {
  const OnlineStatusCardWidget({super.key});

  @override
  State<OnlineStatusCardWidget> createState() => _OnlineStatusCardWidgetState();
}

class _OnlineStatusCardWidgetState extends State<OnlineStatusCardWidget> with SingleTickerProviderStateMixin {

  bool _busy = false;

  /// the soft ring that pulses around the power button while he is online
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _change(bool goOnline) async {
    if(_busy) return;
    setState(() => _busy = true);
    try {
      await OnlineStatusHelper.change(goOnline);
    } finally {
      if(mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<ProfileController>(builder: (profileController) {
      if(profileController.profileModel == null) return const SizedBox();
      final bool online = profileController.profileModel!.active == 1;

      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: online ? _onlineCard(t) : _offlineCard(t),
        ),
      );
    });
  }

  Widget _offlineCard(ProfileTokens t) {
    return Container(
      key: const ValueKey('offline'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.card, borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        Row(children: [
          Container(
            height: 48, width: 48,
            decoration: BoxDecoration(color: t.statusClosedBg, shape: BoxShape.circle, border: Border.all(color: t.cardBorder, width: 1.4)),
            child: Icon(Icons.power_settings_new_rounded, size: 26, color: t.statusClosedDot),
          ),
          const SizedBox(width: 12),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('you_are_offline'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 16, height: 1.25, color: t.text)),
            const SizedBox(height: 3),
            Text('go_online_to_get_new_requests'.tr, maxLines: 3, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.35, color: t.textMuted)),
          ])),
        ]),
        const SizedBox(height: 14),

        Semantics(
          button: true, label: 'go_online_now'.tr,
          child: Material(
            color: Colors.transparent,
            child: Ink(
              height: 52,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF2A9849), Color(0xFF1B7A3F)]),
                borderRadius: BorderRadius.circular(14),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _busy ? null : () => _change(true),
                child: Center(child: _busy
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                  : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.power_settings_new_rounded, size: 20, color: Colors.white),
                      const SizedBox(width: 8),
                      Text('go_online_now'.tr, maxLines: 1, style: robotoBold.copyWith(fontSize: 16, color: Colors.white)),
                    ])),
                  ),
                ),
              ),
            ),
          ),
        ),

      ]),
    );
  }

  Widget _onlineCard(ProfileTokens t) {
    final Color mint = t.dark ? const Color(0xFF4CC38A) : t.brand;

    return Container(
      key: const ValueKey('online'),
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: t.dark ? const [Color(0xFF173B27), Color(0xFF12281D)] : const [Color(0xFFE4F4EA), Color(0xFFF4FAF6)],
        ),
        border: Border.all(color: mint.withValues(alpha: t.dark ? 0.5 : 0.4), width: 1.3),
        boxShadow: t.dark ? null : const [BoxShadow(color: Color(0x1A1F7A45), blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: Row(children: [

        /// the power button with a pulsing ring
        SizedBox(height: 56, width: 56, child: Stack(alignment: Alignment.center, children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) => Container(
              height: 46 + 10 * _pulse.value, width: 46 + 10 * _pulse.value,
              decoration: BoxDecoration(shape: BoxShape.circle, color: mint.withValues(alpha: 0.28 * (1 - _pulse.value))),
            ),
          ),
          Container(
            height: 46, width: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [mint, Color.lerp(mint, Colors.black, 0.25)!]),
            ),
            child: Icon(Icons.power_settings_new_rounded, size: 25, color: t.dark ? const Color(0xFF04140B) : Colors.white),
          ),
        ])),
        const SizedBox(width: 12),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('you_are_online_now'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 17, height: 1.2, color: t.text)),
          const SizedBox(height: 3),
          Text('you_will_get_new_delivery_requests'.tr, maxLines: 3, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, height: 1.35, color: t.textSecondary)),
        ])),
        const SizedBox(width: 10),

        Semantics(
          toggled: true, label: 'online_status'.tr, button: true,
          child: GestureDetector(
            onTap: _busy ? null : () => _change(false),
            behavior: HitTestBehavior.opaque,
            // a big enough touch area around the switch
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Container(
                height: 32, width: 56,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: mint, borderRadius: BorderRadius.circular(16)),
                alignment: AlignmentDirectional.centerEnd,
                child: Container(
                  height: 26, width: 26,
                  decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
                  ),
                ),
              ),
            ),
          ),
        ),

      ]),
    );
  }
}
