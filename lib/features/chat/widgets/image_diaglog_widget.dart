import 'package:flutter/material.dart';
import 'package:sixam_mart_delivery/common/widgets/app_dialog_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';

/// A picture of the chat opened big: the dialog sheet (rounded, thin border) with a close button and the picture in a soft frame.
/// The picture never gets taller than the screen, so it also fits in landscape.
class ImageDialogWidget extends StatelessWidget {
  final String imageUrl;
  const ImageDialogWidget({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final AppDialogColors c = AppDialogColors.of(context);
    final Size size = MediaQuery.of(context).size;

    return AppDialogShell(
      maxWidth: 520,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: Icon(Icons.close_rounded, color: c.muted),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),

            Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: c.surface, border: Border.all(color: c.line)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CustomImageWidget(
                  image: imageUrl,
                  fit: BoxFit.contain,
                  height: (size.height * 0.6).clamp(160.0, 520.0), width: double.infinity,
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
