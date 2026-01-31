import 'app_update_info.dart';
export 'app_update_info.dart';
import 'in_app_update_dialog_platform_interface.dart';

class InAppUpdateDialog {
  Future<String?> getPlatformVersion() {
    return InAppUpdateDialogPlatform.instance.getPlatformVersion();
  }

  /// Checks for an app update.
  Future<AppUpdateInfo> checkForUpdate() {
    return InAppUpdateDialogPlatform.instance.checkForUpdate();
  }

  /// Starts an app update.
  ///
  /// [appUpdateType] defines whether it's a flexible or immediate update.
  Future<void> startUpdate(AppUpdateType appUpdateType) {
    return InAppUpdateDialogPlatform.instance.startUpdate(appUpdateType);
  }

  /// Completes a flexible update (installs it).
  Future<void> completeUpdate() {
    return InAppUpdateDialogPlatform.instance.completeUpdate();
  }

  /// Observes the install state of the update (progress, status changes).
  Stream<AppInstallState> observeInstallState() {
    return InAppUpdateDialogPlatform.instance.observeInstallState();
  }
}
