import 'package:flutter/services.dart';
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

class OhosWakelock extends WakelockPlusPlatformInterface {
  static const _channel = MethodChannel('bettbox/app');

  @override
  Future<bool> get enabled async =>
      (await _channel.invokeMethod<bool>('isKeepScreenOn'))!;

  @override
  Future<void> toggle({required bool enable}) =>
      _channel.invokeMethod<void>('setKeepScreenOn', enable);
}
