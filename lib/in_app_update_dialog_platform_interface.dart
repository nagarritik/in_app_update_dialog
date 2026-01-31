import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'in_app_update_dialog_method_channel.dart';
import 'app_update_info.dart';

abstract class InAppUpdateDialogPlatform extends PlatformInterface {
  /// Constructs a InAppUpdateDialogPlatform.
  InAppUpdateDialogPlatform() : super(token: _token);

  static final Object _token = Object();

  static InAppUpdateDialogPlatform _instance = MethodChannelInAppUpdateDialog();

  /// The default instance of [InAppUpdateDialogPlatform] to use.
  ///
  /// Defaults to [MethodChannelInAppUpdateDialog].
  static InAppUpdateDialogPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [InAppUpdateDialogPlatform] when
  /// they register themselves.
  static set instance(InAppUpdateDialogPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  /// Checks for an app update.
  Future<AppUpdateInfo> checkForUpdate() {
    throw UnimplementedError('checkForUpdate() has not been implemented.');
  }

  /// Starts an app update.
  ///
  /// [appUpdateType] defines whether it's a flexible or immediate update.
  Future<void> startUpdate(AppUpdateType appUpdateType) {
    throw UnimplementedError('startUpdate() has not been implemented.');
  }

  /// Completes a flexible update (installs it).
  Future<void> completeUpdate() {
    throw UnimplementedError('completeUpdate() has not been implemented.');
  }

  /// Observes the install state of the update (progress, status changes).
  Stream<AppInstallState> observeInstallState() {
    throw UnimplementedError('observeInstallState() has not been implemented.');
  }
}
