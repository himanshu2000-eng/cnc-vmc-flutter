import 'package:flutter/material.dart';
import '../../core/models/cnc_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

class WorkLogsScreen extends StatefulWidget {
  const WorkLogsScreen({
    super.key,
    required this.sessions,
    required this.breaks,
    required this.onRefresh,
  });

  final List<CncWorkSession> sessions;
  final List<CncJobBreak> breaks;
  final Future<void> Function() onRefresh;

  @override
  State<WorkLogsScreen> createState() => _WorkLogsScreenState();
}

class _WorkLogsScreenState extends State<WorkLogsScreen> {
  String _tab = 'sessions'; // sessions | breaks

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().toUtc();
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _tab == 'sessions'
                      ? 'Work Sessions (${widget.sessions.length})'
                      : 'Breaks (${widget.breaks.length})',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: NexoraColors.navy),
                ),
              ),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'sessions', label: Text('Sessions')),
                  ButtonSegment(value: 'breaks', label: Text('Breaks')),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() => _tab = s.first),
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_tab == 'sessions')
            if (widget.sessions.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(
                    child: Text(
                      'No work sessions recorded yet.',
                      style: TextStyle(color: NexoraColors.mutedText),
                    ),
                  ),
                ),
              )
            else
              ...widget.sessions.map((s) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: (s.isRunning ? NexoraColors.success : NexoraColors.primaryBlue).withValues(alpha: 0.14),
                        child: Icon(
                          s.isRunning ? Icons.play_arrow_rounded : Icons.check_rounded,
                          color: s.isRunning ? NexoraColors.success : NexoraColors.primaryBlue,
                        ),
                      ),
                      title: Text(
                        '${s.jobCode} • ${s.machineCode}',
                        style: const TextStyle(fontWeight: FontWeight.w800, color: NexoraColors.navy),
                      ),
                      subtitle: Text(
                        '${s.jobTitle}\n${formatShortDateTime(s.startedAt)} • ${s.piecesCompleted} pcs${s.stopReason != null ? ' • ${s.stopReason}' : ''}',
                        style: const TextStyle(fontSize: 12.5, color: NexoraColors.mutedText),
                      ),
                      isThreeLine: true,
                      trailing: Text(
                        formatDuration(s.liveElapsedSeconds(now)),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: NexoraColors.navy,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                );
              })
          else if (widget.breaks.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: Text(
                    'No breaks recorded yet.',
                    style: TextStyle(color: NexoraColors.mutedText),
                  ),
                ),
              ),
            )
          else
            ...widget.breaks.map((b) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: NexoraColors.orange.withValues(alpha: 0.16),
                      child: const Icon(Icons.pause_circle_outline_rounded, color: Color(0xFFC25E00)),
                    ),
                    title: Text(
                      '${b.reason} • ${b.machineCode}',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: NexoraColors.navy),
                    ),
                    subtitle: Text(
                      '${b.jobCode} — ${b.jobTitle}\n${formatShortDateTime(b.startedAt)} • ${b.isActive ? 'On Break' : 'Resumed'}',
                      style: const TextStyle(fontSize: 12.5, color: NexoraColors.mutedText),
                    ),
                    isThreeLine: true,
                    trailing: Text(
                      formatDuration(b.liveElapsedSeconds(now)),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFC25E00),
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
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
