
import 'in_app_update_dialog_platform_interface.dart';

class InAppUpdateDialog {
  Future<String?> getPlatformVersion() {
    return InAppUpdateDialogPlatform.instance.getPlatformVersion();
  }
}
