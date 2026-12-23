const List<String> defaultBreakReasons = [
  'Tea Break',
  'Lunch Break',
  'Shift End',
  'Tool Change',
  'Machine Maintenance',
  'Power Cut',
  'Material Wait',
  'Job Completed',
  'Other',
];

class LoginResult {
  const LoginResult({
    required this.token,
    required this.userId,
    required this.userType,
    required this.roleName,
    required this.name,
    required this.email,
    this.industryId,
  });

  final String token;
  final int userId;
  final String userType;
  final String roleName;
  final String name;
  final String email;
  final int? industryId;

  factory LoginResult.fromJson(Map<String, dynamic> json) {
    return LoginResult(
      token: (json['login_token'] ?? '') as String,
      userId: (json['user_id'] ?? 0) as int,
      userType: (json['user_type'] ?? 'client').toString(),
      roleName: (json['role_name'] ?? 'User').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      industryId: json['industry_id'] as int?,
    );
  }
}

class OperatorProfile {
  const OperatorProfile({
    required this.userId,
    required this.userName,
    required this.email,
    required this.roleName,
    required this.industryId,
    required this.industryName,
    required this.isManager,
    required this.assignedMachineCount,
    required this.pendingJobCount,
    this.activeSession,
    this.breakReasons = defaultBreakReasons,
    this.effectivePermissions = const {},
  });

  final int userId;
  final String userName;
  final String email;
  final String roleName;
  final int industryId;
  final String industryName;
  final bool isManager;
  final int assignedMachineCount;
  final int pendingJobCount;
  final CncWorkSession? activeSession;
  final List<String> breakReasons;
  final Set<String> effectivePermissions;

  bool hasPermission(String key) => effectivePermissions.contains(key);

  factory OperatorProfile.fromJson(Map<String, dynamic> json) {
    final rawReasons = json['break_reasons'] as List<dynamic>?;
    final parsedReasons = rawReasons != null && rawReasons.isNotEmpty
        ? rawReasons.map((e) => e.toString()).toList()
        : defaultBreakReasons;
    final rawPerms = json['effective_permissions'] as List<dynamic>? ?? const [];
    return OperatorProfile(
      userId: (json['user_id'] ?? 0) as int,
      userName: (json['user_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      roleName: (json['role_name'] ?? 'User').toString(),
      industryId: (json['industry_id'] ?? 0) as int,
      industryName: (json['industry_name'] ?? '').toString(),
      isManager: json['is_manager'] == true,
      assignedMachineCount: (json['assigned_machine_count'] ?? 0) as int,
      pendingJobCount: (json['pending_job_count'] ?? 0) as int,
      activeSession: json['active_session'] is Map<String, dynamic>
          ? CncWorkSession.fromJson(json['active_session'] as Map<String, dynamic>)
          : null,
      breakReasons: parsedReasons,
      effectivePermissions: rawPerms.map((e) => e.toString()).toSet(),
    );
  }
}

class CncMachine {
  const CncMachine({
    required this.id,
    required this.code,
    required this.name,
    required this.machineType,
    required this.isActive,
    required this.liveStatus,
    this.manufacturer,
    this.modelNumber,
    this.branchName,
    this.activeSessions = const [],
  });

  final int id;
  final String code;
  final String name;
  final String machineType;
  final bool isActive;
  final String liveStatus;
  final String? manufacturer;
  final String? modelNumber;
  final String? branchName;
  final List<CncWorkSession> activeSessions;

  factory CncMachine.fromJson(Map<String, dynamic> json) {
    final sessionsRaw = json['active_sessions'] as List<dynamic>? ?? const [];
    return CncMachine(
      id: (json['id'] ?? 0) as int,
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      machineType: (json['machine_type'] ?? 'CNC').toString(),
      isActive: json['is_active'] != false,
      liveStatus: (json['live_status'] ?? 'idle').toString(),
      manufacturer: json['manufacturer']?.toString(),
      modelNumber: json['model_number']?.toString(),
      branchName: json['branch_name']?.toString(),
      activeSessions: sessionsRaw
          .whereType<Map<String, dynamic>>()
          .map(CncWorkSession.fromJson)
          .toList(),
    );
  }
}

class CncJob {
  const CncJob({
    required this.id,
    required this.jobCode,
    required this.title,
    required this.targetPieces,
    required this.completedPieces,
    required this.progressPercent,
    required this.expectedHours,
    required this.actualHours,
    required this.isOverBudget,
    required this.priority,
    required this.status,
    required this.runningCount,
    this.breakCount = 0,
    this.totalBreakSeconds = 0,
    this.estimatedEndTime,
    this.partNumber,
    this.description,
    this.defaultMachineId,
    this.defaultMachineCode,
    this.defaultMachineName,
    this.dueDate,
  });

  final int id;
  final String jobCode;
  final String title;
  final String? partNumber;
  final String? description;
  final int? defaultMachineId;
  final String? defaultMachineCode;
  final String? defaultMachineName;
  final int targetPieces;
  final int completedPieces;
  final double progressPercent;
  final double expectedHours;
  final double actualHours;
  final bool isOverBudget;
  final String priority;
  final String status;
  final int runningCount;
  final int breakCount;
  final int totalBreakSeconds;
  final DateTime? estimatedEndTime;
  final String? dueDate;

  bool get canStart => status != 'completed' && status != 'cancelled';

  factory CncJob.fromJson(Map<String, dynamic> json) {
    return CncJob(
      id: (json['id'] ?? 0) as int,
      jobCode: (json['job_code'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      partNumber: json['part_number']?.toString(),
      description: json['description']?.toString(),
      defaultMachineId: json['default_machine_id'] as int?,
      defaultMachineCode: json['default_machine_code']?.toString(),
      defaultMachineName: json['default_machine_name']?.toString(),
      targetPieces: (json['target_pieces'] ?? 0) as int,
      completedPieces: (json['completed_pieces'] ?? 0) as int,
      progressPercent: (json['progress_percent'] as num?)?.toDouble() ?? 0.0,
      expectedHours: (json['expected_hours'] as num?)?.toDouble() ?? 0.0,
      actualHours: (json['actual_hours'] as num?)?.toDouble() ?? 0.0,
      isOverBudget: json['is_over_budget'] == true,
      priority: (json['priority'] ?? 'medium').toString(),
      status: (json['status'] ?? 'pending').toString(),
      runningCount: (json['running_count'] ?? 0) as int,
      breakCount: (json['break_count'] ?? 0) as int,
      totalBreakSeconds: (json['total_break_seconds'] ?? 0) as int,
      estimatedEndTime: json['estimated_end_time'] != null
          ? DateTime.tryParse(json['estimated_end_time'].toString())
          : null,
      dueDate: json['due_date']?.toString(),
    );
  }
}

class CncWorkSession {
  const CncWorkSession({
    required this.id,
    required this.jobId,
    required this.jobCode,
    required this.jobTitle,
    required this.targetPieces,
    required this.jobCompletedPieces,
    required this.expectedHours,
    required this.machineId,
    required this.machineCode,
    required this.machineName,
    required this.machineType,
    required this.userId,
    required this.userName,
    required this.status,
    required this.startedAt,
    required this.elapsedSeconds,
    required this.piecesCompleted,
    required this.source,
    this.endedAt,
    this.durationSeconds,
    this.stopReason,
    this.notes,
  });

  final int id;
  final int jobId;
  final String jobCode;
  final String jobTitle;
  final int targetPieces;
  final int jobCompletedPieces;
  final double expectedHours;
  final int machineId;
  final String machineCode;
  final String machineName;
  final String machineType;
  final int userId;
  final String userName;
  final String status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int? durationSeconds;
  final int elapsedSeconds;
  final int piecesCompleted;
  final String source;
  final String? stopReason;
  final String? notes;

  bool get isRunning => status == 'running';

  int liveElapsedSeconds(DateTime now) {
    if (!isRunning && durationSeconds != null) {
      return durationSeconds!;
    }
    final diff = now.toUtc().difference(startedAt.toUtc()).inSeconds;
    return diff < 0 ? 0 : diff;
  }

  factory CncWorkSession.fromJson(Map<String, dynamic> json) {
    return CncWorkSession(
      id: (json['id'] ?? 0) as int,
      jobId: (json['job_id'] ?? 0) as int,
      jobCode: (json['job_code'] ?? '').toString(),
      jobTitle: (json['job_title'] ?? '').toString(),
      targetPieces: (json['target_pieces'] ?? 0) as int,
      jobCompletedPieces: (json['job_completed_pieces'] ?? 0) as int,
      expectedHours: (json['expected_hours'] as num?)?.toDouble() ?? 0.0,
      machineId: (json['machine_id'] ?? 0) as int,
      machineCode: (json['machine_code'] ?? '').toString(),
      machineName: (json['machine_name'] ?? '').toString(),
      machineType: (json['machine_type'] ?? 'CNC').toString(),
      userId: (json['user_id'] ?? 0) as int,
      userName: (json['user_name'] ?? '').toString(),
      status: (json['status'] ?? 'stopped').toString(),
      startedAt: DateTime.tryParse((json['started_at'] ?? '').toString()) ?? DateTime.now().toUtc(),
      endedAt: json['ended_at'] != null ? DateTime.tryParse(json['ended_at'].toString()) : null,
      durationSeconds: json['duration_seconds'] as int?,
      elapsedSeconds: (json['elapsed_seconds'] ?? 0) as int,
      piecesCompleted: (json['pieces_completed'] ?? 0) as int,
      source: (json['source'] ?? 'mobile').toString(),
      stopReason: json['stop_reason']?.toString(),
      notes: json['notes']?.toString(),
    );
  }
}

class CncJobBreak {
  const CncJobBreak({
    required this.id,
    required this.jobId,
    required this.jobCode,
    required this.jobTitle,
    required this.machineCode,
    required this.userName,
    required this.reason,
    required this.status,
    required this.startedAt,
    required this.elapsedSeconds,
    this.endedAt,
    this.durationSeconds,
    this.notes,
  });

  final int id;
  final int jobId;
  final String jobCode;
  final String jobTitle;
  final String machineCode;
  final String userName;
  final String reason;
  final String status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int? durationSeconds;
  final int elapsedSeconds;
  final String? notes;

  bool get isActive => status == 'active';

  int liveElapsedSeconds(DateTime now) {
    if (!isActive && durationSeconds != null) {
      return durationSeconds!;
    }
    final diff = now.toUtc().difference(startedAt.toUtc()).inSeconds;
    return diff < 0 ? 0 : diff;
  }

  factory CncJobBreak.fromJson(Map<String, dynamic> json) {
    return CncJobBreak(
      id: (json['id'] ?? 0) as int,
      jobId: (json['job_id'] ?? 0) as int,
      jobCode: (json['job_code'] ?? '').toString(),
      jobTitle: (json['job_title'] ?? '').toString(),
      machineCode: (json['machine_code'] ?? '').toString(),
      userName: (json['user_name'] ?? '').toString(),
      reason: (json['reason'] ?? 'Other').toString(),
      status: (json['status'] ?? 'active').toString(),
      startedAt: DateTime.tryParse((json['started_at'] ?? '').toString()) ?? DateTime.now().toUtc(),
      endedAt: json['ended_at'] != null ? DateTime.tryParse(json['ended_at'].toString()) : null,
      durationSeconds: json['duration_seconds'] as int?,
      elapsedSeconds: (json['elapsed_seconds'] ?? 0) as int,
      notes: json['notes']?.toString(),
    );
  }
}

