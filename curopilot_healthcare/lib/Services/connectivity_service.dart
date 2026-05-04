import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// 🌐 PRODUCTION-GRADE CONNECTIVITY SERVICE
/// Real-time network status monitoring with offline-first support
class ConnectivityService extends GetxService {
  late StreamSubscription<List<ConnectivityResult>> _subscription;
  var isOnline = true.obs;
  var isChecking = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initConnectivityMonitoring();
  }

  @override
  void onClose() {
    _subscription.cancel();
    super.onClose();
  }

  /// ✅ Initialize real-time connectivity monitoring
  void _initConnectivityMonitoring() {
    _subscription = Connectivity().onConnectivityChanged.listen((result) async {
      debugPrint('📡 Connectivity changed: $result');

      // Check if actually online, not just WiFi connected
      if (result.contains(ConnectivityResult.none)) {
        isOnline.value = false;
        debugPrint('❌ Offline: No network');
      } else {
        // Verify actual internet connectivity
        await _verifyInternetConnection();
      }
    });

    // Initial check
    _checkConnectivity();
  }

  /// ✅ Verify actual internet connectivity (not just WiFi)
  Future<void> _verifyInternetConnection() async {
    try {
      isChecking.value = true;
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 5));

      bool hasInternet = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      isOnline.value = hasInternet;

      if (hasInternet) {
        debugPrint('✅ Online: Internet connection verified');
      } else {
        debugPrint('❌ Offline: No valid internet connection');
      }
    } on SocketException catch (_) {
      isOnline.value = false;
      debugPrint('❌ Offline: Socket exception');
    } on TimeoutException catch (_) {
      isOnline.value = false;
      debugPrint('❌ Offline: Connection timeout');
    } catch (e) {
      isOnline.value = false;
      debugPrint('❌ Offline: Unknown error: $e');
    } finally {
      isChecking.value = false;
    }
  }

  /// ✅ Manual connectivity check
  Future<bool> checkConnectivity() async {
    await _checkConnectivity();
    return isOnline.value;
  }

  /// ✅ Internal check method
  Future<void> _checkConnectivity() async {
    try {
      isChecking.value = true;
      final connectivityResult = await Connectivity().checkConnectivity();

      if (connectivityResult.contains(ConnectivityResult.none)) {
        isOnline.value = false;
        debugPrint('❌ No network connection');
      } else {
        // Double-check actual internet
        await _verifyInternetConnection();
      }
    } catch (e) {
      debugPrint('⚠️ Connectivity check error: $e');
      isOnline.value = false;
    } finally {
      isChecking.value = false;
    }
  }

  /// ✅ Get current status synchronously (cached value)
  bool get isConnected => isOnline.value;

  /// ✅ Wait for connectivity before operation
  Future<bool> waitForConnection({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (isOnline.value) return true;

    try {
      await Future.delayed(const Duration(milliseconds: 500));
      return await Future.any([
        _waitUntilOnline(timeout),
        Future.delayed(timeout, () => false),
      ]);
    } catch (e) {
      return false;
    }
  }

  /// ✅ Helper to wait until online
  Future<bool> _waitUntilOnline(Duration timeout) async {
    final startTime = DateTime.now();
    while (DateTime.now().difference(startTime) < timeout) {
      await _verifyInternetConnection();
      if (isOnline.value) return true;
      await Future.delayed(const Duration(milliseconds: 500));
    }
    return false;
  }

  /// ✅ Stream of connectivity status changes
  Stream<bool> get onConnectivityChanged => isOnline.stream;
}
