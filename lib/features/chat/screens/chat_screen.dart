import 'dart:io';
import 'dart:math' as math;
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart_delivery/features/chat/controllers/chat_controller.dart';
import 'package:sixam_mart_delivery/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart_delivery/features/chat/domain/models/conversation_model.dart';
import 'package:sixam_mart_delivery/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart_delivery/helper/responsive_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/images.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/paginated_list_view_widget.dart';
import 'package:sixam_mart_delivery/features/chat/widgets/message_bubble_widget.dart';

import '../../../common/widgets/custom_asset_image_widget.dart';

class ChatScreen extends StatefulWidget {
  final NotificationBodyModel? notificationBody;
  final User? user;
  final int? conversationId;
  final bool fromNotification;
  final bool? fromSupport;
  const ChatScreen({super.key, required this.notificationBody, required this.user, this.conversationId, this.fromNotification = false, this.fromSupport});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  /// Widest the chat gets (centred on tablets and the web build).
  static const double _maxContentWidth = 760;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _inputMessageController = TextEditingController();
  late bool _isLoggedIn;
  final FocusNode _inputMessageFocus = FocusNode();

  @override
  void initState() {
    super.initState();

    _isLoggedIn = Get.find<AuthController>().isLoggedIn();
    Get.find<ChatController>().getMessages(1, widget.notificationBody!, widget.user, widget.conversationId, firstLoad: true);

    if(widget.fromSupport!){
      Get.find<ChatController>().updateShowFaq(true);
    } else {
      Get.find<ChatController>().updateShowFaq(false);
    }

  }

  @override
  void dispose() {
    _scrollController.dispose();
    _inputMessageController.dispose();
    _inputMessageFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<ChatController>(builder: (chatController) {

      // String? baseUrl = '';
      // if(widget.notificationBody!.customerId != null || (widget.notificationBody!.conversationId != null && widget.notificationBody!.type == 'user')) {
      //   baseUrl = ImageType.customer_image_url.name;
      // }else {
      //   baseUrl = ImageType.store_image_url.name;
      // }

      bool showFaq = chatController.showFaqQuestions &&  chatController.messageModel != null
          && Get.find<SplashController>().configModel!.riderFaqs != null && Get.find<SplashController>().configModel!.riderFaqs!.isNotEmpty;

      final String receiverName = chatController.messageModel != null ? '${chatController.messageModel!.conversation!.receiver!.fName ?? ''}'
          ' ${chatController.messageModel!.conversation!.receiver!.lName ?? ''}' : 'receiver_name'.tr;
      final String receiverPhone = chatController.messageModel != null ? chatController.messageModel!.conversation!.receiver!.phone ?? widget.user?.phone??'' : '';

      return PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, result) async{
          if(widget.fromNotification && !didPop) {
            Get.offAllNamed(RouteHelper.getInitialRoute());
          }else {
            return;
          }
        },
        child: Scaffold(
          backgroundColor: t.page,

          /// the other person: round picture, name and phone
          appBar: AppBar(
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: t.text),
              onPressed: () {
                if(widget.fromNotification){
                  Get.offAllNamed(RouteHelper.getInitialRoute());
                }else{
                  Get.back();
                }
              },
            ),
            titleSpacing: 0,
            title: Row(children: [
              Container(
                width: 42, height: 42, padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.2)),
                child: ClipOval(child: CustomImageWidget(
                  image: '${chatController.messageModel != null ? chatController.messageModel!.conversation!.receiver!.imageFullUrl : ''}',
                  fit: BoxFit.cover, height: 38, width: 38,
                )),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(
                  receiverName, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 16.5, height: 1.2, color: t.text),
                ),
                if(receiverPhone.isNotEmpty) Text(
                  receiverPhone, maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(fontSize: 12.5, color: t.textMuted),
                ),
              ])),
            ]),
            backgroundColor: t.card,
            surfaceTintColor: Colors.transparent,
            shape: Border(bottom: BorderSide(color: t.cardBorder)),
            scrolledUnderElevation: 0,
            elevation: 0,
          ),

          body: _isLoggedIn ? SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: LayoutBuilder(builder: (context, box) {
                  /// On a short screen (landscape, keyboard open) the writing area may take half of what is left and scrolls inside.
                  final double composerMaxHeight = math.max(120, box.maxHeight * 0.55);

                  return Column(children: [

                    Expanded(child: chatController.messageModel != null ? chatController.messageModel!.messages!.isNotEmpty ? PaginatedListViewWidget(
                      scrollController: _scrollController,
                      totalSize: chatController.messageModel?.totalSize,
                      offset: chatController.messageModel?.offset,
                      showLoadingInUpper: true,
                      onPaginate: (int? offset) async => await chatController.getMessages(
                        offset!, widget.notificationBody!, widget.user, widget.conversationId,
                      ),
                      productView: Expanded(
                        child: ListView.builder(
                          controller: _scrollController,
                          physics: const ClampingScrollPhysics(),
                          padding: const EdgeInsets.only(top: 8, bottom: 8),
                          //shrinkWrap: true,
                          reverse: true,
                          itemCount: chatController.messageModel!.messages!.length + (showFaq ? 1 : 0),
                          itemBuilder: (context, index) {
                            // index 0 in a reversed list appears at the bottom (above the input bar)
                            if (showFaq && index == 0) {
                              return _FaqCard(chatController: chatController);
                            }
                            final messageIndex = showFaq ? index - 1 : index;
                            return MessageBubbleWidget(
                              previousMessage: messageIndex == 0 ? null : chatController.messageModel?.messages?.elementAt(messageIndex-1),
                              message: chatController.messageModel!.messages![messageIndex],
                              nextMessage: messageIndex == (chatController.messageModel!.messages!.length - 1) ? null : chatController.messageModel?.messages?.elementAt(messageIndex+1),
                              user: chatController.messageModel!.conversation!.receiver,
                              sender: chatController.messageModel!.conversation!.sender,
                              userType: widget.notificationBody!.adminId != null ? AppConstants.admin : widget.notificationBody!.customerId != null || (widget.notificationBody!.conversationId != null && widget.notificationBody!.type == 'user')
                                  ? AppConstants.user : AppConstants.vendor,
                            );
                          },
                        ),
                      ),
                    ) : showFaq ? ListView.builder(
                        controller: _scrollController,
                        reverse: true,
                        physics: const ClampingScrollPhysics(),
                        itemCount: 1,
                        itemBuilder: (context, index) {
                          return _FaqCard(chatController: chatController);
                        },
                      ) : const SizedBox() : const Center(child: CircularProgressIndicator())),

                    (chatController.messageModel != null && (chatController.messageModel!.status! || chatController.messageModel!.messages!.isEmpty)) ? ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: composerMaxHeight),
                      child: Container(
                        decoration: BoxDecoration(color: t.card, border: Border(top: BorderSide(color: t.cardBorder))),
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                        child: SingleChildScrollView(
                          reverse: true,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                            // Images Preview
                            chatController.chatImage!.isNotEmpty ? SizedBox(height: 92,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                shrinkWrap: true,
                                itemCount: chatController.chatImage!.length,
                                itemBuilder: (BuildContext context, index){
                                  return  chatController.chatImage!.isNotEmpty ? Padding(
                                    padding: const EdgeInsets.fromLTRB(0, 6, 10, 6),
                                    child: Stack(clipBehavior: Clip.none, children: [

                                      Container(width: 80, height: 80,
                                        decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: const BorderRadius.all(Radius.circular(16)), border: Border.all(color: t.cardBorder)),
                                        child: ClipRRect(
                                          borderRadius: const BorderRadius.all(Radius.circular(16)),
                                          child: ResponsiveHelper.isWeb() ? Image.network(
                                            chatController.chatImage![index].path, width: 80, height: 80, fit: BoxFit.cover,
                                          ) : Image.file(
                                            File(chatController.chatImage![index].path), width: 80, height: 80, fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),

                                      Positioned(top: -6, right: -6,
                                        child: _RemoveButton(onTap: () => chatController.removeImage(index)),
                                      )],
                                    ),
                                  ) : const SizedBox();
                                },
                              ),
                            ) : const SizedBox(),

                            // Video Preview
                            (chatController.pickedVideoFile != null || chatController.pickedWebVideoFile != null) ? _AttachmentChip(
                              icon: Icons.video_library_rounded,
                              name: chatController.pickedVideoFile?.name ?? chatController.pickedWebVideoFile?.name ?? '',
                              size: chatController.videoSize > 0 ? '${chatController.videoSize.toStringAsFixed(2)} MB' : '',
                              onRemove: () => chatController.pickVideoFile(true),
                            ) : const SizedBox(),

                            // Files Preview
                            (chatController.objFile!.isNotEmpty || chatController.objWebFile!.isNotEmpty) ? SizedBox(
                              height: 66,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                shrinkWrap: true,
                                itemCount: ResponsiveHelper.isWeb() ? chatController.objWebFile?.length : chatController.objFile?.length,
                                itemBuilder: (BuildContext context, index) {
                                  String fileName = '';
                                  if (ResponsiveHelper.isWeb()) {
                                    fileName = chatController.objWebFile![index].name;
                                  } else {
                                    fileName = chatController.objFile![index].name;
                                  }

                                  return _AttachmentChip(
                                    icon: fileName.endsWith('.pdf') ? Icons.picture_as_pdf_rounded : Icons.description_rounded,
                                    name: fileName,
                                    size: (chatController.fileSizeList.isNotEmpty && index < chatController.fileSizeList.length) ? '${chatController.fileSizeList[index].toStringAsFixed(2)} MB' : '',
                                    onRemove: () => chatController.pickFile(true, index: index),
                                    inList: true,
                                  );
                                },
                              ),
                            ) : const SizedBox(),

                            (chatController.isLoading && chatController.chatImage!.isNotEmpty)
                                ? Align(alignment: AlignmentDirectional.centerEnd, child: Padding(
                              padding: const EdgeInsets.only(right: 4, left: 4, top: 4, bottom: 6),
                              child: Text(
                                '${'uploading'.tr} ${chatController.chatImage?.length} ${'images'.tr}',
                                style: robotoMedium.copyWith(fontSize: 12.5, color: t.textMuted),
                              ),
                            )) : const SizedBox(),

                            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Expanded(
                                child: Container(
                                  constraints: const BoxConstraints(minHeight: 48),
                                  decoration: BoxDecoration(
                                    color: t.neutralTileBg,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(color: t.neutralTileBorder),
                                  ),
                                  child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                                    //Emoji
                                    InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () {
                                        _inputMessageFocus.unfocus();
                                        chatController.toggleEmojiPicker();
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Icon(Icons.emoji_emotions_outlined, color: t.textMuted, size: 26),
                                      ),
                                    ),

                                    // text editing button
                                    Expanded(
                                      child: TextField(
                                        inputFormatters: [LengthLimitingTextInputFormatter(Dimensions.messageInputLength)],
                                        controller: _inputMessageController,
                                        textCapitalization: TextCapitalization.sentences,
                                        style: robotoRegular.copyWith(color: t.text),
                                        keyboardType: TextInputType.multiline,
                                        minLines: 1,
                                        maxLines: 4,
                                        decoration: InputDecoration(
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          filled: false,
                                          isDense: true,
                                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                                          hintText: 'type_here'.tr,
                                          hintStyle: robotoRegular.copyWith(color: t.textMuted, fontSize: Dimensions.fontSizeDefault),
                                        ),
                                        onSubmitted: (String newText) {
                                          if(newText.trim().isNotEmpty && !Get.find<ChatController>().isSendButtonActive) {
                                            Get.find<ChatController>().toggleSendButtonActivity();
                                          }else if(newText.isEmpty && Get.find<ChatController>().isSendButtonActive) {
                                            Get.find<ChatController>().toggleSendButtonActivity();
                                          }
                                        },
                                        onChanged: (String newText) {
                                          if(newText.trim().isNotEmpty && !Get.find<ChatController>().isSendButtonActive) {
                                            Get.find<ChatController>().toggleSendButtonActivity();
                                          }else if(newText.isEmpty && Get.find<ChatController>().isSendButtonActive) {
                                            Get.find<ChatController>().toggleSendButtonActivity();
                                          }
                                        },
                                      ),
                                    ),

                                    //pick image button
                                    InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () async {
                                        Get.find<ChatController>().pickImage(false);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(9),
                                        child: Image.asset(Images.image, width: 24, height: 24, color: t.brandDark),
                                      ),
                                    ),

                                    MenuAnchor(
                                      builder: (BuildContext context, MenuController controller, Widget? child) {
                                        return InkWell(
                                          customBorder: const CircleBorder(),
                                          onTap: () async {
                                            FocusManager.instance.primaryFocus?.unfocus();
                                            _inputMessageFocus.unfocus();

                                            if (controller.isOpen) {
                                              controller.close();
                                            } else {
                                              controller.open();
                                            }
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.fromLTRB(9, 9, 12, 9),
                                            child: CustomAssetImageWidget(image: Images.fileIcon, width: 24, height: 24, color: t.brandDark),
                                          ),
                                        );
                                      },
                                      menuChildren: List<MenuItemButton>.generate(2, (int index) => MenuItemButton(
                                        onPressed: () {
                                          if(index == 0) {
                                            Get.find<ChatController>().pickFile(false);
                                          } else {
                                            Get.find<ChatController>().pickVideoFile(false);
                                          }
                                        },
                                        child: Row(
                                          children: [
                                            Icon(index == 0 ? Icons.file_copy_outlined : Icons.video_collection_outlined, size: 18, color: t.brand),
                                            const SizedBox(width: Dimensions.paddingSizeSmall),

                                            Text(index == 0 ? 'pick_files'.tr : 'pick_video'.tr, style: robotoMedium),
                                          ],
                                        ),
                                      ),
                                      ),
                                    ),

                                  ]),
                                ),
                              ),
                              const SizedBox(width: 8),

                              GetBuilder<ChatController>(builder: (chatController) {
                                return !chatController.isLoading ? InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () async {
                                    if(chatController.isSendButtonActive) {
                                      int totalAttachments = (chatController.chatImage?.length ?? 0) +
                                          (chatController.objFile?.length ?? 0) +
                                          (chatController.pickedVideoFile != null ? 1 : 0);

                                      if(totalAttachments > 3){
                                        showCustomSnackBar('you_do_not_send_more_then_3_photos'.tr);
                                      }else{
                                        chatController.sendMessage(
                                          message: _inputMessageController.text, notificationBody: widget.notificationBody, conversationId: widget.conversationId,
                                        ).then((success) {
                                          _inputMessageController.clear();
                                          if(success){
                                            WidgetsBinding.instance.addPostFrameCallback((_) {
                                              if (_scrollController.hasClients) {
                                                _scrollController.animateTo(
                                                  0.0,
                                                  duration: const Duration(milliseconds: 300),
                                                  curve: Curves.easeOut,
                                                );
                                              }
                                            });
                                            Future.delayed(const Duration(seconds: 2),() {
                                              chatController.getMessages(1, widget.notificationBody!, widget.user, widget.conversationId);
                                            });
                                          }
                                        });
                                      }

                                    }else{
                                      showCustomSnackBar('write_somethings'.tr);
                                    }
                                  },
                                  child: Container(
                                    height: 48, width: 48, alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: chatController.isSendButtonActive ? t.brand : t.neutralTileBg,
                                      border: chatController.isSendButtonActive ? null : Border.all(color: t.neutralTileBorder),
                                    ),
                                    child: Image.asset(
                                      Images.send, width: 22, height: 22,
                                      color: chatController.isSendButtonActive ? Colors.white : t.textMuted,
                                    ),
                                  ),
                                ) : SizedBox(
                                  height: 48, width: 48,
                                  child: Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: t.brand))),
                                );
                              }),
                            ]),

                            if (chatController.isEmojiPickerVisible)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: SizedBox(
                                  height: math.min(250, math.max(160, box.maxHeight * 0.4)),
                                  child: EmojiPicker(
                                    onEmojiSelected: (category, emoji) {
                                      if (!chatController.isSendButtonActive) {
                                        chatController.toggleSendButtonActivity();
                                      }
                                    },
                                    textEditingController: _inputMessageController,
                                    config: Config(
                                      checkPlatformCompatibility: true,
                                      emojiViewConfig: EmojiViewConfig(
                                        backgroundColor: t.card,
                                        emojiSizeMax: 28 * (foundation.defaultTargetPlatform == TargetPlatform.iOS ?  1.20 :  1.0),
                                      ),
                                      skinToneConfig: const SkinToneConfig(),
                                      categoryViewConfig: CategoryViewConfig(backgroundColor: t.card, indicatorColor: t.brand, iconColorSelected: t.brand),
                                      bottomActionBarConfig: BottomActionBarConfig(backgroundColor: t.card, buttonIconColor: t.textMuted),
                                      searchViewConfig: SearchViewConfig(backgroundColor: t.card),
                                    ),
                                  ),
                                ),
                              ),
                          ]),
                        ),
                      ),
                    ) : const SizedBox(),
                  ]);
                }),
              ),
            ),
          ) : const Center(child: Text('Not Login')),
        ),
      );
    }
    );
  }
}

/// The help questions a support chat starts with: a white card with the title and a close button, and one soft box per question.
/// Tapping a question sends it and hides the card.
class _FaqCard extends StatelessWidget {
  final ChatController chatController;
  const _FaqCard({required this.chatController});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    final faqs = Get.find<SplashController>().configModel?.riderFaqs;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Container(
        decoration: BoxDecoration(
          color: t.card, borderRadius: BorderRadius.circular(18),
          border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [

          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, end: 6, top: 6),
            child: Row(children: [
              Expanded(child: Text('faqs'.tr, style: robotoBold.copyWith(fontSize: 15.5, color: t.text))),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => chatController.updateShowFaq(false, isUpdate: true),
                icon: Icon(Icons.close_rounded, size: 20, color: t.textMuted),
              ),
            ]),
          ),

          ListView.separated(
            itemCount: faqs?.length ?? 0,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            itemBuilder: (context, faqIndex) {
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  chatController.sendMessage(
                    message: faqs?[faqIndex].id?.toString() ?? '',
                    notificationBody: null,
                    conversationId: null,
                    fromFaq: true,
                  );
                  chatController.updateShowFaq(false, isUpdate: true);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: t.tileBg, borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: t.tileBorder),
                  ),
                  child: Text(faqs?[faqIndex].question ?? '', style: robotoMedium.copyWith(fontSize: 14, height: 1.35, color: t.text)),
                ),
              );
            },
            separatorBuilder: (context, index) {
              return const SizedBox(height: 8);
            },
          ),

        ]),
      ),
    );
  }
}

/// The small round "x" on the corner of a picture or file that is waiting to be sent.
class _RemoveButton extends StatelessWidget {
  final VoidCallback onTap;
  const _RemoveButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        height: 24, width: 24,
        decoration: BoxDecoration(color: t.card, shape: BoxShape.circle, border: Border.all(color: t.cardBorder), boxShadow: t.cardShadow),
        child: Icon(Icons.close_rounded, color: t.danger, size: 15),
      ),
    );
  }
}

/// A file or video waiting to be sent: a soft chip with an icon, the (shortened) name, the size and the remove button.
class _AttachmentChip extends StatelessWidget {
  final IconData icon;
  final String name;
  final String size;
  final VoidCallback onRemove;
  /// Inside a sideways list: a fixed-width chip with a gap after it.
  final bool inList;
  const _AttachmentChip({required this.icon, required this.name, required this.size, required this.onRemove, this.inList = false});

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    final Widget chip = Container(
      constraints: BoxConstraints(maxWidth: inList ? 230 : double.infinity),
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
      decoration: BoxDecoration(color: t.neutralTileBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.neutralTileBorder)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          height: 34, width: 34,
          decoration: BoxDecoration(color: t.tileBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: t.tileBorder)),
          child: Icon(icon, size: 19, color: t.brandDark),
        ),
        const SizedBox(width: 10),
        Flexible(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 13, color: t.text)),
          if(size.isNotEmpty) Text(size, maxLines: 1, style: robotoRegular.copyWith(fontSize: 11.5, color: t.textMuted)),
        ])),
      ]),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(0, 6, inList ? 12 : 0, 6),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: inList ? 1 : null,
        child: Stack(clipBehavior: Clip.none, children: [
          chip,
          PositionedDirectional(top: -6, end: -6, child: _RemoveButton(onTap: onRemove)),
        ]),
      ),
    );
  }
}
