import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bogo_order_item_widget.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// Lines that share a `bundleGroupId` are one bundle package to the customer, so they
/// are folded into a single card instead of loose rows that look like separate
/// purchases — mirrors [BogoOrderItemGroup] in bogo_order_item_widget.dart.
class BundleOrderItemGroup {
  final String groupId;
  final List<OrderDetailsModel> items;
  const BundleOrderItemGroup({required this.groupId, required this.items});
}

/// Groups the already-BOGO-grouped list further: any plain [OrderDetailsModel] carrying
/// a `bundleGroupId` is folded into a [BundleOrderItemGroup], preserving first-seen
/// order. [BogoOrderItemGroup] entries pass through untouched — a line cannot be both,
/// and anything that is neither stays exactly as it was.
List<Object> groupBundleOrderDetails(List<Object> items) {
  final List<Object> result = [];
  final Map<String, BundleOrderItemGroup> groupsById = {};

  for(final Object entry in items) {
    if(entry is! OrderDetailsModel || !entry.isBundleItem) {
      result.add(entry);
      continue;
    }

    final String groupId = entry.bundleGroupId!;
    BundleOrderItemGroup? group = groupsById[groupId];
    if(group == null) {
      group = BundleOrderItemGroup(groupId: groupId, items: []);
      groupsById[groupId] = group;
      result.add(group);
    }
    group.items.add(entry);
  }

  return result;
}


/// A bundle package as one block: its name, price and quantity, and a soft panel with overlapping photos of what is inside.
class BundleOrderItemWidget extends StatelessWidget {
  final BundleOrderItemGroup group;
  const BundleOrderItemWidget({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final OrderDetailsModel? primary = group.items.isNotEmpty ? group.items.first : null;
    final double totalPrice = group.items.fold(0.0, (sum, item) => sum + ((item.price ?? 0) * (item.quantity ?? 1)));
    /// Total units to hand over, summed across members — the same measure
    /// [BogoOrderItemWidget] shows for its buying items.
    final int totalQty = group.items.fold(0, (sum, item) => sum + (item.quantity ?? 0));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Text(
        primary?.bundleName ?? primary?.itemDetails?.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
        style: robotoBold.copyWith(fontSize: 14, height: 1.25, color: t.text),
      ),
      const SizedBox(height: 5),

      Wrap(spacing: 8, runSpacing: 5, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(PriceConverterHelper.convertPrice(totalPrice), style: robotoBold.copyWith(fontSize: 14, color: t.text), textDirection: TextDirection.ltr),
        FlowPill(label: '${'quantity'.tr}: $totalQty', tone: FlowTone.green),
      ]),
      const SizedBox(height: 12),

      _BundleItemThumbnails(items: group.items),

    ]);
  }
}


class _BundleItemThumbnails extends StatelessWidget {
  final List<OrderDetailsModel> items;
  const _BundleItemThumbnails({required this.items});

  static const double _size = 48;
  static const double _overlap = 26;
  static const int _maxVisible = 3;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final List<String> thumbnails = items.map((item) => item.itemDetails?.imageFullUrl ?? '').toList();
    final List<String> visible = thumbnails.take(_maxVisible).toList();
    final int overflow = thumbnails.length - visible.length;
    final int cardCount = visible.length + (overflow > 0 ? 1 : 0);

    return visible.isEmpty ? const SizedBox() : Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(14)),
      child: FittedBox(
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
                  height: _size, width: _size, fit: BoxFit.cover,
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
    );
  }
}
