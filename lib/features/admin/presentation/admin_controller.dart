import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';

class AdminUserRecord {
  final String name;
  final String email;
  final String status;
  final String role;

  const AdminUserRecord({
    required this.name,
    required this.email,
    required this.status,
    required this.role,
  });
}

class AdminAuditEvent {
  final String title;
  final String detail;
  final String timestamp;
  final String severity;

  const AdminAuditEvent({
    required this.title,
    required this.detail,
    required this.timestamp,
    required this.severity,
  });
}

class AdminSettings {
  final bool twoFactor;
  final bool auditLogging;
  final bool maintenanceMode;
  final bool deviceSyncEnabled;
  final bool autoApproveReports;
  final List<AdminUserRecord> flaggedUsers;
  final List<AdminAuditEvent> auditEvents;

  const AdminSettings({
    this.twoFactor = true,
    this.auditLogging = true,
    this.maintenanceMode = false,
    this.deviceSyncEnabled = true,
    this.autoApproveReports = false,
    this.flaggedUsers = const [
      AdminUserRecord(
        name: 'Riya Sharma',
        email: 'riya.sharma@example.com',
        status: 'Pending verification',
        role: 'User',
      ),
      AdminUserRecord(
        name: 'Daniel Reed',
        email: 'daniel.reed@example.com',
        status: 'Device sync issue',
        role: 'User',
      ),
      AdminUserRecord(
        name: 'Nurse Coordinator',
        email: 'ops@healthapp.local',
        status: 'Awaiting admin approval',
        role: 'Moderator',
      ),
    ],
    this.auditEvents = const [
      AdminAuditEvent(
        title: 'Maintenance mode disabled',
        detail: 'Platform restored full access after overnight sync window.',
        timestamp: '5 min ago',
        severity: 'info',
      ),
      AdminAuditEvent(
        title: 'High-risk report flagged',
        detail: 'Cardio risk report requires manual review before release.',
        timestamp: '18 min ago',
        severity: 'warning',
      ),
      AdminAuditEvent(
        title: 'Admin login detected',
        detail: 'thesmiya@gmail.com accessed the control room.',
        timestamp: 'Just now',
        severity: 'success',
      ),
    ],
  });

  AdminSettings copyWith({
    bool? twoFactor,
    bool? auditLogging,
    bool? maintenanceMode,
    bool? deviceSyncEnabled,
    bool? autoApproveReports,
    List<AdminUserRecord>? flaggedUsers,
    List<AdminAuditEvent>? auditEvents,
  }) {
    return AdminSettings(
      twoFactor: twoFactor ?? this.twoFactor,
      auditLogging: auditLogging ?? this.auditLogging,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      deviceSyncEnabled: deviceSyncEnabled ?? this.deviceSyncEnabled,
      autoApproveReports: autoApproveReports ?? this.autoApproveReports,
      flaggedUsers: flaggedUsers ?? this.flaggedUsers,
      auditEvents: auditEvents ?? this.auditEvents,
    );
  }
}

class AdminSettingsController extends StateNotifier<AdminSettings> {
  AdminSettingsController() : super(const AdminSettings());

  void setTwoFactor(bool value) => state = state.copyWith(twoFactor: value);

  void setAuditLogging(bool value) => state = state.copyWith(auditLogging: value);

  void setMaintenanceMode(bool value) => state = state.copyWith(maintenanceMode: value);

  void setDeviceSyncEnabled(bool value) => state = state.copyWith(deviceSyncEnabled: value);

  void setAutoApproveReports(bool value) => state = state.copyWith(autoApproveReports: value);

  void resolveUserIssue(String email) {
    final updated = state.flaggedUsers.where((user) => user.email != email).toList();
    state = state.copyWith(flaggedUsers: updated);
  }
}

final adminSettingsProvider = StateNotifierProvider<AdminSettingsController, AdminSettings>(
  (ref) => AdminSettingsController(),
);

final adminUsersProvider = FutureProvider<List<UserProfile>>((ref) async {
  return ref.watch(authRepositoryProvider).getAllUsers();
});

final adminUserRoleControllerProvider = Provider<AdminUserRoleController>(
  (ref) => AdminUserRoleController(ref),
);

class AdminUserRoleController {
  AdminUserRoleController(this.ref);

  final Ref ref;

  Future<void> setRole({
    required String email,
    required UserRole role,
  }) async {
    await ref.read(authRepositoryProvider).updateUserRole(email: email, role: role);
    ref.invalidate(adminUsersProvider);
    ref.invalidate(authControllerProvider);
  }
}
