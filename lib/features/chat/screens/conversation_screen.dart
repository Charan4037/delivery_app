import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart_delivery/features/chat/controllers/chat_controller.dart';
import 'package:sixam_mart_delivery/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart_delivery/features/chat/domain/models/conversation_model.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/util/app_constants.dart';
import 'package:sixam_mart_delivery/util/dimensions.dart';
import 'package:sixam_mart_delivery/util/enums.dart';
import 'package:sixam_mart_delivery/util/styles.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_snackbar_widget.dart';
import 'package:sixam_mart_delivery/common/widgets/paginated_sliver_list_view_widget.dart';
import 'package:sixam_mart_delivery/features/chat/widgets/conversation_tile_widget.dart';
import 'package:sixam_mart_delivery/features/chat/widgets/search_field_widget.dart';

import '../../auth/controllers/auth_controller.dart';
import '../../../common/widgets/sliver_delegate.dart';
import '../../profile/controllers/profile_controller.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> with TickerProviderStateMixin{
  /// Widest the list gets (centred on tablets and the web build).
  static const double _maxContentWidth = 760;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  bool isRideActive = AppConstants.appMode == AppMode.ride;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initCall();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _initCall() {
    if(Get.find<AuthController>().isLoggedIn()) {
      Get.find<ProfileController>().getProfile();
      Get.find<ChatController>().setType('customer', willUpdate: false);
      Get.find<ChatController>().getConversationList(1, type: Get.find<ChatController>().type);

    }
  }

  void _decideTabFromSearchResult(ConversationsModel? conversation) {
    String? type = 'customer';
    if(conversation != null && conversation.conversations != null && conversation.conversations!.isNotEmpty) {
      if (conversation.conversations!.first.senderType == AppConstants.deliveryMan) {
        type = conversation.conversations!.first.receiverType;
      } else {
        type = conversation.conversations!.first.senderType;
      }
    }

    if(type == AppConstants.vendor && !_tabController.indexIsChanging) {
      _tabController.animateTo(1);
      Get.find<ChatController>().setType('vendor');
      Get.find<ChatController>().setTabSelect();
    } else if(type == AppConstants.customer && !_tabController.indexIsChanging) {
      _tabController.animateTo(0);
      Get.find<ChatController>().setType('customer');
      Get.find<ChatController>().setTabSelect();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return GetBuilder<ChatController>(builder: (chatController) {
      ConversationsModel? conversation0;
      if(chatController.searchConversationModel != null) {
        conversation0 = chatController.searchConversationModel;
        //_decideTabFromSearchResult(conversation0);
      } else {
        conversation0 = chatController.conversationModel;
      }

      return Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(title: 'conversation'.tr),
        body: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Column(children: [

            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
              child: SearchFieldWidget(
                controller: _searchController,
                hint: 'search'.tr,
                suffixIcon: chatController.searchConversationModel != null ? Icons.close : Icons.search,
                onSubmit: (String text) {
                  if(_searchController.text.trim().isNotEmpty) {
                    chatController.searchConversation(_searchController.text.trim(), type: chatController.type);
                  } else {
                    showCustomSnackBar('write_somethings'.tr);
                  }
                },
                iconPressed: () {
                  if(chatController.searchConversationModel != null) {
                    _searchController.text = '';
                    chatController.removeSearchMode();
                    chatController.getConversationList(1, type: chatController.type);
                  } else {
                    if(_searchController.text.trim().isNotEmpty) {
                      chatController.searchConversation(_searchController.text.trim(), type: chatController.type);
                    } else {
                      showCustomSnackBar('write_somethings'.tr);
                    }
                  }
                },
              ),
            ),

            // Conversation List
            Expanded(child: RefreshIndicator(
              onRefresh: () async {
                await chatController.getConversationList(1, type: chatController.type);
              },
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [

                  // Sticky switch: Customer | Store
                  if(!isRideActive) SliverPersistentHeader(
                    pinned: true,
                    delegate: SliverDelegate(height: 66, child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                      color: t.page,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: t.segmentTrack, borderRadius: BorderRadius.circular(14)),
                        child: TabBar(
                          controller: _tabController,
                          isScrollable: false,
                          dividerColor: Colors.transparent,
                          labelPadding: EdgeInsets.zero,
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: BoxDecoration(color: t.brand, borderRadius: BorderRadius.circular(11), boxShadow: t.segmentChipShadow),
                          splashBorderRadius: BorderRadius.circular(11),
                          overlayColor: WidgetStateProperty.all(Colors.transparent),
                          labelColor: Colors.white,
                          unselectedLabelColor: t.textSecondary,
                          labelStyle: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                          unselectedLabelStyle: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
                          tabs: [
                            Tab(height: 38, child: Text('customer'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                            Tab(height: 38, child: Text('store'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ],
                          onTap: (int index){
                            if(index == 0){
                              chatController.setType('customer');
                              chatController.setTabSelect();
                            } else {
                              chatController.setType('vendor');
                              chatController.setTabSelect();
                            }
                            if(chatController.searchConversationModel == null) {
                              chatController.getConversationList(1, type: chatController.type);
                            } else {
                              chatController.searchConversation(_searchController.text.trim(), type: chatController.type);
                            }
                          },
                        ),
                      ),
                    )),
                  ),

                  // Conversation List
                  (conversation0 != null && conversation0.conversations != null) ?
                    conversation0.conversations!.isNotEmpty ?
                    conversationList(chatController, conversation0)
                    : SliverFillRemaining(hasScrollBody: false, child: Center(child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Container(
                            height: 84, width: 84,
                            decoration: BoxDecoration(color: t.tileBg, shape: BoxShape.circle, border: Border.all(color: t.tileBorder, width: 1.5)),
                            child: Icon(Icons.chat_bubble_outline_rounded, size: 38, color: t.brandDark),
                          ),
                          const SizedBox(height: 18),
                          Text('no_conversation_found'.tr, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: 17, color: t.text)),
                        ]),
                      )))
                  : const SliverFillRemaining(hasScrollBody: false, child: Center(child: CircularProgressIndicator())),

                ],
              ),
            )),

          ]),
        )),
      );
    });
  }


  Widget conversationList(ChatController chatController, ConversationsModel? conversation0) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      sliver: PaginatedSliverListViewWidget(
        scrollController: _scrollController,
        onPaginate: (int? offset) => chatController.getConversationList(offset!),
        totalSize: conversation0?.totalSize,
        offset: conversation0?.offset,
        enabledPagination: chatController.searchConversationModel == null,
        itemCount: conversation0?.conversations?.length ?? 0,
        itemBuilder: (context, index) {

          Conversation conversation = conversation0!.conversations![index];

          User? user;
          String? type;
          if(conversation.senderType == AppConstants.deliveryMan) {
            user = conversation.receiver;
            type = conversation.receiverType;
          } else {
            user = conversation.sender;
            type = conversation.senderType;
          }

          bool unSeen = conversation.lastMessage?.isSeen == 0 && conversation.unreadMessageCount! > 0 && conversation.lastMessage!.senderId != user?.id;
          bool showCount = conversation.unreadMessageCount! > 0 && conversation.lastMessage!.senderId == user?.id;

          return ConversationTile(
            name: user != null ? '${user.fName} ${user.lName}' : '${type!.tr} ${'deleted'.tr}',
            imageUrl: user != null ? user.imageFullUrl : '',
            preview: user != null ? (conversation.lastMessage!.message ?? 'attachment_sent'.tr) : '',
            timeLabel: DateConverterHelper.beforeTimeFormat(conversation.lastMessageTime!),
            unread: unSeen || showCount,
            unreadCount: showCount ? conversation.unreadMessageCount! : 0,
            onTap: () {
              if(user != null) {
                Get.toNamed(RouteHelper.getChatRoute(
                  notificationBody: NotificationBodyModel(
                    type: conversation.senderType,
                    notificationType: NotificationType.message,
                    customerId: type == AppConstants.customer ? user.userId : null,
                    vendorId: type == AppConstants.vendor ? user.vendorId : null,
                  ),
                  conversationId: conversation.id,
                ))!.then((value) => Get.find<ChatController>().getConversationList(1, type: chatController.type));
              } else {
                showCustomSnackBar('${'sorry_cannot_view_this_conversation'.tr} ${type!.tr} ${'may_have_been_removed_from'.tr} ${AppConstants.appName}');
              }
            },
          );
        },
      ),
    );
  }
}

enum UserType {
  user,
  customer,
  admin,
  vendor,
}
