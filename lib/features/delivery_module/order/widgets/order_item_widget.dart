import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/helper/image_cache_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';

class OrderItemWidget extends StatelessWidget {
  final OrderModel order;
  final OrderDetailsModel orderDetails;
  const OrderItemWidget({super.key, required this.order, required this.orderDetails});
  
  @override
  Widget build(BuildContext context) {
    String addOnText = '';
    for (var addOn in orderDetails.addOns!) {
      addOnText = '$addOnText${(addOnText.isEmpty) ? '' : ',  '}${addOn.name} (${addOn.quantity})';
    }

    String? variationText = '';
    if(orderDetails.variation!.isNotEmpty) {
      final String variationType = orderDetails.variation![0].type ?? '';
      final List<ChoiceOptions> choiceOptions = orderDetails.itemDetails?.choiceOptions ?? [];
      // Map the ordered variation type (e.g. "BBQ-soy-free") back to each choice's selected value.
      // Splitting on '-' is unsafe because an option value can itself contain '-' (e.g. "soy-free"),
      // so match each choice's options against the type string instead.
      final List<String>? values = _matchVariationValues(variationType, choiceOptions);
      if(values != null && values.length == choiceOptions.length) {
        int index = 0;
        for (var choice in choiceOptions) {
          variationText = '${variationText!}${(index == 0) ? '' : ',  '}${choice.title} - ${values[index]}';
          index = index + 1;
        }
      }else {
        // Fallback: show the ordered variation type itself (never the first *available* variation).
        variationText = variationType;
      }
    }else if(orderDetails.foodVariation!.isNotEmpty) {
      for(FoodVariation variation in orderDetails.foodVariation!) {
        variationText = '${variationText!}${variationText.isNotEmpty ? ', ' : ''}${variation.name} (';
        for(VariationValue value in variation.variationValues!) {
          variationText = '${variationText!}${variationText.endsWith('(') ? '' : ', '}${value.level}';
        }
        variationText = '${variationText!})';
      }
    }

    final ProfileTokens t = ProfileTokens.of(context);
    final SplashController splash = Get.find<SplashController>();
    final bool showUnit = (splash.getModule(order.moduleType).unit! && orderDetails.itemDetails!.unitType != null)
        || (splash.configModel!.toggleVegNonVeg! && splash.getModule(order.moduleType).vegNonVeg!);
    final bool showAddOns = splash.getModule(order.moduleType).addOn! && addOnText.isNotEmpty;
    final bool hasDiscount = orderDetails.discountOnItem! > 0;

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [

      /// the photo
      Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: t.cardBorder)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: orderDetails.itemDetails!.imageFullUrl != null ? CustomImageWidget(
            height: 54, width: 54, fit: BoxFit.cover, cacheWidth: context.cacheSize(54),
            image: '${orderDetails.itemDetails!.imageFullUrl}',
          ) : CustomImageWidget(
            height: 54, width: 54, fit: BoxFit.cover,
            image: Images.pictureIcon, cacheWidth: context.cacheSize(54),
          ),
        ),
      ),
      const SizedBox(width: 12),

      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        Text(
          orderDetails.itemDetails!.name!, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(fontSize: 14, height: 1.25, color: t.text),
        ),
        const SizedBox(height: 5),

        /// price (and the old price struck through), the quantity and the unit / veg tag
        Wrap(spacing: 8, runSpacing: 5, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(PriceConverterHelper.convertPrice(orderDetails.price! - orderDetails.discountOnItem!), textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 14, color: t.text)),
          if(hasDiscount) Text(
            PriceConverterHelper.convertPrice(orderDetails.price), textDirection: TextDirection.ltr,
            style: robotoMedium.copyWith(decoration: TextDecoration.lineThrough, fontSize: 12.5, color: t.textMuted),
          ),
          FlowPill(label: '${'quantity'.tr}: ${orderDetails.quantity}', tone: FlowTone.green),
          if(showUnit) FlowPill(
            label: splash.getModule(order.moduleType).unit! ? orderDetails.itemDetails!.unitType ?? ''
                : orderDetails.itemDetails!.veg == 0 ? 'non_veg'.tr : 'veg'.tr,
            tone: FlowTone.neutral,
          ),
        ]),

        if(showAddOns) _ExtraLine(label: 'addons'.tr, text: addOnText),
        if(variationText!.isNotEmpty) _ExtraLine(label: 'variations'.tr, text: variationText),

      ])),
    ]);
  }

  // Reconstructs the selected value for each choice option from an ordered variation `type`
  // string (option values joined by '-'), tolerating option values that themselves contain '-'
  // (e.g. "soy-free"). Returns null if the type can't be cleanly mapped to the choice options.
  List<String>? _matchVariationValues(String type, List<ChoiceOptions> choiceOptions) {
    if (choiceOptions.isEmpty || type.isEmpty) return null;
    String remaining = type;
    final List<String> values = [];
    for (int i = 0; i < choiceOptions.length; i++) {
      final bool isLast = i == choiceOptions.length - 1;
      // Try the longest option first so a multi-hyphen value wins over a shorter prefix.
      final List<String> options = (choiceOptions[i].options ?? [])
          .map((o) => o.trim()).where((o) => o.isNotEmpty).toList()
        ..sort((a, b) => b.length.compareTo(a.length));
      String? found;
      for (final opt in options) {
        if (isLast ? remaining == opt : remaining.startsWith('$opt-')) {
          found = opt;
          break;
        }
      }
      if (found == null) return null;
      values.add(found);
      remaining = isLast ? '' : remaining.substring(found.length + 1);
    }
    return remaining.isEmpty ? values : null;
  }
}

/// "Add-ons: Cheese (2)" / "Variations: Large": one small muted line under an item.
class _ExtraLine extends StatelessWidget {
  final String label;
  final String text;
  const _ExtraLine({required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(text: '$label: ', style: robotoMedium.copyWith(color: t.textSecondary)),
          TextSpan(text: text),
        ]),
        style: robotoRegular.copyWith(fontSize: 12.5, height: 1.35, color: t.textMuted),
      ),
    );
  }
}
