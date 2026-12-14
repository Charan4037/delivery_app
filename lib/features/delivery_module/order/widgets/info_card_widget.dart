import 'package:sixam_mart_delivery/common/widgets/order_card_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_design_widgets.dart';
import 'package:sixam_mart_delivery/helper/image_cache_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// A person or place of the order (the store, the customer, the sender, the receiver) as a card: a tinted icon and the title,
/// chat and call buttons on the right, then the photo, the name, the address and a "Direction" button.
class InfoCardWidget extends StatelessWidget {
  final String title;
  final String image;
  final String? name;
  final DeliveryAddress? address;
  final String? phone;
  final String? latitude;
  final String? longitude;
  final bool showButton;
  final bool isStore;
  final Function? messageOnTap;
  final OrderModel order;
  final bool isChatAllow;
  /// The little picture in front of the title (a shop, a person ...).
  final IconData icon;
  /// The order's status colours, so the icon tile shares the page's hue.
  final OrderStatusStyle? tone;
  const InfoCardWidget({super.key, required this.title, required this.image, required this.name, required this.address, required this.phone,
    required this.latitude, required this.longitude, required this.showButton, this.messageOnTap, this.isStore = false, required this.order, required this.isChatAllow,
    this.icon = Icons.person_outline_rounded, this.tone});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final bool hasName = name != null && name!.isNotEmpty;
    final bool showChat = isStore && isChatAllow && !(order.isGuest ?? false);

    final List<String> extras = [
      if(address?.streetNumber != null && address!.streetNumber!.isNotEmpty) '${'street_number'.tr}: ${address!.streetNumber!}',
      if(address?.house != null && address!.house!.isNotEmpty) '${'house'.tr}: ${address!.house!}',
      if(address?.floor != null && address!.floor!.isNotEmpty) '${'floor'.tr}: ${address!.floor!}',
    ];

    return OrderSectionCard(
      icon: icon, title: title, tone: tone,
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if(showChat) ...[
          OrderIconAction(icon: Icons.chat_bubble_outline_rounded, tooltip: 'chat'.tr, onTap: () => messageOnTap?.call()),
          const SizedBox(width: 8),
        ],
        OrderIconAction(
          icon: Icons.call_rounded, tooltip: 'call'.tr,
          onTap: () async {
            if(await canLaunchUrlString('tel:$phone')) {
              launchUrlString('tel:$phone', mode: LaunchMode.externalApplication);
            }else {
              showCustomSnackBar('invalid_phone_number_found');
            }
          },
        ),
      ]),
      child: hasName ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Image
          ClipOval(child: CustomImageWidget(
            image: image,
            height: 44, width: 44, fit: BoxFit.cover, cacheWidth: context.cacheSize(44),
          )),
          const SizedBox(width: 12),

          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Name
            Text(name!, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14.5, height: 1.25, color: t.text)),

            // Address
            if((address?.address ?? '').isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(address!.address!, maxLines: 3, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 13, height: 1.35, color: t.textMuted)),
            ],

            if(extras.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for(final String extra in extras) Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(8)),
                  child: Text(extra, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12, color: t.textSecondary)),
                ),
              ]),
            ],
          ])),
        ]),

        if(showButton) ...[
          const SizedBox(height: 14),
          OrderActionButton(
            icon: Icons.directions_rounded, label: 'direction'.tr, style: tone,
            onTap: () async {
              String url ='https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude&mode=d';
              if (await canLaunchUrlString(url)) {
                await launchUrlString(url, mode: LaunchMode.externalApplication);
              } else {
                showCustomSnackBar('${'could_not_launch'.tr} $url');
              }
            },
          ),
        ],

      ]) : Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text('no_store_data_found'.tr, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: 13.5, color: t.textMuted)))),
    );
  }
}
