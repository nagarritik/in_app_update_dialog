import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'in_app_update_dialog_platform_interface.dart';

/// An implementation of [InAppUpdateDialogPlatform] that uses method channels.
class MethodChannelInAppUpdateDialog extends InAppUpdateDialogPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('in_app_update_dialog');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
