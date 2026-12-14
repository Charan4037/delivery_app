import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_delivery/helper/image_cache_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

class BogoOrderItemGroup {
  final String groupId;
  final List<OrderDetailsModel> buyItems;
  final List<OrderDetailsModel> freeItems;
  const BogoOrderItemGroup({required this.groupId, required this.buyItems, required this.freeItems});
}

List<Object> groupedOrderDetails(List<OrderDetailsModel> items) {
  final List<Object> result = [];
  final Map<String, BogoOrderItemGroup> groupsById = {};

  for(final OrderDetailsModel item in items) {
    if(!item.isBogoItem) {
      result.add(item);
      continue;
    }

    final String groupId = item.bogoGroupId!;
    BogoOrderItemGroup? group = groupsById[groupId];
    if(group == null) {
      group = BogoOrderItemGroup(groupId: groupId, buyItems: [], freeItems: []);
      groupsById[groupId] = group;
      result.add(group);
    }
    (item.isFree ? group.freeItems : group.buyItems).add(item);
  }

  return result;
}

/// A buy-one-get-one offer as one block: the offer's name, price and quantity, then two soft panels - what the customer buys
/// and what comes free - each with overlapping photos.
class BogoOrderItemWidget extends StatelessWidget {
  final BogoOrderItemGroup group;
  const BogoOrderItemWidget({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final OrderDetailsModel? primary = group.buyItems.isNotEmpty ? group.buyItems.first : (group.freeItems.isNotEmpty ? group.freeItems.first : null);
    final double totalPrice = group.buyItems.fold(0.0, (sum, item) => sum + ((item.price ?? 0) * (item.quantity ?? 1)));
    final int buyQty = group.buyItems.fold(0, (sum, item) => sum + (item.quantity ?? 0));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Text(
        primary?.itemDetails?.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
        style: robotoBold.copyWith(fontSize: 14, height: 1.25, color: t.text),
      ),
      const SizedBox(height: 5),

      Wrap(spacing: 8, runSpacing: 5, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(PriceConverterHelper.convertPrice(totalPrice), style: robotoBold.copyWith(fontSize: 14, color: t.text), textDirection: TextDirection.ltr),
        FlowPill(label: '${'quantity'.tr}: $buyQty', tone: FlowTone.green),
      ]),
      const SizedBox(height: 12),

      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: _BogoItemGroupColumn(label: 'buying_item'.tr, items: group.buyItems)),
        const SizedBox(width: 10),
        Expanded(child: _BogoItemGroupColumn(label: 'free_item'.tr, items: group.freeItems, free: true)),
      ]),

    ]);
  }
}

/// A soft panel with a small label and two overlapping thumbnails with a "+N" badge for the remainder.
class _BogoItemGroupColumn extends StatelessWidget {
  final String label;
  final List<OrderDetailsModel> items;
  final bool free;
  const _BogoItemGroupColumn({required this.label, required this.items, this.free = false});

  static const double _size = 44;
  static const double _overlap = 26;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final List<String> thumbnails = items.map((item) => item.itemDetails?.imageFullUrl ?? '').toList();
    final List<String> visible = thumbnails.take(2).toList();
    final int overflow = thumbnails.length - visible.length;
    final int cardCount = visible.length + (overflow > 0 ? 1 : 0);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: free ? t.tileBg : t.neutralTileBg, borderRadius: BorderRadius.circular(14),
        border: free ? Border.all(color: t.tileBorder) : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12.5, color: free ? t.brandDark : t.textMuted)),
        const SizedBox(height: 8),

        visible.isEmpty ? const SizedBox(height: _size) : FittedBox(
          fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            height: _size,
            width: _size + (cardCount - 1) * _overlap,
            child: Stack(children: [
              ...List.generate(visible.length, (index) => Positioned(
                left: index * _overlap,
                child: Container(
                  width: _size, height: _size,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(Dimensions.radiusMedium)),
                  foregroundDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                    border: Border.all(color: t.card, width: 2),
                  ),
                  child: CustomImageWidget(
                    image: visible[index].isNotEmpty ? visible[index] : Images.pictureIcon,
                    height: _size, width: _size, fit: BoxFit.cover, cacheWidth: context.cacheSize(_size),
                  ),
                ),
              )),

              if(overflow > 0) Positioned(
                left: visible.length * _overlap,
                child: Container(
                  height: _size, width: _size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                    border: Border.all(color: t.cardBorder, width: 1),
                  ),
                  child: Text('+$overflow', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.text)),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
