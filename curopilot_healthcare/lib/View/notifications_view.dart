import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../Controller/notification_controller.dart';
import '../utils/date_utils.dart';
import 'notification_detail_view.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller =
        Get.isRegistered<NotificationController>()
            ? Get.find<NotificationController>()
            : Get.put(NotificationController());

    final Color primaryBlue = const Color(0xFF2E6FF3);
    final Color bgGray = const Color(0xFFF4F6FB);

    return Scaffold(
      backgroundColor: bgGray,
      appBar: AppBar(
        backgroundColor: primaryBlue,
        elevation: 0,
        title: Column(
          children: [
            Text(
              'notifications'.tr,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.0,
              ),
            ),
            Text(
              'system_alerts'.tr,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Obx(
            () =>
                controller.unreadCount > 0
                    ? IconButton(
                      icon: const Icon(
                        Icons.done_all_rounded,
                        color: Colors.white,
                      ),
                      tooltip: 'mark_all_as_read'.tr,
                      onPressed: () => controller.markAllAsRead(),
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Obx(() {
        // ==========================================
        // 📭 PREMIUM EMPTY STATE
        // ==========================================
        if (controller.notifications.isEmpty) {
          return Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder:
                  (context, val, child) => Transform.translate(
                    offset: Offset(0, 20 * (1 - val)),
                    child: Opacity(opacity: val, child: child),
                  ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset('assets/lotties/notification.json', height: 180),
                  const SizedBox(height: 15),
                  Text(
                    'no_active_alerts'.tr,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'notification_empty_message'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // ==========================================
        // 📬 NOTIFICATION LIST
        // ==========================================
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          itemCount: controller.notifications.length,
          itemBuilder: (context, index) {
            final notif = controller.notifications[index];

            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(
                milliseconds: 300 + (index * 100).clamp(0, 500),
              ),
              curve: Curves.easeOutCubic,
              builder:
                  (context, val, child) => Transform.translate(
                    offset: Offset(30 * (1 - val), 0),
                    child: Opacity(opacity: val, child: child),
                  ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Dismissible(
                    key: Key(notif.id),
                    direction: DismissDirection.endToStart,
                    onDismissed:
                        (direction) => controller.deleteNotification(notif.id),

                    // 🔥 Swipe-to-Delete Background
                    background: Container(
                      decoration: BoxDecoration(color: Colors.red.shade500),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 25),
                      child: const Icon(
                        Icons.delete_sweep_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),

                    // 🔥 The Notification Card
                    child: GestureDetector(
                      onTap: () {
                        controller.markAsRead(notif.id);
                        Get.to(
                          () => NotificationDetailView(notification: notif),
                          transition: Transition.rightToLeftWithFade,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color:
                              notif.isRead
                                  ? Colors.white
                                  : primaryBlue.withOpacity(0.04),
                          border: Border.all(
                            color:
                                notif.isRead
                                    ? Colors.grey.shade200
                                    : primaryBlue.withOpacity(0.3),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  notif.isRead
                                      ? Colors.black.withOpacity(0.02)
                                      : primaryBlue.withOpacity(0.08),
                              blurRadius: notif.isRead ? 10 : 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // State Icon
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color:
                                    notif.isRead
                                        ? Colors.grey.shade50
                                        : primaryBlue.withOpacity(0.1),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      notif.isRead
                                          ? Colors.grey.shade200
                                          : primaryBlue.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                notif.isRead
                                    ? Icons.notifications_none_rounded
                                    : Icons.notifications_active_rounded,
                                color:
                                    notif.isRead
                                        ? Colors.grey.shade400
                                        : primaryBlue,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Text Content
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          notif.title,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight:
                                                notif.isRead
                                                    ? FontWeight.w700
                                                    : FontWeight.w900,
                                            color:
                                                notif.isRead
                                                    ? Colors.black87
                                                    : Colors.black,
                                            letterSpacing: 0.3,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (!notif.isRead)
                                        Container(
                                          margin: const EdgeInsets.only(
                                            left: 8,
                                            top: 2,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.red.shade500,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.red.withOpacity(
                                                  0.3,
                                                ),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Text(
                                            'new'.tr,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    notif.message,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight:
                                          notif.isRead
                                              ? FontWeight.w500
                                              : FontWeight.w600,
                                      color:
                                          notif.isRead
                                              ? Colors.grey.shade600
                                              : Colors.black87,
                                      height: 1.5,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    formatIST(
                                      notif.timestamp,
                                      pattern: 'dd MMM yyyy • hh:mm a ',
                                    ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color:
                                          notif.isRead
                                              ? Colors.grey.shade400
                                              : primaryBlue.withOpacity(0.6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
