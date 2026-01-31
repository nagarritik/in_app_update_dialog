/// Status of the app update.
enum UpdateAvailability {
  unknown(0),
  updateNotAvailable(1),
  updateAvailable(2),
  developerTriggeredUpdateInProgress(3);

  final int value;
  const UpdateAvailability(this.value);

  static UpdateAvailability fromValue(int value) {
    return UpdateAvailability.values.firstWhere(
      (e) => e.value == value,
      orElse: () => UpdateAvailability.unknown,
    );
  }
}

/// Status of the install flow.
enum InstallStatus {
  unknown(0),
  pending(1),
  downloading(2),
  installing(3),
  installed(4),
  failed(5),
  canceled(6),
  downloaded(11);

  final int value;
  const InstallStatus(this.value);

  static InstallStatus fromValue(int value) {
    return InstallStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => InstallStatus.unknown,
    );
  }
}

/// Type of update flow.
enum AppUpdateType {
  flexible(0),
  immediate(1);

  final int value;
  const AppUpdateType(this.value);
}

class AppUpdateInfo {
  final UpdateAvailability updateAvailability;
  final bool immediateUpdateAllowed;
  final bool flexibleUpdateAllowed;
  final int availableVersionCode;
  final int? clientVersionStalenessDays;
  final InstallStatus installStatus;
  final String packageName;

  AppUpdateInfo({
    required this.updateAvailability,
    required this.immediateUpdateAllowed,
    required this.flexibleUpdateAllowed,
    required this.availableVersionCode,
    this.clientVersionStalenessDays,
    required this.installStatus,
    required this.packageName,
  });

  factory AppUpdateInfo.fromMap(Map<dynamic, dynamic> map) {
    return AppUpdateInfo(
      updateAvailability: UpdateAvailability.fromValue(
        map['updateAvailability'] as int? ?? 0,
      ),
      immediateUpdateAllowed: map['immediateUpdateAllowed'] as bool? ?? false,
      flexibleUpdateAllowed: map['flexibleUpdateAllowed'] as bool? ?? false,
      availableVersionCode: map['availableVersionCode'] as int? ?? 0,
      clientVersionStalenessDays: map['clientVersionStalenessDays'] as int?,
      installStatus: InstallStatus.fromValue(map['installStatus'] as int? ?? 0),
      packageName: map['packageName'] as String? ?? '',
    );
  }

  @override
  String toString() {
    return 'AppUpdateInfo{updateAvailability: $updateAvailability, immediateUpdateAllowed: $immediateUpdateAllowed, flexibleUpdateAllowed: $flexibleUpdateAllowed, availableVersionCode: $availableVersionCode, clientVersionStalenessDays: $clientVersionStalenessDays, installStatus: $installStatus, packageName: $packageName}';
  }
}

class AppInstallState {
  final InstallStatus installStatus;
  final int bytesDownloaded;
  final int totalBytesToDownload;
  final int installErrorCode;

  AppInstallState({
    required this.installStatus,
    required this.bytesDownloaded,
    required this.totalBytesToDownload,
    required this.installErrorCode,
  });

  factory AppInstallState.fromMap(Map<dynamic, dynamic> map) {
    return AppInstallState(
      installStatus: InstallStatus.fromValue(map['installStatus'] as int? ?? 0),
      bytesDownloaded: map['bytesDownloaded'] as int? ?? 0,
      totalBytesToDownload: map['totalBytesToDownload'] as int? ?? 0,
      installErrorCode: map['installErrorCode'] as int? ?? 0,
    );
  }

  @override
  String toString() {
    return 'AppInstallState{installStatus: $installStatus, bytesDownloaded: $bytesDownloaded, totalBytesToDownload: $totalBytesToDownload, installErrorCode: $installErrorCode}';
  }
}
