import '../models/cnc_models.dart';
import 'api_client.dart';
import 'token_storage.dart';

class CncRepository {
  CncRepository({required this.client, required this.storage});

  final ApiClient client;
  final TokenStorage storage;

  Future<LoginResult> login({
    required String baseUrl,
    required String email,
    required String password,
  }) async {
    client.updateBaseUrl(baseUrl);
    await storage.saveBaseUrl(baseUrl);
    final json = await client.postJson('/browser-auth/login', {
      'email': email.trim(),
      'password': password,
      'turnstile_token': '',
    });
    if (json['challenge'] != null && json['login_token'] == null) {
      throw const ApiException('Two-factor accounts must complete verification on the web portal.');
    }
    final result = LoginResult.fromJson(json);
    if (result.token.isEmpty) {
      throw const ApiException('Sign-in did not return a session token.');
    }
    client.updateToken(result.token);
    await storage.saveToken(result.token);
    await storage.saveLastEmail(email);
    return result;
  }

  Future<void> logout() async {
    try {
      await client.postJson('/browser-auth/logout', {});
    } catch (_) {
      // Clear local session even if server is unreachable.
    }
    client.updateToken(null);
    await storage.clearToken();
  }

  Future<OperatorProfile> fetchMe() async {
    final json = await client.getJson('/cnc/me');
    return OperatorProfile.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<List<CncMachine>> fetchMachines() async {
    final json = await client.getJson('/cnc/machines', query: {'include_inactive': 'false'});
    final list = json['data'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(CncMachine.fromJson).toList();
  }

  Future<List<CncJob>> fetchJobs({String? status}) async {
    final query = <String, String>{};
    if (status != null && status.isNotEmpty) {
      query['status'] = status;
    }
    final json = await client.getJson('/cnc/jobs', query: query.isEmpty ? null : query);
    final list = json['data'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(CncJob.fromJson).toList();
  }

  Future<List<CncWorkSession>> fetchSessions({int limit = 40}) async {
    final json = await client.getJson('/cnc/sessions', query: {'limit': '$limit'});
    final list = json['data'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(CncWorkSession.fromJson).toList();
  }

  Future<List<CncJobBreak>> fetchBreaks({int limit = 40}) async {
    final json = await client.getJson('/cnc/breaks', query: {'limit': '$limit'});
    final list = json['data'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(CncJobBreak.fromJson).toList();
  }

  Future<CncWorkSession> startSession({
    required int jobId,
    required int machineId,
    String? notes,
  }) async {
    final json = await client.postJson('/cnc/sessions/start', {
      'job_id': jobId,
      'machine_id': machineId,
      'source': 'mobile',
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    });
    return CncWorkSession.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<CncWorkSession> stopSession({
    required int sessionId,
    required int piecesCompleted,
    required bool markJobCompleted,
    String? stopReason,
    String? notes,
  }) async {
    final json = await client.postJson('/cnc/sessions/stop', {
      'session_id': sessionId,
      'pieces_completed': piecesCompleted,
      'mark_job_completed': markJobCompleted,
      if (stopReason != null && stopReason.trim().isNotEmpty) 'stop_reason': stopReason.trim(),
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    });
    return CncWorkSession.fromJson(json['data'] as Map<String, dynamic>);
  }
}

