import 'package:sixam_mart_delivery/common/widgets/profile_tokens.dart';
import 'package:sixam_mart_delivery/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart_delivery/features/notification/widgets/notification_widgets.dart';
import 'package:sixam_mart_delivery/helper/date_converter_helper.dart';
import 'package:sixam_mart_delivery/helper/route_helper.dart';
import 'package:sixam_mart_delivery/common/widgets/custom_app_bar_widget.dart';
import 'package:sixam_mart_delivery/features/notification/widgets/notification_dialog_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationScreen extends StatefulWidget {
  final bool fromNotification;
  const NotificationScreen({super.key, this.fromNotification = false});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();

    Get.find<NotificationController>().getNotificationList();
  }

  /// Widest the list gets; on a tablet or the web it stays centred instead of stretching edge to edge.
  static const double _maxContentWidth = 700;

  @override
  Widget build(BuildContext context) {
    final ProfileTokens t = ProfileTokens.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (widget.fromNotification) {
          Get.offAllNamed(RouteHelper.getInitialRoute());
        } else {
          Future.delayed(Duration.zero, () {
            Get.back();
          });
        }
      },
      child: Scaffold(
        backgroundColor: t.page,
        appBar: CustomAppBarWidget(
          title: 'notification'.tr,
          onBackPressed: () {
            if (widget.fromNotification) {
              Get.offAllNamed(RouteHelper.getInitialRoute());
            } else {
              Get.back();
            }
          },
        ),
        body: GetBuilder<NotificationController>(builder: (notificationController) {
          if (notificationController.notificationList != null) {
            notificationController.saveSeenNotificationCount(notificationController.notificationList!.length);
          }

          // Still loading: a green spinner in the middle.
          if(notificationController.notificationList == null) {
            return Center(child: CircularProgressIndicator(color: t.brand));
          }

          // Nothing yet: the calm empty state (pulling down still refreshes).
          if(notificationController.notificationList!.isEmpty) {
            return RefreshIndicator(
              color: t.brand,
              onRefresh: () async {
                await notificationController.getNotificationList();
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [NotificationEmpty()],
              ),
            );
          }

          return RefreshIndicator(
            color: t.brand,
            onRefresh: () async {
              await notificationController.getNotificationList();
            },
            child: LayoutBuilder(builder: (context, constraints) {
              // Side gutter: 15 on phones, grows on wide screens to centre the list.
              final double side = constraints.maxWidth > _maxContentWidth + 30 ? (constraints.maxWidth - _maxContentWidth) / 2 : 15;

              return ListView.builder(
                itemCount: notificationController.notificationList!.length,
                padding: EdgeInsets.fromLTRB(side, 12, side, 28),
                // Body-level list: no shrinkWrap so items build lazily; AlwaysScrollable keeps
                // pull-to-refresh working even when the list is short.
                physics: const AlwaysScrollableScrollPhysics(),
                itemBuilder: (context, index) {

                  // A day heading goes above the first notification of each day (judged against the one before it, so it
                  // stays put when the list is scrolled back up).
                  DateTime dayOf(String createdAt) {
                    final DateTime moment = DateConverterHelper.dateTimeStringToDate(createdAt);
                    return DateTime(moment.year, moment.month, moment.day);
                  }
                  final DateTime convertedDate = dayOf(notificationController.notificationList![index].createdAt!);
                  final bool addTitle = index == 0 || dayOf(notificationController.notificationList![index - 1].createdAt!) != convertedDate;

                  bool isSeen = notificationController.getSeenNotificationIdList()!.contains(notificationController.notificationList![index].id);

                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                    if(addTitle)
                      NotificationDayHeader(label: DateConverterHelper.convertTodayYesterdayDate(notificationController.notificationList![index].createdAt!)),

                    NotificationTile(
                      notification: notificationController.notificationList![index],
                      unread: !isSeen,
                      onTap: () {
                        notificationController.addSeenNotificationId(notificationController.notificationList![index].id!);

                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return NotificationDialogWidget(notificationModel: notificationController.notificationList![index]);
                          },
                        );
                      },
                    ),

                  ]);
                },
              );
            }),
          );
        }),
      ),
    );
  }
}
