import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../Models/MotorcycleModel.dart';
import '../../Models/NotificationModel.dart';
import '../../Services/FirebaseServices.dart';

class NotificationViewModel extends ChangeNotifier {
  List<NotificationModel> notifications = [];

  bool isLoading = false;
  String? errorMessage;

  NotificationViewModel() {
    _listenToNotifications();
  }

  // ============================================================
  // LISTEN TO NOTIFICATIONS
  // ============================================================

  void _listenToNotifications() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    isLoading = true;
    notifyListeners();

    FirebaseServices.streamNotficationss(user.uid).listen(
          (data) {
        notifications = data;
        isLoading = false;
        errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        isLoading = false;
        errorMessage = 'Failed to load notifications';
        notifyListeners();
      },
    );
  }

  // ============================================================
  // GET NOTIFICATIONS
  // ============================================================

  Stream<List<NotificationModel>> getNotifications() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return FirebaseServices.streamNotficationss(user.uid);
  }

  // ============================================================
  // UNREAD COUNT
  // ============================================================

  int getUnreadCount(List<NotificationModel> notifications) {
    return notifications
        .where(
          (notification) =>
      notification.status.toLowerCase() == 'unread',
    )
        .length;
  }

  // ============================================================
  // CHECK MOTORCYCLE RENEWAL
  // ============================================================

  Future<void> checkMotorcycleRenewal(
      MotorcycleModel motorcycle,
      ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final renewalDate =
    motorcycle.subscriptionRenewalDate.toDate();

    final today = DateTime.now();

    // Remove the time from today's date
    final todayDate = DateTime(
      today.year,
      today.month,
      today.day,
    );

    // Remove the time from the original renewal date
    final renewalDateOnly = DateTime(
      renewalDate.year,
      renewalDate.month,
      renewalDate.day,
    );

    // ============================================================
    // DO NOT CREATE A RENEWAL NOTIFICATION BEFORE
    // THE ORIGINAL RENEWAL DATE
    // ============================================================

    if (todayDate.isBefore(renewalDateOnly)) {
      return;
    }

    // ============================================================
    // CHECK IF TODAY IS EXACTLY 7 DAYS FROM
    // THE PREVIOUS RENEWAL DATE
    //
    // Example:
    //
    // Original date: 10/09/2026
    //
    // 17/09/2026 -> 7 days
    // 24/09/2026 -> 14 days
    // 01/10/2026 -> 21 days
    //
    // All of them are multiples of 7.
    // ============================================================

    final difference =
        todayDate.difference(renewalDateOnly).inDays;

    if (difference % 7 != 0) {
      return;
    }

    // ============================================================
    // PREVENT DUPLICATE NOTIFICATION ON THE SAME DAY
    // ============================================================

    final alreadyCreated = notifications.any((notification) {
      if (notification.type != 'renewal') {
        return false;
      }

      if (notification.motorcycleId != motorcycle.id) {
        return false;
      }

      if (notification.createdAt == null) {
        return false;
      }

      final notificationDate =
      notification.createdAt!;

      return notificationDate.year == todayDate.year &&
          notificationDate.month == todayDate.month &&
          notificationDate.day == todayDate.day;
    });

    if (alreadyCreated) {
      return;
    }

    // ============================================================
    // CREATE NOTIFICATION
    // ============================================================

    await _createRenewalNotification(
      managerId: user.uid,
      motorcycleId: motorcycle.id,
    );
  }

  // ============================================================
  // CREATE RENEWAL NOTIFICATION
  // ============================================================

  Future<void> _createRenewalNotification({
    required String managerId,
    required String motorcycleId,
  }) async {
    final notification = NotificationModel(
      userId: managerId,
      title: '',
      body: '',
      type: 'renewal',
      status: 'unread',
      motorcycleId: motorcycleId,
    );

    await FirebaseServices.addNotification(
      notification,
    );
  }

  // ============================================================
  // CHECK ALL MOTORCYCLES
  // ============================================================

  Future<void> checkAllMotorcyclesRenewals(
      List<MotorcycleModel> motorcycles,
      ) async {
    for (final motorcycle in motorcycles) {
      await checkMotorcycleRenewal(motorcycle);
    }
  }

  // ============================================================
  // ICON
  // ============================================================

  IconData iconForType(String type) {
    switch (type) {
      case 'accepted':
        return Icons.check_circle;

      case 'declined':
        return Icons.cancel;

      case 'request':
        return Icons.mail_outline;

      case 'renewal':
        return Icons.event_repeat;

      default:
        return Icons.notifications_none;
    }
  }

  // ============================================================
  // ICON COLOR
  // ============================================================

  Color iconColorForType(String type) {
    switch (type) {
      case 'accepted':
        return Colors.green;

      case 'declined':
        return Colors.redAccent;

      case 'request':
        return Colors.orange;

      case 'renewal':
        return Colors.blue;

      default:
        return Colors.grey;
    }
  }

  // ============================================================
  // FORMAT DATE
  // ============================================================

  String formatCreatedAt(DateTime? createdAt) {
    if (createdAt == null) {
      return 'Just now';
    }

    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inHours < 1) {
      return '${difference.inMinutes} min ago';
    }

    if (difference.inDays < 1) {
      return '${difference.inHours} h ago';
    }

    return '${createdAt.year}/'
        '${createdAt.month.toString().padLeft(2, '0')}/'
        '${createdAt.day.toString().padLeft(2, '0')}';
  }
}