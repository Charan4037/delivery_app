import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/order_sheet_widgets.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Take a picture": a sheet with two big rounded choices side by side, From camera and From gallery.
class CameraButtonSheetWidget extends StatelessWidget {
  const CameraButtonSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return OrderSheetFrame(
      title: 'take_a_picture'.tr,
      onClose: () => Get.back(),
      body: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: _PickChoice(
            icon: Icons.camera_alt_outlined, label: 'from_camera'.tr,
            onTap: () {
              if(Get.isBottomSheetOpen!){
                Get.back();
              }
              Get.find<OrderController>().pickPrescriptionImage(isRemove: false, isCamera: true);
            },
          )),
          const SizedBox(width: 12),

          Expanded(child: _PickChoice(
            icon: Icons.photo_library_outlined, label: 'from_gallery'.tr,
            onTap: () {
              if(Get.isBottomSheetOpen!){
                Get.back();
              }
              Get.find<OrderController>().pickPrescriptionImage(isRemove: false, isCamera: false);
            },
          )),
        ]),
      ),
    );
  }
}

/// One choice: a soft green round badge with an icon over a bold label, in a rounded card.
class _PickChoice extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _PickChoice({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(18);

    return Material(
      color: t.card, borderRadius: radius,
      child: InkWell(
        onTap: onTap, borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
          decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: t.cardBorder)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              height: 64, width: 64,
              decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder)),
              child: Icon(icon, size: 30, color: t.brandDark),
            ),
            const SizedBox(height: 12),

            Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 14.5, height: 1.25, color: t.text)),
          ]),
        ),
      ),
    );
  }
}
