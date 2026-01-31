import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'in_app_update_dialog_platform_interface.dart';
import 'app_update_info.dart';

/// An implementation of [InAppUpdateDialogPlatform] that uses method channels.
class MethodChannelInAppUpdateDialog extends InAppUpdateDialogPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('in_app_update_dialog');

  /// The event channel used to observe install state changes.
  @visibleForTesting
  final eventChannel = const EventChannel('in_app_update_dialog/stream');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }

  @override
  Future<AppUpdateInfo> checkForUpdate() async {
    final Map<dynamic, dynamic>? result = await methodChannel
        .invokeMethod<Map<dynamic, dynamic>>('checkForUpdate');
    if (result == null) {
      throw PlatformException(
        code: 'NULL_RESPONSE',
        message: 'The platform returned null for checkForUpdate',
      );
    }
    return AppUpdateInfo.fromMap(result);
  }

  @override
  Future<void> startUpdate(AppUpdateType appUpdateType) async {
    await methodChannel.invokeMethod<void>('startUpdate', {
      'appUpdateType': appUpdateType.value,
    });
  }

  @override
  Future<void> completeUpdate() async {
    await methodChannel.invokeMethod<void>('completeUpdate');
  }

  @override
  Stream<AppInstallState> observeInstallState() {
    return eventChannel.receiveBroadcastStream().map((event) {
      if (event is Map) {
        return AppInstallState.fromMap(event);
      }
      throw PlatformException(
        code: 'INVALID_EVENT',
        message: 'Expected a Map, but got ${event.runtimeType}',
      );
    });
  }
}
