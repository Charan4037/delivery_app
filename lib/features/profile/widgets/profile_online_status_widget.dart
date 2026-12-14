import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// The online / offline box of the profile card: a soft green box with a green dot when online, a soft grey one when offline,
/// the state in bold with the short note under it, and the switch on the right. [onChanged] gets the state the delivery man asked
/// for; the box only changes when [value] changes (so a refused switch simply stays where it was).
class ProfileOnlineStatusWidget extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const ProfileOnlineStatusWidget({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: value ? t.statusOpenBg : t.statusClosedBg, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [

        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 10, width: 10,
          decoration: BoxDecoration(color: value ? t.statusOpenDot : t.statusClosedDot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),

        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value ? 'online'.tr : 'offline'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14, color: t.text)),
          const SizedBox(height: 2),
          Text('manage_your_delivery_availability'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted)),
        ])),
        const SizedBox(width: 12),

        Semantics(
          toggled: value, label: 'online_status'.tr, button: true,
          child: GestureDetector(
            onTap: () => onChanged(!value),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 28, width: 48,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(color: value ? t.brand : t.switchOff, borderRadius: BorderRadius.circular(14)),
              alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
              child: Container(
                height: 22, width: 22,
                decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 2, offset: Offset(0, 1))],
                ),
              ),
            ),
          ),
        ),

      ]),
    );
  }
}
