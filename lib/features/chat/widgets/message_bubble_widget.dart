import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/chat/domain/models/conversation_model.dart';
import 'package:sixam_mart_delivery/features/chat/domain/models/message_model.dart';
import 'package:sixam_mart_delivery/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_image_widget.dart';
import 'package:sixam_mart_delivery/features/chat/widgets/image_diaglog_widget.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../common/widgets/custom_snackbar_widget.dart';
import '../../language/controllers/language_controller.dart';
import '../controllers/chat_controller.dart';

/// One message of the chat. The other person's messages sit on the left in a soft white bubble with a thin border and normal text;
/// the delivery man's own sit on the right in the app green with white text. Messages of the same sender in a row are joined
/// (the corner next to the neighbour is squarer), and pictures / files come as small rounded tiles under the text.
class MessageBubbleWidget extends StatelessWidget {
  final Message? previousMessage;
  final Message? nextMessage;
  final Message message;
  final User? user;
  final User? sender;
  final String userType;
  const MessageBubbleWidget({super.key, required this.message, required this.user, required this.userType, required this.sender, required this.previousMessage, required this.nextMessage});

  /// Rounded corner of a bubble, and the squarer one next to a neighbour of the same sender.
  static const double _round = 20;
  static const double _tight = 5;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);
    ChatController chatController = Get.find<ChatController>();
    bool isReply = message.senderId == user!.id;
    bool isLTR = Get.find<LocalizationController>().isLtr;
    String chatTime = chatController.getChatTime(message.createdAt!, nextMessage?.createdAt);
    String previousMessageHasChatTime = previousMessage != null ? chatController.getChatTime(previousMessage!.createdAt!, message.createdAt) : "";
    bool isSameUserWithPreviousMessage = _isSameUserWithPreviousMessage(previousMessage, message);
    bool isSameUserWithNextMessage = _isSameUserWithNextMessage(message, nextMessage);
    final double maxBubbleWidth = math.min(520, MediaQuery.of(context).size.width * 0.78);

    if(userType == AppConstants.admin) {
      isReply = message.senderId != Get.find<ProfileController>().profileModel!.userinfo!.id;
    }

    return (isReply) ? Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        if(chatTime != '')
          Align(alignment: Alignment.center,
            child: Padding(padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault, top: 8),
              child: Text(
                chatController.getChatTime(message.createdAt!, nextMessage?.createdAt),
                style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted),
              ),
            ),
          ),

        Row(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.start, children: [
          (isReply && !isSameUserWithPreviousMessage) || ((isReply && isSameUserWithPreviousMessage) && chatController.getChatTimeWithPrevious(message, previousMessage).isNotEmpty)
              ?
          ClipRRect(
            borderRadius: BorderRadius.circular(20.0),
            child: CustomImageWidget(
              fit: BoxFit.cover, width: 40, height: 40,
              image: user!.imageFullUrl ?? '',
            ),
          ) : isReply ? const SizedBox(width: Dimensions.paddingSizeExtraLarge + 15) : const SizedBox()  ,
          const SizedBox(width: 10),

          Flexible(
            child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start, children: [

              if(message.message != null)  Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxBubbleWidth),
                  child: Container(
                    decoration: BoxDecoration(
                      color: t.card,
                      border: Border.all(color: t.cardBorder),
                      boxShadow: t.cardShadow,
                      borderRadius: isReply && (isSameUserWithNextMessage || isSameUserWithPreviousMessage) ? BorderRadius.only(
                        topLeft: Radius.circular(isSameUserWithNextMessage && isLTR && chatTime ==""? _tight : _round),
                        bottomLeft: Radius.circular( isSameUserWithPreviousMessage && isLTR && previousMessageHasChatTime == "" ? _tight : _round),
                        topRight: Radius.circular(isSameUserWithNextMessage && !isLTR && chatTime ==""? _tight : _round),
                        bottomRight: Radius.circular(isSameUserWithPreviousMessage && !isLTR && previousMessageHasChatTime =="" ? _tight : _round),

                      ) : BorderRadius.circular(_round),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: message.message != null ? 14 : 0, vertical: message.message != null ? 10 : 0),
                    child: Text(message.message ?? '', style: robotoRegular.copyWith(fontSize: 14.5, height: 1.4, color: t.text)),
                  ),
                ),
              ),
              message.filesFullUrl == null ? SizedBox(height:  8.0) : SizedBox.shrink(),

              message.filesFullUrl != null ? GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  childAspectRatio: 1,
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 5,
                ),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: message.filesFullUrl!.length,
                itemBuilder: (BuildContext context, index){
                  return  message.filesFullUrl!.isNotEmpty ? Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      hoverColor: Colors.transparent,
                      onTap: () => showDialog(context: context, builder: (ctx) => ImageDialogWidget(
                        imageUrl: message.filesFullUrl![index],
                      )),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: CustomImageWidget(
                          height: 100, width: 100, fit: BoxFit.cover,
                          image: message.filesFullUrl![index],
                        ),
                      ),
                    ),
                  ) : const SizedBox();
                },
              ) : const SizedBox(),

            ]),
          ),
        ]),
      ]),
    ) :  Container(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            if(chatTime != '')
              Align(alignment: Alignment.center,
                child: Padding(padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault, top: 8),
                  child: Text(
                    chatController.getChatTime(message.createdAt!, nextMessage?.createdAt),
                    style: robotoRegular.copyWith(fontSize: 12, color: t.textMuted),
                  ),
                ),
              ),

            Row(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
              Flexible(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  (message.message != null && message.message!.isNotEmpty) ?  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxBubbleWidth),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: !isReply && (isSameUserWithNextMessage || isSameUserWithPreviousMessage) ? BorderRadius.only(
                          topRight: Radius.circular(isSameUserWithNextMessage && isLTR && chatTime ==""? _tight : _round),
                          bottomRight: Radius.circular( isSameUserWithPreviousMessage && isLTR && previousMessageHasChatTime == "" ? _tight : _round),
                          topLeft: Radius.circular(isSameUserWithNextMessage && !isLTR && chatTime ==""? _tight : _round),
                          bottomLeft: Radius.circular(isSameUserWithPreviousMessage && !isLTR && previousMessageHasChatTime =="" ? _tight : _round),
                        ) : BorderRadius.circular(_round),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: message.message != null ? 14 : 0, vertical: message.message != null ? 10 : 0),
                      child: Text(message.message??'', style: robotoRegular.copyWith(fontSize: 14.5, height: 1.4, color: Colors.white)),
                    ),
                  ) : const SizedBox(),

                  message.filesFullUrl != null ? Directionality(
                    textDirection: TextDirection.rtl,
                    child: GridView.builder(
                      reverse: true,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        childAspectRatio: 1,
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 5,
                      ),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: message.filesFullUrl!.length,
                      itemBuilder: (BuildContext context, index){
                        String fileUrl = message.filesFullUrl![index];
                        bool isImage = _isImageFile(fileUrl);
                        bool isPdf = _isPdfFile(fileUrl);
                        bool isVideo = _isVideoFile(fileUrl);
                        bool isDoc = _isDocFile(fileUrl);

                        return  message.filesFullUrl!.isNotEmpty ? GestureDetector(
                          onTap: () {
                            if(isImage) {
                              showDialog(context: context, builder: (ctx)  =>  ImageDialogWidget(
                                imageUrl: message.filesFullUrl![index],
                              ));
                            } else {
                              _openFile(fileUrl);
                            }
                          },
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: Dimensions.paddingSizeSmall , right:  0,
                              top: (message.message != null && message.message!.isNotEmpty) ? Dimensions.paddingSizeSmall : 0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: isImage ? CustomImageWidget(height: 100, width: 100, fit: BoxFit.cover, image: fileUrl) : Container(height: 100, width: 100,
                                decoration: BoxDecoration(
                                  color: t.card,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: t.cardBorder),
                                ),
                                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Icon(isPdf ? Icons.picture_as_pdf_rounded
                                        : isVideo ? Icons.video_library_rounded
                                        : isDoc ? Icons.description_rounded
                                      : Icons.insert_drive_file_rounded,
                                    size: 36,
                                    color: isPdf ? t.danger
                                        : isVideo ? (t.dark ? const Color(0xFF9DB1FF) : const Color(0xFF3556C9))
                                        : t.brandDark,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    isPdf ? 'PDF'
                                        : isVideo ? 'Video'
                                        : isDoc ? 'DOC'
                                        : 'File',
                                    style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: t.textSecondary),
                                  ),
                                ]),
                              ),
                            ),
                          ),
                        ) : const SizedBox();
                      },
                    ),
                  ) : const SizedBox(),
                ]),
              ),
            ]),
          ]),
    );
  }
  bool _isSameUserWithPreviousMessage(Message? previousConversation, Message? currentConversation){
    if(previousConversation?.senderId == currentConversation?.senderId && previousConversation?.message != null && currentConversation?.message !=null){
      return true;
    }
    return false;
  }

  bool _isSameUserWithNextMessage(Message? currentConversation, Message? nextConversation){
    if(currentConversation?.senderId == nextConversation?.senderId && nextConversation?.message != null && currentConversation?.message !=null){
      return true;
    }
    return false;
  }

  bool _isImageFile(String url) {
    String lowerUrl = url.toLowerCase();
    return lowerUrl.endsWith('.jpg') ||
        lowerUrl.endsWith('.jpeg') ||
        lowerUrl.endsWith('.png') ||
        lowerUrl.endsWith('.gif') ||
        lowerUrl.endsWith('.webp') ||
        lowerUrl.endsWith('.bmp');
  }

  bool _isPdfFile(String url) {
    return url.toLowerCase().endsWith('.pdf');
  }

  bool _isVideoFile(String url) {
    String lowerUrl = url.toLowerCase();
    return lowerUrl.endsWith('.mp4') ||
        lowerUrl.endsWith('.mov') ||
        lowerUrl.endsWith('.avi') ||
        lowerUrl.endsWith('.mkv') ||
        lowerUrl.endsWith('.webm');
  }

  bool _isDocFile(String url) {
    String lowerUrl = url.toLowerCase();
    return lowerUrl.endsWith('.doc') ||
        lowerUrl.endsWith('.docx') ||
        lowerUrl.endsWith('.txt');
  }

  void _openFile(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      showCustomSnackBar('could_not_open_file'.tr);
    }
  }
}
