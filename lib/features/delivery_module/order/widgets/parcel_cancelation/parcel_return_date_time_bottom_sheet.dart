import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_button_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/order_sheet_widgets.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/parcel_cancelation/time_picker_widget.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/util/styles.dart';

/// "Set the return date and estimated time" sheet: the explanation, the penalty in a soft amber note, a card to pick the day
/// (chips that scroll sideways), a card to pick the time (hour wheel, minute wheel, AM / PM) and Cancel / Okay at the bottom.
class ParcelReturnDateTimeBottomSheet extends StatefulWidget {
  final int orderId;
  final String canceledDateTime;
  const ParcelReturnDateTimeBottomSheet({super.key, required this.orderId, required this.canceledDateTime});

  @override
  State<ParcelReturnDateTimeBottomSheet> createState() => _ParcelReturnDateTimeBottomSheetState();
}

class _ParcelReturnDateTimeBottomSheetState extends State<ParcelReturnDateTimeBottomSheet> {
  late OrderController returnController;

  @override
  void initState() {
    super.initState();
    returnController = Get.find<OrderController>();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashController>(builder: (splashController) {
      // Initialize dates when splashController is ready
      final returnDays = int.tryParse(splashController.configModel?.parcelReturnTimeFee?.parcelReturnTime?.toString() ?? '4') ?? 4;

      // Initialize dates on first build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        returnController.initializeDates(widget.canceledDateTime, returnDays);
      });

      return OrderSheetFrame(
        title: 'set_return_date_and_estimated_time'.tr,
        onClose: () => Get.back(),
        footer: _ActionButtons(orderId: widget.orderId),
        body: const Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Header(),
          SizedBox(height: 16),
          _DateSelection(),
          SizedBox(height: 14),
          _TimeSelection(),
        ]),
      );
    });
  }

  @override
  void dispose() {
    Get.delete<OrderController>();
    super.dispose();
  }
}

/// The explanation and the late-return penalty.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(
        'please_select_a_suitable_return_date_and_estimated_delivery_time_for_your_parcel'.tr,
        style: robotoRegular.copyWith(fontSize: 14, height: 1.4, color: t.textMuted),
      ),
      const SizedBox(height: 14),

      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: t.badgeWarnBg, borderRadius: BorderRadius.circular(14)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Icon(Icons.info_outline_rounded, size: 20, color: t.badgeWarnText),
          const SizedBox(width: 10),
          Expanded(child: Text(
            'return_fine_description'.tr, maxLines: 4, overflow: TextOverflow.ellipsis,
            style: robotoRegular.copyWith(fontSize: 13, height: 1.35, color: t.badgeWarnText),
          )),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                PriceConverterHelper.convertPrice(Get.find<OrderController>().orderModel?.parcelCancellation?.dmPenaltyFee ?? 0), maxLines: 1,
                style: robotoBold.copyWith(fontSize: 16, color: t.badgeWarnText),
              ),
            ),
          ),
        ]),
      ),
    ]);
  }
}

class _DateSelection extends StatelessWidget {
  const _DateSelection();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<OrderController>(builder: (controller) {
      return FlowCard(
        padding: const EdgeInsets.all(14), shadow: false,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('date'.tr, style: robotoBold.copyWith(fontSize: 14.5, color: t.text)),
          const SizedBox(height: 10),

          SizedBox(
            height: 42,
            child: controller.availableDates.isEmpty ? Center(child: SizedBox(
              height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2.6, color: t.brand),
            )) : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: controller.availableDates.length,
              itemBuilder: (context, index) {
                final date = controller.availableDates[index];
                final isSelected = controller.isDateSelected(date);

                return GestureDetector(
                  onTap: () => controller.selectDate(date),
                  child: Container(
                    alignment: Alignment.center,
                    margin: EdgeInsetsDirectional.only(end: index == controller.availableDates.length - 1 ? 0 : 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? t.brand : t.neutralTileBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isSelected ? t.brand : t.neutralTileBorder.withValues(alpha: 0.6)),
                    ),
                    child: Text(
                      controller.formatDate(date), maxLines: 1,
                      style: (isSelected ? robotoBold : robotoMedium).copyWith(fontSize: 13, color: isSelected ? Colors.white : t.text),
                    ),
                  ),
                );
              },
            ),
          ),
        ]),
      );
    });
  }
}

class _TimeSelection extends StatelessWidget {
  const _TimeSelection();

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<OrderController>(builder: (controller) {
      return FlowCard(
        padding: const EdgeInsets.all(14), shadow: false,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('estimated_delivery_time'.tr, style: robotoBold.copyWith(fontSize: 14.5, color: t.text)),
          const SizedBox(height: 10),

          Row(children: [
            // Hour picker
            Expanded(child: TimePickerWidget(
              times: List.generate(12, (index) => (index + 1).toString()),
              onChanged: (int index) {
                controller.selectHour(index + 1);
              },
              initialPosition: controller.selectedHour - 1,
            )),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(':', style: robotoBold.copyWith(fontSize: 20, color: t.text)),
            ),

            // Minute picker
            Expanded(child: TimePickerWidget(
              times: List.generate(60, (index) => index.toString().padLeft(2, '0')),
              onChanged: (int index) {
                controller.selectMinute(index);
              },
              initialPosition: controller.selectedMinute,
            )),

            const SizedBox(width: 10),

            // AM/PM selector
            Expanded(child: Container(
              height: 84,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: t.neutralTileBg, borderRadius: BorderRadius.circular(14),
                border: Border.all(color: t.neutralTileBorder.withValues(alpha: 0.6)),
              ),
              child: Column(children: [
                Expanded(child: _PeriodChip(label: 'AM', selected: controller.selectedPeriod == 'AM', onTap: () => controller.selectPeriod('AM'))),
                const SizedBox(height: 4),
                Expanded(child: _PeriodChip(label: 'PM', selected: controller.selectedPeriod == 'PM', onTap: () => controller.selectPeriod('PM'))),
              ]),
            )),
          ]),
        ]),
      );
    });
  }
}

/// One half of the AM / PM switch: solid green when chosen.
class _PeriodChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _PeriodChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GestureDetector(
      onTap: onTap, behavior: HitTestBehavior.opaque,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(color: selected ? t.brand : Colors.transparent, borderRadius: BorderRadius.circular(10)),
        child: Text(label, maxLines: 1, style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 14, color: selected ? Colors.white : t.textSecondary)),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final int orderId;
  const _ActionButtons({required this.orderId});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderController>(builder: (controller) {
      return Row(children: [
        Expanded(
          child: OrderSoftButton(
            label: 'cancel'.tr, danger: false,
            onTap: () {
              Get.back();
            },
          ),
        ),
        const SizedBox(width: 10),

        Expanded(
          child: CustomButtonWidget(
            isLoading: controller.isLoading,
            buttonText: 'okay'.tr,
            onPressed: () {
              if (controller.selectedDateTime != null) {
                final selectedDateTime = controller.selectedDateTime!;

                if(controller.selectedDate == null) {
                  showCustomSnackBar('please_select_a_date'.tr);
                }else if(selectedDateTime.isBefore(DateTime.now().add(const Duration(minutes: 1)))){
                  showCustomSnackBar('return_date_and_time_must_be_in_future'.tr);
                }else{
                  controller.addParcelReturnDate(orderId: orderId, returnDate: selectedDateTime.toString()).then((value) {
                    if (Get.isBottomSheetOpen!) {
                      Get.back();
                    }
                  });
                }
              }
            },
          ),
        ),
      ]);
    });
  }
}
