import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_update_dialog/in_app_update_dialog.dart';
import 'package:in_app_update_dialog/in_app_update_dialog_platform_interface.dart';
import 'package:in_app_update_dialog/in_app_update_dialog_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockInAppUpdateDialogPlatform
    with MockPlatformInterfaceMixin
    implements InAppUpdateDialogPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<AppUpdateInfo> checkForUpdate() {
    throw UnimplementedError();
  }

  @override
  Future<void> startUpdate(AppUpdateType appUpdateType) {
    throw UnimplementedError();
  }

  @override
  Future<void> completeUpdate() {
    throw UnimplementedError();
  }

  @override
  Stream<AppInstallState> observeInstallState() {
    throw UnimplementedError();
  }
}

void main() {
  final InAppUpdateDialogPlatform initialPlatform =
      InAppUpdateDialogPlatform.instance;

  test('$MethodChannelInAppUpdateDialog is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelInAppUpdateDialog>());
  });

  test('getPlatformVersion', () async {
    InAppUpdateDialog inAppUpdateDialogPlugin = InAppUpdateDialog();
    MockInAppUpdateDialogPlatform fakePlatform =
        MockInAppUpdateDialogPlatform();
    InAppUpdateDialogPlatform.instance = fakePlatform;

    expect(await inAppUpdateDialogPlugin.getPlatformVersion(), '42');
  });
}
