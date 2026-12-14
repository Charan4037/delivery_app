import 'dart:async';
import 'package:dotted_border/dotted_border.dart';
import 'package:photo_view/photo_view.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_loader.dart';
import 'package:sixam_mart_delivery/common/widgets/flow_widgets.dart';
import 'package:sixam_mart_delivery/common/widgets/order_card_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/controllers/order_controller.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/parcel_bottom_view.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bottom_view/regular_order_bottom_view.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_design_widgets.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart_delivery/features/chat/domain/models/conversation_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_details_model.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/domain/models/order_model.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/image_cache_helper.dart';
import 'package:sixam_mart_delivery/helper/price_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/responsive_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/helper/string_extension.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bogo_order_item_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/bundle_order_item_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/order_item_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/estimated_delivery_widget.dart';
import 'package:sixam_mart_delivery/features/delivery_module/order/widgets/info_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../widgets/custom_order_details_card.dart';

class OrderDetailsScreen extends StatefulWidget {
  final int? orderId;
  final bool? isRunningOrder;
  final int? orderIndex;
  final bool fromNotification;
  final bool fromLocationScreen;
  const OrderDetailsScreen({super.key, required this.orderId, required this.isRunningOrder, required this.orderIndex,
    this.fromNotification = false, this.fromLocationScreen = false});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> with WidgetsBindingObserver {
  Timer? _timer;

  void _startApiCalling(){
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      Get.find<OrderController>().getOrderWithId(widget.orderId!);
    });
  }

  Future<void> _loadData() async {
    Get.find<OrderController>().pickPrescriptionImage(isRemove: true, isCamera: false);
    await Get.find<OrderController>().getOrderWithId(widget.orderId);
    Get.find<OrderController>().getOrderDetails(widget.orderId, Get.find<OrderController>().orderModel!.orderType == 'parcel');
    await Get.find<OrderController>().getLatestOrders();
    if(Get.find<OrderController>().showDeliveryImageField){
      Get.find<OrderController>().changeDeliveryImageStatus(isUpdate: false);
    }
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
    _loadData();
    _startApiCalling();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if(state == AppLifecycleState.paused) {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
    _timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async{
        if((widget.fromNotification || widget.fromLocationScreen)) {
          Future.delayed(const Duration(milliseconds: 0), () async {
            await Get.offAllNamed(RouteHelper.getInitialRoute());
          });
        } else {
          return;
        }
      },
      child: Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(title: 'order_details'.tr, onBackPressed: (){
        if(widget.fromNotification || widget.fromLocationScreen) {
            Get.offAllNamed(RouteHelper.getInitialRoute());
          } else {
            Get.back();
          }
        }),
        body: SafeArea(
          child: GetBuilder<OrderController>(builder: (orderController) {

            OrderModel? controllerOrderModel = orderController.orderModel;

            bool restConfModel = Get.find<SplashController>().configModel!.orderConfirmationModel != 'deliveryman';

            bool? parcel, pickedUp, partialPay, digitalyPaid;

            bool showDeliveryConfirmImage = false;

            double? deliveryCharge = 0;
            double itemsPrice = 0;
            double? discount = 0;
            double? couponDiscount = 0;
            double? tax = 0;
            double addOns = 0;
            double? dmTips = 0;
            double additionalCharge = 0;
            double deliveryTypeAmount = 0;
            double extraPackagingAmount = 0;
            double referrerBonusAmount = 0;
            double proDiscount = 0;
            bool? isPrescriptionOrder = false;
            bool? taxIncluded = false;
            bool showChatPermission = true;
            OrderModel? order = controllerOrderModel;
            if(order != null && orderController.orderDetailsModel != null) {
              deliveryCharge = order.deliveryCharge;
              deliveryTypeAmount = _deliveryTypeAmount(order);
              dmTips = order.dmTips;
              isPrescriptionOrder = order.prescriptionOrder;
              discount = order.storeDiscountAmount! + order.flashAdminDiscountAmount! + order.flashStoreDiscountAmount!;
              tax = order.totalTaxAmount;
              taxIncluded = order.taxStatus;
              additionalCharge = order.additionalCharge!;
              extraPackagingAmount = order.extraPackagingAmount!;
              referrerBonusAmount = order.referrerBonusAmount!;
              couponDiscount = order.couponDiscountAmount;
              proDiscount = order.proDiscount ?? 0;
              if(isPrescriptionOrder!){
                double orderAmount = order.orderAmount ?? 0;
                itemsPrice = (orderAmount + discount) - ((taxIncluded! ? 0 : tax!) + deliveryCharge! + additionalCharge) - dmTips!;
              }else {
                for (OrderDetailsModel orderDetails in orderController.orderDetailsModel!) {
                  for (AddOn addOn in orderDetails.addOns!) {
                    /// Bogo and bundle lines are priced as a unit, so their add-ons are
                    /// already inside that price and must not be re-added to the bill.
                    if(!orderDetails.isBogoItem && !orderDetails.isBundleItem) {
                      addOns = addOns + (addOn.price! * addOn.quantity!);
                    }
                  }
                  itemsPrice = itemsPrice + (orderDetails.price! * orderDetails.quantity!);
                }
              }

              if (order.storeBusinessModel == 'commission') {
                showChatPermission = true;
              } else if (order.storeBusinessModel == 'subscription') {
                showChatPermission = order.storeChatPermission == 1;
              } else {
                showChatPermission = true;
              }
            }
            double subTotal = itemsPrice + addOns;
            double total = itemsPrice + addOns - discount+ (taxIncluded! ? 0 : tax!) + deliveryCharge! - couponDiscount! - proDiscount + dmTips! + additionalCharge + extraPackagingAmount - referrerBonusAmount + deliveryTypeAmount;

            if(controllerOrderModel != null){
              parcel = controllerOrderModel.orderType == 'parcel';
              pickedUp = controllerOrderModel.orderStatus == AppConstants.pickedUp;
              digitalyPaid = controllerOrderModel.paymentMethod == 'ssl_commerz';
              partialPay = controllerOrderModel.paymentMethod == 'partial_payment';

              showDeliveryConfirmImage = pickedUp && Get.find<SplashController>().configModel!.dmPictureUploadStatus! && controllerOrderModel.orderStatus != 'delivered';
            }

            if(orderController.orderDetailsModel == null || controllerOrderModel == null) {
              return const CustomLoaderWidget();
            }

            /// The page is a stack of cards, each one a separate part of the order; they all share the order's status colour.
            final OrderStatusStyle tone = OrderStatusStyle.of(controllerOrderModel.orderStatus, dark: t.dark);
            final SplashController splash = Get.find<SplashController>();
            final bool addOnEnabled = splash.getModuleConfig(order!.moduleType).addOn!;
            final bool returnedParcel = parcel! && order.orderStatus == AppConstants.canceled && !(order.parcelCancellation?.beforePickup == 1);
            /// Lines sharing a `bogo_group_id` are one BOGO offer and lines sharing a
            /// `bundle_group_id` are one bundle package — each shows as a single card
            /// instead of loose rows that look like separate purchases.
            final List<Object> groupedItems = groupBundleOrderDetails(groupedOrderDetails(orderController.orderDetailsModel!));
            final bool isFood = orderController.orderDetailsModel!.isNotEmpty && orderController.orderDetailsModel![0].itemDetails != null && orderController.orderDetailsModel![0].itemDetails!.moduleType == 'food';
            final bool prescriptionOrder = controllerOrderModel.prescriptionOrder ?? false;
            final bool hasAttachment = splash.getModule(controllerOrderModel.moduleType).orderAttachment!
                && controllerOrderModel.orderAttachmentFullUrl != null && controllerOrderModel.orderAttachmentFullUrl!.isNotEmpty;
            final bool hasProof = controllerOrderModel.orderStatus == 'delivered' && controllerOrderModel.orderProofFullUrl != null
                && controllerOrderModel.orderProofFullUrl!.isNotEmpty;
            final bool canMove = controllerOrderModel.orderStatus != 'delivered' && controllerOrderModel.orderStatus != 'failed'
                && controllerOrderModel.orderStatus != 'canceled' && controllerOrderModel.orderStatus != 'refunded';

            final List<Widget> sections = [

              /// who pays and how, and the cutlery
              FlowCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(children: [
                  if(!prescriptionOrder) OrderInfoLine(
                    icon: Icons.inventory_2_outlined, tone: tone,
                    label: digitalyPaid == true && controllerOrderModel.chargePayer != null ? 'paid_by'.tr : parcel ? 'charge_payer'.tr : 'item'.tr,
                    value: digitalyPaid == true && controllerOrderModel.chargePayer != null ? controllerOrderModel.chargePayer! : parcel ? controllerOrderModel.chargePayer!.tr : groupedItems.length.toString(),
                    valueColor: t.brandDark,
                  ),
                  if(!prescriptionOrder) const OrderHairline(),

                  OrderInfoLine(
                    icon: Icons.payments_outlined, tone: tone, label: 'payment'.tr,
                    valueWidget: FlowPill(label: OrderUi.paymentText(controllerOrderModel.paymentMethod, detailed: true)),
                  ),

                  if(isFood) ...[
                    const OrderHairline(),
                    OrderInfoLine(
                      icon: Icons.restaurant_rounded, tone: tone, label: 'cutlery'.tr,
                      value: controllerOrderModel.cutlery! ? 'yes'.tr : 'no'.tr,
                    ),
                  ],
                ]),
              ),

              /// what the customer asked for: notes, instructions, change to bring
              if(controllerOrderModel.unavailableItemNote != null) CustomOrderDetailsCard(
                title: '${'unavailable_item_note'.tr}: ', icon: Icons.info_outline_rounded,
                metaValue: controllerOrderModel.unavailableItemNote!,
              ),
              if(controllerOrderModel.deliveryInstruction != null) CustomOrderDetailsCard(
                title: '${'delivery_instruction'.tr}: ', icon: Icons.local_shipping_outlined,
                metaValue: controllerOrderModel.deliveryInstruction!.tr,
              ),
              if(controllerOrderModel.bringChangeAmount != null && controllerOrderModel.bringChangeAmount! > 0) OrderNoteBox(
                icon: Icons.currency_exchange_rounded, accent: const Color(0xFF2F80ED),
                text: '${'please_bring'.tr} ${PriceConverterHelper.convertPrice(controllerOrderModel.bringChangeAmount)} ${'in_change_for_the_customer_when_making_the_delivery'.tr}',
              ),

              /// the shop (or the sender) and the customer (or the receiver)
              InfoCardWidget(
                title: parcel ? 'sender_details'.tr : 'store_details'.tr,
                icon: parcel ? Icons.person_pin_circle_outlined : Icons.storefront_outlined, tone: tone,
                address: parcel ? controllerOrderModel.deliveryAddress : DeliveryAddress(address: controllerOrderModel.storeAddress),
                image: parcel ? '' : '${controllerOrderModel.storeLogoFullUrl}',
                name: parcel ? controllerOrderModel.deliveryAddress!.contactPersonName : controllerOrderModel.storeName,
                phone: parcel ? controllerOrderModel.deliveryAddress!.contactPersonNumber : controllerOrderModel.storePhone,
                latitude: parcel ? controllerOrderModel.deliveryAddress!.latitude : controllerOrderModel.storeLat,
                longitude: parcel ? controllerOrderModel.deliveryAddress!.longitude : controllerOrderModel.storeLng,
                showButton: canMove,
                isStore: parcel ? false : true, isChatAllow: showChatPermission,
                messageOnTap: () => Get.toNamed(RouteHelper.getChatRoute(
                  notificationBody: NotificationBodyModel(
                    orderId: controllerOrderModel.id, vendorId: orderController.orderDetailsModel![0].vendorId,
                  ),
                  user: User(
                    id: controllerOrderModel.storeId, fName: controllerOrderModel.storeName,
                    imageFullUrl: controllerOrderModel.storeLogoFullUrl, phone: controllerOrderModel.storePhone
                  ),
                )),
                order: order,
              ),

              InfoCardWidget(
                title: parcel ? 'receiver_details'.tr : 'customer_contact_details'.tr,
                icon: Icons.person_outline_rounded, tone: tone,
                address: parcel ? controllerOrderModel.receiverDetails : controllerOrderModel.deliveryAddress,
                image: parcel ? '' : controllerOrderModel.customer != null ? '${controllerOrderModel.customer!.imageFullUrl}' : '',
                name: parcel ? controllerOrderModel.receiverDetails!.contactPersonName : controllerOrderModel.deliveryAddress!.contactPersonName,
                phone: parcel ? controllerOrderModel.receiverDetails!.contactPersonNumber : controllerOrderModel.deliveryAddress!.contactPersonNumber,
                latitude: parcel ? controllerOrderModel.receiverDetails!.latitude : controllerOrderModel.deliveryAddress!.latitude,
                longitude: parcel ? controllerOrderModel.receiverDetails!.longitude : controllerOrderModel.deliveryAddress!.longitude,
                showButton: canMove,
                isStore: parcel ? false : true, isChatAllow: showChatPermission,
                messageOnTap: () => Get.toNamed(RouteHelper.getChatRoute(
                  notificationBody: NotificationBodyModel(
                    orderId: controllerOrderModel.id, customerId: controllerOrderModel.customer!.id,
                  ),
                  user: User(
                    id: controllerOrderModel.customer!.id, fName: controllerOrderModel.customer!.fName,
                    lName: controllerOrderModel.customer!.lName, imageFullUrl: controllerOrderModel.customer!.imageFullUrl,
                      phone: controllerOrderModel.customer?.phone,
                  ),
                )),
                order: order,
              ),

              /// the parcel's kind, or the items
              if(parcel) OrderSectionCard(
                icon: Icons.inventory_2_outlined, title: 'parcel_category'.tr, tone: tone,
                child: controllerOrderModel.parcelCategory != null ? Row(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(12), child: CustomImageWidget(
                    image: '${controllerOrderModel.parcelCategory!.imageFullUrl}',
                    height: 44, width: 44, fit: BoxFit.cover,
                    cacheWidth: context.cacheSize(44),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      controllerOrderModel.parcelCategory!.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: robotoBold.copyWith(fontSize: 14.5, color: t.text),
                    ),
                    if((controllerOrderModel.parcelCategory!.description ?? '').isNotEmpty) Text(
                      controllerOrderModel.parcelCategory!.description!, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: robotoRegular.copyWith(fontSize: 13, height: 1.3, color: t.textMuted),
                    ),
                  ])),
                ]) : Text('no_parcel_category_data_found'.tr, style: robotoMedium.copyWith(fontSize: 14, color: t.textMuted)),
              ) else if(groupedItems.isNotEmpty) OrderSectionCard(
                icon: Icons.shopping_bag_outlined, title: 'item_info'.tr, tone: tone,
                subtitle: '${groupedItems.length} ${groupedItems.length > 1 ? 'items'.tr : 'item'.tr}',
                child: Column(children: [
                  for(int index = 0; index < groupedItems.length; index++) ...[
                    if(index > 0) const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: OrderHairline()),
                    () {
                      final Object item = groupedItems[index];
                      return item is BogoOrderItemGroup
                          ? BogoOrderItemWidget(group: item)
                          : item is BundleOrderItemGroup
                          ? BundleOrderItemWidget(group: item)
                          : OrderItemWidget(order: controllerOrderModel, orderDetails: item as OrderDetailsModel);
                    }(),
                  ],
                ]),
              ),

              /// a cancelled parcel: who cancelled, why, and the return fee
              if(parcel && order.parcelCancellation != null) _cancellationCard(order, t),

              if(controllerOrderModel.orderNote != null && controllerOrderModel.orderNote!.isNotEmpty) OrderSectionCard(
                icon: Icons.sticky_note_2_outlined, title: 'additional_note'.tr, tone: tone,
                child: OrderSoftBox(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Text(controllerOrderModel.orderNote!, style: robotoRegular.copyWith(fontSize: 14, height: 1.4, color: t.text)),
                ),
              ),

              if(hasAttachment) OrderSectionCard(
                icon: Icons.description_outlined, title: 'prescription'.tr, tone: tone,
                child: _pictureGrid(context, controllerOrderModel.orderAttachmentFullUrl!),
              ),

              if(hasProof) OrderSectionCard(
                icon: Icons.verified_outlined, title: 'order_proof'.tr, tone: tone,
                child: _pictureGrid(context, controllerOrderModel.orderProofFullUrl!),
              ),

              /// the bill
              OrderSectionCard(
                icon: Icons.receipt_long_rounded, title: 'billing_summary'.tr, tone: tone,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

                  if(!parcel) OrderBillLine(label: 'item_price'.tr, amount: PriceConverterHelper.convertPrice(itemsPrice)),

                  if(addOnEnabled) ...[
                    OrderBillLine(label: 'addons'.tr, amount: '(+) ${PriceConverterHelper.convertPrice(addOns)}'),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: OrderHairline()),
                    OrderBillLine(label: 'subtotal'.tr, amount: PriceConverterHelper.convertPrice(subTotal), strong: true),
                  ],

                  if(!parcel) OrderBillLine(label: 'discount'.tr, amount: '(-) ${PriceConverterHelper.convertPrice(discount)}'),
                  if(couponDiscount > 0) OrderBillLine(label: 'coupon_discount'.tr, amount: '(-) ${PriceConverterHelper.convertPrice(couponDiscount)}'),
                  if(proDiscount > 0) OrderBillLine(label: 'pro_discount'.tr, amount: '(-) ${PriceConverterHelper.convertPrice(proDiscount)}'),
                  if(referrerBonusAmount > 0) OrderBillLine(label: 'referral_discount'.tr, amount: '(-) ${PriceConverterHelper.convertPrice(referrerBonusAmount)}'),

                  OrderBillLine(label: 'delivery_fee'.tr, amount: '(+) ${PriceConverterHelper.convertPrice(deliveryCharge)}'),

                  if(deliveryTypeAmount != 0) OrderBillLine(
                    label: deliveryTypeAmount > 0 ? 'express_delivery_charge'.tr : 'slightly_delay_delivery'.tr,
                    amount: '(${deliveryTypeAmount > 0 ? '+' : '-'}) ${PriceConverterHelper.convertPrice(deliveryTypeAmount.abs())}',
                  ),

                  OrderBillLine(label: 'delivery_man_tips'.tr, amount: '(+) ${PriceConverterHelper.convertPrice(dmTips)}'),

                  if(extraPackagingAmount > 0) OrderBillLine(label: 'extra_packaging'.tr, amount: '(+) ${PriceConverterHelper.convertPrice(extraPackagingAmount)}'),

                  if(order.additionalCharge != null && order.additionalCharge! > 0) OrderBillLine(
                    label: splash.configModel!.additionalChargeName ?? '', amount: '(+) ${PriceConverterHelper.convertPrice(order.additionalCharge)}',
                  ),

                  if(tax != 0 && !taxIncluded) OrderBillLine(label: 'vat_tax'.tr, amount: '(+) ${PriceConverterHelper.convertPrice(tax)}'),

                  const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: OrderHairline()),

                  if(partialPay!) DottedBorder(
                    options: RoundedRectDottedBorderOptions(
                      color: t.brand,
                      strokeWidth: 1,
                      strokeCap: StrokeCap.butt,
                      dashPattern: const [8, 5],
                      padding: const EdgeInsets.all(0),
                      radius: const Radius.circular(14),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: !restConfModel ? t.brand.withValues(alpha: t.dark ? 0.14 : 0.06) : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(children: [

                        OrderBillLine(label: 'total_amount'.tr, amount: PriceConverterHelper.convertPrice(total), strong: true, amountColor: t.brandDark),

                        OrderBillLine(
                          label: 'paid_by_wallet'.tr, amount: PriceConverterHelper.convertPrice(order.payments![0].amount),
                          strong: !restConfModel,
                        ),

                        OrderBillLine(
                          label: '${order.payments?[1].paymentStatus == 'paid' ? 'paid_by'.tr : 'due_amount'.tr} (${order.payments![1].paymentMethod?.tr})',
                          amount: PriceConverterHelper.convertPrice(order.payments![1].amount),
                          strong: !restConfModel,
                        ),
                      ]),
                    ),
                  ) else Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.tileBorder)),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('total_amount'.tr, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15.5, color: t.brandDark)),
                        if(taxIncluded) Text('vat_tax_inc'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 12, color: t.brandDark)),
                      ])),
                      const SizedBox(width: 10),
                      Flexible(child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(PriceConverterHelper.convertPrice(total), maxLines: 1, textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 24, height: 1.1, color: t.brandDark)),
                      )),
                    ]),
                  ),

                ]),
              ),
            ];

            /// the status header, the arrival window and the page's cards, with an even gap between them
            final List<Widget> body = [
              OrderStatusHeader(
                label: parcel ? 'delivery_id'.tr : 'order_id'.tr,
                number: '#${controllerOrderModel.id}',
                status: controllerOrderModel.orderStatus,
                lines: [
                  if(returnedParcel) (
                    icon: Icons.assignment_return_outlined, label: 'return_date_and_time'.tr,
                    value: order.parcelCancellation?.returnDate != null ? DateConverterHelper.dateTimeStringToDateTime(order.parcelCancellation!.returnDate!) : 'not_set_yet'.tr,
                  ),
                  if(controllerOrderModel.scheduleAt != null && controllerOrderModel.scheduleAt!.isNotEmpty) (
                    icon: Icons.event_rounded, label: (controllerOrderModel.scheduled ?? false) ? 'schedule'.tr : 'order_date'.tr,
                    value: DateConverterHelper.dateTimeStringToDateTime(controllerOrderModel.scheduleAt!),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              EstimatedDeliveryWidget(order: controllerOrderModel, detailsEta: orderController.orderDetailsEta),

              for(int i = 0; i < sections.length; i++) ...[
                if(i > 0) const SizedBox(height: 12),
                sections[i],
              ],
            ];

            return Column(children: [

              Expanded(child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                physics: const ClampingScrollPhysics(),
                child: Center(child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: body),
                )),
              )),

              parcel ? ParcelBottomView(
                orderController: orderController, controllerOrderModel: controllerOrderModel, orderId: widget.orderId!,
                fromLocationScreen: widget.fromLocationScreen, showDeliveryConfirmImage: showDeliveryConfirmImage, total: total,
              ) : RegularOrderBottomView(
                orderController: orderController, controllerOrderModel: controllerOrderModel, fromLocationScreen: widget.fromLocationScreen,
                orderId: widget.orderId!, showDeliveryConfirmImage: showDeliveryConfirmImage, total: total,
              ),

            ]);
          }),
        ),
      ),
    );
  }

  /// A cancelled parcel: the return fee to collect, who cancelled, the reasons and the comment.
  Widget _cancellationCard(OrderModel order, ProfileTokens t) {
    final ParcelCancellation cancellation = order.parcelCancellation!;
    final bool hasReturnFee = cancellation.returnFee != null && cancellation.returnFee! > 0;
    final bool hasReasons = cancellation.reason != null && cancellation.reason!.isNotEmpty;
    final Color softText = t.textSecondary;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: robotoBold.copyWith(fontSize: 13.5, color: t.text)),
    );

    return OrderSectionCard(
      icon: Icons.cancel_outlined, title: OrderUi.statusText(AppConstants.canceled),
      tone: OrderStatusStyle.of(order.orderStatus, dark: t.dark),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        if(hasReturnFee) ...[
          OrderSoftBox(child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(child: Text(
              order.orderStatus == AppConstants.returned ? 'collected_return_fee_from_customer'.tr : 'collect_return_fee_from_customer'.tr,
              style: robotoRegular.copyWith(fontSize: 13.5, height: 1.3, color: softText),
            )),
            const SizedBox(width: 10),
            Flexible(child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(PriceConverterHelper.convertPrice(cancellation.returnFee), maxLines: 1, textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: 15, color: t.text)),
            )),
          ])),
          const SizedBox(height: 10),
        ],

        OrderSoftBox(
          color: t.danger.withValues(alpha: t.dark ? 0.16 : 0.08),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Text('canceled_by'.tr, style: robotoMedium.copyWith(fontSize: 13.5, color: t.danger)),
            const SizedBox(width: 10),
            Expanded(child: Text(
              cancellation.cancelBy?.toTitleCase() ?? '', textAlign: TextAlign.end, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: 13.5, color: t.text),
            )),
          ]),
        ),

        if(hasReasons) ...[
          const SizedBox(height: 14),
          heading('cancellation_reason'.tr),
          OrderSoftBox(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(cancellation.reason!.length, (index) {
              return Padding(
                padding: EdgeInsets.only(top: index == 0 ? 0 : 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Container(height: 5, width: 5, decoration: BoxDecoration(color: softText, shape: BoxShape.circle)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(cancellation.reason![index], style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: softText))),
                ]),
              );
            }),
          )),
        ],

        if(cancellation.note != null) ...[
          const SizedBox(height: 14),
          heading('comments'.tr),
          OrderSoftBox(child: Text(cancellation.note ?? '', style: robotoRegular.copyWith(fontSize: 13.5, height: 1.4, color: softText))),
        ],

      ]),
    );
  }

  /// Pictures (the prescription, the delivery proof) as a grid of rounded thumbnails; a tap opens one full size.
  Widget _pictureGrid(BuildContext context, List<String> urls) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        childAspectRatio: 1.25,
        crossAxisCount: ResponsiveHelper.isTab(context) ? 5 : 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: urls.length,
      itemBuilder: (BuildContext context, index) {
        return InkWell(
          onTap: () => openDialog(context, urls[index]),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: t.cardBorder)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: CustomImageWidget(
                image: urls[index],
                width: double.infinity, height: double.infinity,
                cacheWidth: context.cacheSize(200),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Express delivery adds its charge to the bill and a slightly delayed one deducts it.
  /// Standard delivery — and an order with no delivery type — leaves the total unchanged.
  double _deliveryTypeAmount(OrderModel order) {
    double charge = order.deliveryTypeCharge ?? 0;
    if (order.deliveryType == AppConstants.expressDelivery) {
      return charge;
    } else if (order.deliveryType == AppConstants.slightlyDelayDelivery) {
      return -charge;
    }
    return 0;
  }

  void openDialog(BuildContext context, String imageUrl) => showDialog(
    context: context,
    builder: (BuildContext context) {
      final ProfileTokens t = ProfileTokens.of(context);

      return Dialog(
        backgroundColor: t.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Stack(children: [

          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: PhotoView(
              tightMode: true,
              imageProvider: NetworkImage(imageUrl),
              heroAttributes: PhotoViewHeroAttributes(tag: imageUrl),
            ),
          ),

          /// a round close button that shows on any picture
          Positioned(top: 8, right: 8, child: Material(
            color: Colors.black.withValues(alpha: 0.55), shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Get.back(),
              child: const Padding(padding: EdgeInsets.all(6), child: Icon(Icons.close_rounded, size: 20, color: Colors.white)),
            ),
          )),

        ]),
      );
    },
  );
}
