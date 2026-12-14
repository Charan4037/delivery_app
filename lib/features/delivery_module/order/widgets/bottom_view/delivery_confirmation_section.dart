import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/camera_button_sheet_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// "Take a picture after delivery": a soft rounded box with a title and a row of photo squares ending with a camera button
/// (up to 5 photos).
class DeliveryConfirmationSection extends StatelessWidget {
  const DeliveryConfirmationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<OrderController>(builder: (orderController) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(
          color: t.neutralTileBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: t.neutralTileBorder.withValues(alpha: 0.6)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            'completed_after_delivery_picture'.tr, maxLines: 3, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: 14.5, height: 1.3, color: t.text),
          ),
          const SizedBox(height: 12),

          _ImagePickerList(orderController: orderController),
        ]),
      );
    });
  }

}

class _ImagePickerList extends StatelessWidget {
  final OrderController orderController;
  const _ImagePickerList({required this.orderController});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: orderController.pickedPrescriptions.length + 1,
        itemBuilder: (context, index) {
          final isAddButton = index == orderController.pickedPrescriptions.length;

          if (isAddButton) {
            /// the camera button is only there while fewer than 5 photos are taken
            return index < 5 ? const _AddImageButton() : const SizedBox.shrink();
          }

          final file = orderController.pickedPrescriptions[index];
          return _ImagePreview(file: file);
        },
      ),
    );
  }
}

/// The camera button: a soft green square with a camera.
class _AddImageButton extends StatelessWidget {
  const _AddImageButton();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final BorderRadius radius = BorderRadius.circular(14);

    return Material(
      color: t.tileBg, borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () {
          if (GetPlatform.isIOS) {
            Get.find<OrderController>().pickPrescriptionImage(isRemove: false, isCamera: false);
          } else {
            Get.bottomSheet(const CameraButtonSheetWidget());
          }
        },
        child: Container(
          height: 64, width: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(borderRadius: radius, border: Border.all(color: t.tileBorder)),
          child: Icon(CupertinoIcons.camera_fill, color: t.brandDark, size: 28),
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final XFile? file;
  const _ImagePreview({required this.file});

  @override
  Widget build(BuildContext context) {
    if (file == null) return const SizedBox();
    final ProfileTokens t = ProfileTokens.of(context);

    return Container(
      margin: const EdgeInsetsDirectional.only(end: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.cardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Image.file(File(file!.path), width: 62, height: 62, fit: BoxFit.cover),
      ),
    );
  }
}
