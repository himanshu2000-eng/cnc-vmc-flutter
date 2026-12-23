import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/models/cnc_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

class MyWorkScreen extends StatefulWidget {
  const MyWorkScreen({
    super.key,
    required this.profile,
    required this.machines,
    required this.jobs,
    required this.busy,
    required this.onRefresh,
    required this.onStartWork,
    required this.onStopWork,
  });

  final OperatorProfile? profile;
  final List<CncMachine> machines;
  final List<CncJob> jobs;
  final bool busy;
  final Future<void> Function() onRefresh;
  final Future<void> Function(int jobId, int machineId, String? notes) onStartWork;
  final Future<void> Function(int sessionId, int pieces, bool markCompleted, String? reason, String? notes) onStopWork;

  @override
  State<MyWorkScreen> createState() => _MyWorkScreenState();
}

class _MyWorkScreenState extends State<MyWorkScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now().toUtc();
  String _filter = 'active'; // active | all

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.profile?.activeSession != null) {
        setState(() => _now = DateTime.now().toUtc());
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _openStartSheet(CncJob job) async {
    if (widget.machines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No CNC/VMC machines are assigned to your account yet.')),
      );
      return;
    }

    int selectedMachineId = widget.machines.any((m) => m.id == job.defaultMachineId)
        ? job.defaultMachineId!
        : widget.machines.first.id;
    final notesCtrl = TextEditingController();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Start Work — ${job.jobCode}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: NexoraColors.navy),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${job.title} • ${job.completedPieces}/${job.targetPieces} pcs • ${job.expectedHours}h est',
                    style: const TextStyle(fontSize: 13, color: NexoraColors.mutedText),
                  ),
                  const SizedBox(height: 16),
                  const Text('Select Machine', style: TextStyle(fontWeight: FontWeight.w700, color: NexoraColors.navy)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.machines.map((m) {
                      final selected = m.id == selectedMachineId;
                      return ChoiceChip(
                        selected: selected,
                        label: Text('${m.code} (${m.machineType})'),
                        selectedColor: NexoraColors.primaryBlue.withValues(alpha: 0.14),
                        onSelected: (_) => setSheetState(() => selectedMachineId = m.id),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Shift Note (optional)',
                      hintText: 'e.g. Starting setup / roughing pass',
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start Working'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    final notes = notesCtrl.text;
    notesCtrl.dispose();
    if (confirmed == true) {
      await widget.onStartWork(job.id, selectedMachineId, notes);
    }
  }

  Future<void> _openStopSheet(CncWorkSession session) async {
    final reasons = widget.profile?.breakReasons ?? defaultBreakReasons;
    final piecesCtrl = TextEditingController(text: '0');
    final notesCtrl = TextEditingController();
    String selectedReason = reasons.contains('Tea Break') ? 'Tea Break' : reasons.first;
    bool markCompleted = false;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Stop Work — ${session.machineCode}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: NexoraColors.navy),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${session.jobCode} • ${session.jobTitle}',
                      style: const TextStyle(fontSize: 13, color: NexoraColors.mutedText),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Why are you taking a break / stopping?',
                      style: TextStyle(fontWeight: FontWeight.w700, color: NexoraColors.navy),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: reasons.map((reason) {
                        final isSelected = selectedReason == reason;
                        return ChoiceChip(
                          selected: isSelected,
                          label: Text(reason),
                          selectedColor: NexoraColors.orange.withValues(alpha: 0.2),
                          labelStyle: TextStyle(
                            color: isSelected ? const Color(0xFFB45309) : NexoraColors.navy,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                          onSelected: (_) => setSheetState(() {
                            selectedReason = reason;
                            markCompleted = reason == 'Job Completed';
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: piecesCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Pieces Completed in This Run',
                        prefixIcon: Icon(Icons.inventory_2_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      value: markCompleted,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text('Mark entire job as Completed'),
                      onChanged: (val) => setSheetState(() {
                        markCompleted = val ?? false;
                        if (markCompleted) {
                          selectedReason = 'Job Completed';
                        } else if (selectedReason == 'Job Completed') {
                          selectedReason = 'Tea Break';
                        }
                      }),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: NexoraColors.danger),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      icon: const Icon(Icons.stop_rounded),
                      label: const Text('Confirm Stop'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    final pieces = int.tryParse(piecesCtrl.text.trim()) ?? 0;
    final notes = notesCtrl.text;
    piecesCtrl.dispose();
    notesCtrl.dispose();
    if (confirmed == true) {
      await widget.onStopWork(session.id, pieces < 0 ? 0 : pieces, markCompleted, selectedReason, notes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeSession = widget.profile?.activeSession;
    final canStart = widget.profile?.hasPermission('cnc.session.start') ?? false;
    final canStop = (widget.profile?.hasPermission('cnc.session.stop_own') ?? false) ||
        (widget.profile?.hasPermission('cnc.session.force_stop') ?? false);
    final visibleJobs = _filter == 'active'
        ? widget.jobs.where((j) => j.canStart).toList()
        : widget.jobs;

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (activeSession != null) ...[
            _ActiveSessionBanner(
              session: activeSession,
              elapsedText: formatDuration(activeSession.liveElapsedSeconds(_now)),
              busy: widget.busy,
              onStop: () => _openStopSheet(activeSession),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  'Assigned Jobs (${visibleJobs.length})',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: NexoraColors.navy),
                ),
              ),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'active', label: Text('Pending')),
                  ButtonSegment(value: 'all', label: Text('All')),
                ],
                selected: {_filter},
                onSelectionChanged: (s) => setState(() => _filter = s.first),
                showSelectedIcon: false,
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (visibleJobs.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  children: [
                    Icon(Icons.assignment_turned_in_outlined, size: 42, color: NexoraColors.mutedText),
                    SizedBox(height: 10),
                    Text(
                      'No jobs assigned in this view.',
                      style: TextStyle(fontWeight: FontWeight.w600, color: NexoraColors.navy),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Pull down to refresh after your manager assigns a job.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: NexoraColors.mutedText),
                    ),
                  ],
                ),
              ),
            )
          else
            ...visibleJobs.map((job) {
              final ratio = job.targetPieces > 0
                  ? (job.completedPieces / job.targetPieces).clamp(0.0, 1.0)
                  : 0.0;
              final isThisRunning = activeSession?.jobId == job.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${job.jobCode} • ${job.title}',
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: NexoraColors.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    [
                                      if (job.partNumber != null && job.partNumber!.isNotEmpty) job.partNumber!,
                                      if (job.defaultMachineCode != null) 'Machine: ${job.defaultMachineCode}',
                                    ].join('  •  '),
                                    style: const TextStyle(fontSize: 12.5, color: NexoraColors.mutedText),
                                  ),
                                ],
                              ),
                            ),
                            _StatusBadge(status: job.status),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Pieces: ${job.completedPieces} / ${job.targetPieces}',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: NexoraColors.navy),
                            ),
                            Text(
                              '${job.actualHours.toStringAsFixed(1)} / ${job.expectedHours.toStringAsFixed(1)} hrs',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: job.isOverBudget ? NexoraColors.danger : NexoraColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 7,
                            backgroundColor: const Color(0xFFE2E8F0),
                            color: job.status == 'completed' ? NexoraColors.success : NexoraColors.primaryBlue,
                          ),
                        ),
                        if (job.breakCount > 0 || job.estimatedEndTime != null) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              if (job.breakCount > 0)
                                Text(
                                  '${job.breakCount} break${job.breakCount == 1 ? '' : 's'} (${formatDuration(job.totalBreakSeconds)})',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFC25E00)),
                                ),
                              if (job.estimatedEndTime != null)
                                Text(
                                  '${job.status == 'completed' ? 'Done' : 'ETA'}: ${formatShortDateTime(job.estimatedEndTime!)}',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: NexoraColors.mutedText),
                                ),
                            ],
                          ),
                        ],
                        if (job.description != null && job.description!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            job.description!,
                            style: const TextStyle(fontSize: 12.5, color: NexoraColors.mutedText),
                          ),
                        ],
                        const SizedBox(height: 12),
                        if (isThisRunning && canStop)
                          FilledButton.icon(
                            style: FilledButton.styleFrom(backgroundColor: NexoraColors.danger),
                            onPressed: widget.busy ? null : () => _openStopSheet(activeSession!),
                            icon: const Icon(Icons.stop_rounded),
                            label: const Text('Stop This Job'),
                          )
                        else if (job.canStart && canStart)
                          FilledButton.icon(
                            onPressed: (widget.busy || activeSession != null) ? null : () => _openStartSheet(job),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(activeSession != null ? 'Stop Active Job First' : 'Select Machine & Start'),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _ActiveSessionBanner extends StatelessWidget {
  const _ActiveSessionBanner({
    required this.session,
    required this.elapsedText,
    required this.busy,
    required this.onStop,
  });

  final CncWorkSession session;
  final String elapsedText;
  final bool busy;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [NexoraColors.navy, Color(0xFF1C3554)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: NexoraColors.success.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.fiber_manual_record, color: Color(0xFF4ADE80), size: 10),
                    SizedBox(width: 6),
                    Text(
                      'RUNNING LIVE',
                      style: TextStyle(color: Color(0xFF4ADE80), fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                elapsedText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${session.jobCode} • ${session.jobTitle}',
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${session.machineCode} (${session.machineType})  •  ${session.jobCompletedPieces}/${session.targetPieces} pcs  •  ${session.expectedHours}h est',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: NexoraColors.orange),
            onPressed: busy ? null : onStop,
            icon: const Icon(Icons.stop_circle_outlined),
            label: const Text('Stop Work & Log Pieces'),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case 'in_progress':
        bg = NexoraColors.primaryBlue.withValues(alpha: 0.12);
        fg = NexoraColors.primaryBlue;
        break;
      case 'paused':
        bg = NexoraColors.orange.withValues(alpha: 0.15);
        fg = const Color(0xFFC25E00);
        break;
      case 'completed':
        bg = NexoraColors.success.withValues(alpha: 0.14);
        fg = const Color(0xFF15803D);
        break;
      default:
        bg = const Color(0xFFE2E8F0);
        fg = NexoraColors.navy;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        formatStatusLabel(status),
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

