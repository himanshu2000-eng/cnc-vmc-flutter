import 'package:flutter/material.dart';
import '../../core/models/cnc_models.dart';
import '../../core/services/api_client.dart';
import '../../core/services/cnc_repository.dart';
import '../../core/theme/app_theme.dart';
import '../logs/work_logs_screen.dart';
import '../machines/machines_screen.dart';
import '../work/my_work_screen.dart';

class OperatorShell extends StatefulWidget {
  const OperatorShell({
    super.key,
    required this.repository,
    required this.onSignedOut,
  });

  final CncRepository repository;
  final VoidCallback onSignedOut;

  @override
  State<OperatorShell> createState() => _OperatorShellState();
}

class _OperatorShellState extends State<OperatorShell> {
  int _tabIndex = 0;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  OperatorProfile? _profile;
  List<CncMachine> _machines = const [];
  List<CncJob> _jobs = const [];
  List<CncWorkSession> _sessions = const [];
  List<CncJobBreak> _breaks = const [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = _profile == null;
      _error = null;
    });
    try {
      final profile = await widget.repository.fetchMe();
      final results = await Future.wait([
        profile.hasPermission('cnc.machine.view')
            ? widget.repository.fetchMachines()
            : Future.value(<CncMachine>[]),
        profile.hasPermission('cnc.job.view')
            ? widget.repository.fetchJobs()
            : Future.value(<CncJob>[]),
        profile.hasPermission('cnc.session.view')
            ? widget.repository.fetchSessions(limit: 40)
            : Future.value(<CncWorkSession>[]),
        profile.hasPermission('cnc.break.view')
            ? widget.repository.fetchBreaks(limit: 40)
            : Future.value(<CncJobBreak>[]),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _machines = results[0] as List<CncMachine>;
        _jobs = results[1] as List<CncJob>;
        _sessions = results[2] as List<CncWorkSession>;
        _breaks = results[3] as List<CncJobBreak>;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await widget.repository.logout();
        if (mounted) widget.onSignedOut();
        return;
      }
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to reach server. Check your connection and pull to retry.';
        _loading = false;
      });
    }
  }

  Future<void> _startWork(int jobId, int machineId, String? notes) async {
    setState(() => _busy = true);
    try {
      await widget.repository.startSession(jobId: jobId, machineId: machineId, notes: notes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Work session started! Dashboard updated.')),
      );
      await _loadAll();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stopWork(
    int sessionId,
    int piecesCompleted,
    bool markCompleted,
    String? stopReason,
    String? notes,
  ) async {
    setState(() => _busy = true);
    try {
      await widget.repository.stopSession(
        sessionId: sessionId,
        piecesCompleted: piecesCompleted,
        markJobCompleted: markCompleted,
        stopReason: stopReason,
        notes: notes,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Work stopped and progress saved.')),
      );
      await _loadAll();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      if (e.statusCode == 403) {
        await _loadAll();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _logout() async {
    await widget.repository.logout();
    if (!mounted) return;
    setState(() {
      _profile = null;
      _machines = const [];
      _jobs = const [];
      _sessions = const [];
      _breaks = const [];
    });
    widget.onSignedOut();
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              profile?.userName.isNotEmpty == true ? profile!.userName : 'Nexora Operator',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            if (profile != null)
              Text(
                '${profile.industryName} • ${profile.roleName}',
                style: TextStyle(fontSize: 11.5, color: Colors.white.withValues(alpha: 0.78)),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadAll,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _profile == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_outlined, size: 48, color: NexoraColors.mutedText),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton(onPressed: _loadAll, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : IndexedStack(
                  index: _tabIndex,
                  children: [
                    MyWorkScreen(
                      profile: profile,
                      machines: _machines,
                      jobs: _jobs,
                      busy: _busy,
                      onRefresh: _loadAll,
                      onStartWork: _startWork,
                      onStopWork: _stopWork,
                    ),
                    MachinesScreen(machines: _machines, onRefresh: _loadAll),
                    WorkLogsScreen(sessions: _sessions, breaks: _breaks, onRefresh: _loadAll),
                  ],
                ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.work_outline_rounded),
            selectedIcon: Icon(Icons.work_rounded),
            label: 'My Work',
          ),
          NavigationDestination(
            icon: Icon(Icons.precision_manufacturing_outlined),
            selectedIcon: Icon(Icons.precision_manufacturing_rounded),
            label: 'Machines',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Logs',
          ),
        ],
      ),
    );
  }
}

