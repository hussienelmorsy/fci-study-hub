// lib/core/utils/connectivity_service.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'app_logger.dart';

/// Network connectivity service
class ConnectivityService extends GetxService {
  static ConnectivityService get instance => Get.find<ConnectivityService>();
  
  final RxBool _isConnected = true.obs;
  final RxBool _isChecking = false.obs;
  Timer? _connectivityTimer;
  
  bool get isConnected => _isConnected.value;
  bool get isChecking => _isChecking.value;
  
  @override
  void onInit() {
    super.onInit();
    _startConnectivityCheck();
  }
  
  @override
  void onClose() {
    _connectivityTimer?.cancel();
    super.onClose();
  }
  
  /// Start periodic connectivity checking
  void _startConnectivityCheck() {
    // The browser has no raw socket API; the platform reports connectivity for us.
    if (kIsWeb) return;

    // Check immediately
    checkConnectivity();
    
    // Then check every 30 seconds
    _connectivityTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => checkConnectivity(),
    );
  }
  
  /// Check internet connectivity
  Future<bool> checkConnectivity() async {
    if (kIsWeb) return true;
    if (_isChecking.value) return _isConnected.value;
    
    _isChecking.value = true;
    
    try {
      final result = await InternetAddress.lookup('google.com');
      final isConnected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      
      if (_isConnected.value != isConnected) {
        _isConnected.value = isConnected;
        _onConnectivityChanged(isConnected);
      }
      
      return isConnected;
    } on SocketException catch (e) {
      AppLogger.warning('Connectivity check failed', error: e, tag: 'CONNECTIVITY');
      if (_isConnected.value) {
        _isConnected.value = false;
        _onConnectivityChanged(false);
      }
      return false;
    } catch (e) {
      AppLogger.error('Unexpected error during connectivity check', error: e, tag: 'CONNECTIVITY');
      return _isConnected.value;
    } finally {
      _isChecking.value = false;
    }
  }
  
  /// Handle connectivity changes
  void _onConnectivityChanged(bool isConnected) {
    AppLogger.info('Connectivity changed: ${isConnected ? 'Connected' : 'Disconnected'}', tag: 'CONNECTIVITY');
    
    if (isConnected) {
      _showConnectedSnackbar();
    } else {
      _showDisconnectedSnackbar();
    }
  }
  
  /// Show connected snackbar
  void _showConnectedSnackbar() {
    Get.snackbar(
      'متصل',
      'تم استعادة الاتصال بالإنترنت',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Get.theme.colorScheme.primary,
      colorText: Get.theme.colorScheme.onPrimary,
      duration: const Duration(seconds: 2),
    );
  }
  
  /// Show disconnected snackbar
  void _showDisconnectedSnackbar() {
    Get.snackbar(
      'غير متصل',
      'لا يوجد اتصال بالإنترنت',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Get.theme.colorScheme.error,
      colorText: Get.theme.colorScheme.onError,
      duration: const Duration(seconds: 3),
    );
  }
  
  /// Check connectivity before making API calls
  Future<bool> ensureConnectivity() async {
    if (!_isConnected.value) {
      await checkConnectivity();
    }
    
    if (!_isConnected.value) {
      _showDisconnectedSnackbar();
      return false;
    }
    
    return true;
  }
  
  /// Execute a function only if connected
  Future<T?> executeIfConnected<T>(Future<T> Function() function) async {
    if (await ensureConnectivity()) {
      try {
        return await function();
      } catch (e) {
        AppLogger.error('Error executing function while connected', error: e, tag: 'CONNECTIVITY');
        rethrow;
      }
    }
    return null;
  }
  
  /// Get connectivity status stream
  Stream<bool> get connectivityStream => _isConnected.stream;
  
  /// Force refresh connectivity status
  Future<void> refreshConnectivity() async {
    await checkConnectivity();
  }
}
