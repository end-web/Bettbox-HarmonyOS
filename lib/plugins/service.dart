import 'dart:async';
import 'dart:convert';

import 'package:bett_box/common/system.dart';
import 'package:flutter/services.dart';

import '../clash/lib.dart';

typedef NativeEventCallback = Future<void> Function(
  String method,
  dynamic arguments,
);

class Service {
  static final Service _instance = Service._internal();
  final MethodChannel methodChannel = const MethodChannel('service');

  final List<NativeEventCallback> _nativeEventCallbacks = [];

  Service._internal() {
    methodChannel.setMethodCallHandler(_handleMethodCall);
  }

  factory Service() => _instance;

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    if (system.isOhos && call.method == 'networkChanged') {
      await syncOhosDns();
      clashOhos?.networkChanged();
    }
    for (final callback in _nativeEventCallbacks) {
      await callback(call.method, call.arguments);
    }
  }

  void addNativeEventCallback(NativeEventCallback callback) {
    _nativeEventCallbacks.add(callback);
  }

  void removeNativeEventCallback(NativeEventCallback callback) {
    _nativeEventCallbacks.remove(callback);
  }

  Future<bool?> requestNotificationsPermission() =>
      methodChannel.invokeMethod<bool>('requestNotificationsPermission');

  Future<bool?> syncColdStart(
    String data, {
    String? scriptProfile,
    String? scriptPath,
  }) {
    return methodChannel.invokeMethod<bool>('syncColdStart', {
      'data': data,
      'scriptProfile': scriptProfile,
      'scriptPath': scriptPath,
    });
  }

  Future<bool?> coldStartReady() =>
      methodChannel.invokeMethod<bool>('coldStartReady');

  Future<bool?> startVpn() async {
    final options = system.isOhos
        ? await clashOhos?.getAndroidVpnOptions()
        : await clashLib?.getAndroidVpnOptions();
    if (system.isOhos) {
      if (options == null) return false;
      if (!options.enable) return clashOhos?.startTun(0) ?? false;
      final fd = await methodChannel.invokeMethod<int>('startVpn', {
        'data': json.encode(options),
      });
      if (fd == null || fd <= 0) return false;
      try {
        return clashOhos?.startTun(fd) ?? false;
      } catch (_) {
        await methodChannel.invokeMethod<bool>('stopVpn');
        rethrow;
      }
    }
    return methodChannel.invokeMethod<bool>('startVpn', {
      'data': json.encode(options),
    });
  }

  Future<bool?> stopVpn() async {
    if (system.isOhos) clashOhos?.stopTun();
    return methodChannel.invokeMethod<bool>('stopVpn');
  }

  Future<bool> isSmartStopped() async {
    return await methodChannel.invokeMethod<bool>('isSmartStopped') ?? false;
  }

  Future<void> requestSmartAutoStopCheck() =>
      methodChannel.invokeMethod<bool>('requestSmartAutoStopCheck');

  Future<String?> getCurrentDns() =>
      methodChannel.invokeMethod<String>('getCurrentDns');

  Future<void> syncOhosDns() async {
    final dns = await getCurrentDns() ?? '';
    await clashOhos?.updateDns(dns);
  }

  Future<bool> getStatus() async {
    return await methodChannel.invokeMethod<bool>('status') ?? false;
  }

  String? _speedNotificationProfile;

  bool needsSpeedNotificationSync(String profileName) =>
      _speedNotificationProfile != profileName;

  Future<void> updateNotificationSpeed(
    String profileName,
    String speedInfo,
  ) async {
    await methodChannel.invokeMethod<void>('updateNotificationSpeed', {
      'profileName': profileName,
      'speedInfo': speedInfo,
    });
    _speedNotificationProfile = profileName;
  }

  Future<void> restoreNotification() async {
    _speedNotificationProfile = null;
    await methodChannel.invokeMethod<void>('restoreNotification');
  }

  Future<bool?> setHighPriorityNotification(bool enabled) async {
    return await methodChannel.invokeMethod<bool>(
      'setHighPriorityNotification',
      {'enabled': enabled},
    );
  }

  Future<bool?> resumeCore() => methodChannel.invokeMethod<bool>('resumeCore');
}

Service? get service => system.isMobile ? Service() : null;
