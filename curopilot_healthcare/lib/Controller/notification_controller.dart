import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_storage/get_storage.dart';
import 'package:permission_handler/permission_handler.dart';

// 🔥 Enhanced Model with Hybrid Serialization (Handles both Firebase Timestamp & Local JSON String)
class NotificationModel {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      // Persist timestamps in UTC to avoid local-zone inconsistencies
      'timestamp': timestamp.toUtc().toIso8601String(),
      'isRead': isRead,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parsedTime;
    if (map['timestamp'] is Timestamp) {
      parsedTime = (map['timestamp'] as Timestamp).toDate().toUtc();
    } else if (map['timestamp'] is String) {
      parsedTime = DateTime.parse(map['timestamp']).toUtc();
    } else {
      parsedTime = DateTime.now().toUtc();
    }

    return NotificationModel(
      id: docId,
      title: map['title'] ?? 'System Alert',
      message: map['message'] ?? '',
      timestamp: parsedTime,
      isRead: map['isRead'] ?? false,
    );
  }
}

class NotificationController extends GetxController {
  var notifications = <NotificationModel>[].obs;
  int get unreadCount => notifications.where((n) => !n.isRead).length;

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final box = GetStorage();

  StreamSubscription<QuerySnapshot>? _firestoreSub;

  @override
  void onInit() {
    super.onInit();
    _loadFromLocalCache(); // 1. Instant UI Load
    _listenToServerTruth(); // 2. Permanent Backend Sync
    _autoInitIfAlreadyGranted();
  }

  @override
  void onClose() {
    _firestoreSub?.cancel();
    super.onClose();
  }

  // ==========================================
  // 💾 HYBRID DATABASE LOGIC
  // ==========================================
  void _saveToLocalCache() {
    List<Map<String, dynamic>> data =
        notifications.map((n) => n.toMap()).toList();
    box.write(
      'notifications_cache_${_auth.currentUser?.uid ?? "guest"}',
      jsonEncode(data),
    );
  }

  void _loadFromLocalCache() {
    String? data = box.read(
      'notifications_cache_${_auth.currentUser?.uid ?? "guest"}',
    );
    if (data != null) {
      List<dynamic> decoded = jsonDecode(data);
      // Generate using empty string for local docId mapping
      notifications.value =
          decoded
              .map((m) => NotificationModel.fromMap(m, m['id'] ?? ''))
              .toList();
    }
  }

  void _listenToServerTruth() {
    User? user = _auth.currentUser;
    if (user == null) return;

    // 🔥 Real-time sync from Firestore. Ensures all devices have the exact same notifications.
    _firestoreSub = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
          List<NotificationModel> serverNotifications = [];
          for (var doc in snapshot.docs) {
            serverNotifications.add(
              NotificationModel.fromMap(doc.data(), doc.id),
            );
          }

          notifications.value = serverNotifications;
          _saveToLocalCache(); // Overwrite local cache with perfect server data
        });
  }

  // ==========================================
  // 🚀 FCM & NOTIFICATION GENERATION
  // ==========================================
  Future<void> _autoInitIfAlreadyGranted() async {
    if (await Permission.notification.isGranted) {
      setupFCMConnection();
    }
  }

  Future<void> setupFCMConnection() async {
    debugPrint("🚀 Establishing FCM Connection...");
    String? token = await _fcm.getToken();
    if (token != null) _saveTokenToDatabase(token);

    _fcm.onTokenRefresh.listen(_saveTokenToDatabase);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        addNotification(
          message.notification!.title ?? 'System Alert',
          message.notification!.body ?? '',
        );
      }
    });
  }

  Future<void> _saveTokenToDatabase(String token) async {
    User? user = _auth.currentUser;
    if (user == null) return;

    // Save to user profile
    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({'fcmToken': token})
        .catchError((_) {});

    // Also save to assigned ambulance if applicable
    String ambId = box.read('ambulanceId') ?? '';
    if (ambId.isNotEmpty) {
      await _firestore
          .collection('ambulances')
          .doc(ambId)
          .set({
            'fcmToken': token,
            'lastActive': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true))
          .catchError((_) {});
    }
  }

  Future<void> addNotification(String title, String message) async {
    HapticFeedback.heavyImpact();

    // Show Snackbar instantly
    Get.snackbar(
      title,
      message,
      backgroundColor: Colors.white.withOpacity(0.95),
      barBlur: 20,
      colorText: Colors.black87,
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.notifications_active_rounded,
          color: Color(0xFF2E6FF3),
        ),
      ),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(15),
      borderRadius: 16,
      forwardAnimationCurve: Curves.easeOutBack,
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.15),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
      duration: const Duration(seconds: 5),
    );

    // Write permanently to Firebase (Listener will automatically update the UI list)
    User? user = _auth.currentUser;
    if (user != null) {
      String newId = DateTime.now().millisecondsSinceEpoch.toString();
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('notifications')
          .doc(newId)
          .set({
            'title': title,
            'message': message,
            'timestamp': FieldValue.serverTimestamp(),
            'isRead': false,
          });
    }
  }

  // ==========================================
  // ✔️ READ / DELETE ACTIONS (Server Sync)
  // ==========================================
  Future<void> markAsRead(String id) async {
    User? user = _auth.currentUser;
    if (user != null) {
      // Offline-capable: Firebase SDK caches this write if offline and syncs when online
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('notifications')
          .doc(id)
          .update({'isRead': true})
          .catchError((_) {});
    }
  }

  Future<void> markAllAsRead() async {
    HapticFeedback.lightImpact();
    User? user = _auth.currentUser;
    if (user == null) return;

    var unreadDocs =
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('notifications')
            .where('isRead', isEqualTo: false)
            .get();

    WriteBatch batch = _firestore.batch();
    for (var doc in unreadDocs.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> deleteNotification(String id) async {
    HapticFeedback.mediumImpact();
    User? user = _auth.currentUser;
    if (user != null) {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('notifications')
          .doc(id)
          .delete();
    }
  }
}
