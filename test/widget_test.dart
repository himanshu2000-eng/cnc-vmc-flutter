import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexora_cnc_operator/core/models/cnc_models.dart';
import 'package:nexora_cnc_operator/core/services/api_client.dart';
import 'package:nexora_cnc_operator/core/services/cnc_repository.dart';
import 'package:nexora_cnc_operator/core/services/token_storage.dart';
import 'package:nexora_cnc_operator/core/theme/app_theme.dart';
import 'package:nexora_cnc_operator/core/utils/formatters.dart';
import 'package:nexora_cnc_operator/features/auth/login_screen.dart';

void main() {
  test('formatDuration renders HH:MM:SS cleanly', () {
    expect(formatDuration(0), '00:00:00');
    expect(formatDuration(65), '00:01:05');
    expect(formatDuration(3661), '01:01:01');
    expect(formatDuration(-5), '00:00:00');
  });

  test('CncJob parses expected hours and piece counts', () {
    final job = CncJob.fromJson({
      'id': 7,
      'job_code': 'JOB-2026-007',
      'title': 'Spindle Sleeve',
      'target_pieces': 50,
      'completed_pieces': 20,
      'progress_percent': 40,
      'expected_hours': 6.5,
      'actual_hours': 2.0,
      'is_over_budget': false,
      'priority': 'high',
      'status': 'in_progress',
      'running_count': 1,
    });
    expect(job.jobCode, 'JOB-2026-007');
    expect(job.targetPieces, 50);
    expect(job.expectedHours, 6.5);
    expect(job.canStart, isTrue);
  });

  test('OperatorProfile parses effective RBAC permissions', () {
    final profile = OperatorProfile.fromJson({
      'user_id': 10,
      'user_name': 'Rajesh',
      'email': 'rajesh@demo-apex.local',
      'role_name': 'User',
      'industry_id': 1,
      'industry_name': 'Apex CNC',
      'is_manager': false,
      'assigned_machine_count': 2,
      'pending_job_count': 3,
      'effective_permissions': ['cnc.job.view', 'cnc.session.start', 'cnc.session.stop_own'],
    });
    expect(profile.hasPermission('cnc.session.start'), isTrue);
    expect(profile.hasPermission('cnc.machine.create'), isFalse);
    expect(profile.hasPermission('cnc.permission.manage'), isFalse);
  });

  testWidgets('LoginScreen renders Nexora Operator form', (tester) async {
    final repo = CncRepository(
      client: ApiClient(baseUrl: 'http://127.0.0.1:8001'),
      storage: TokenStorage(),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: LoginScreen(
          repository: repo,
          initialBaseUrl: 'http://127.0.0.1:8001',
          initialEmail: '',
          onSignedIn: () {},
        ),
      ),
    );
    expect(find.text('Nexora Operator'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
