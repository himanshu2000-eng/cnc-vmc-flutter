import 'package:flutter/material.dart';
import '../../core/models/cnc_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

class MachinesScreen extends StatelessWidget {
  const MachinesScreen({
    super.key,
    required this.machines,
    required this.onRefresh,
  });

  final List<CncMachine> machines;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Assigned Machines (${machines.length})',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: NexoraColors.navy),
          ),
          const SizedBox(height: 12),
          if (machines.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: Text(
                    'No CNC/VMC machines assigned yet.',
                    style: TextStyle(color: NexoraColors.mutedText),
                  ),
                ),
              ),
            )
          else
            ...machines.map((m) {
              final running = m.liveStatus == 'running';
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: (running ? NexoraColors.success : NexoraColors.primaryBlue).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.precision_manufacturing_outlined,
                                color: running ? NexoraColors.success : NexoraColors.primaryBlue,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${m.code} • ${m.machineType}',
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: NexoraColors.navy,
                                    ),
                                  ),
                                  Text(
                                    m.name,
                                    style: const TextStyle(fontSize: 13, color: NexoraColors.mutedText),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: (running ? NexoraColors.success : NexoraColors.mutedText).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                formatStatusLabel(m.liveStatus),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: running ? const Color(0xFF15803D) : NexoraColors.navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (m.manufacturer != null || m.modelNumber != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            '${m.manufacturer ?? ''} ${m.modelNumber ?? ''}'.trim(),
                            style: const TextStyle(fontSize: 12.5, color: NexoraColors.mutedText),
                          ),
                        ],
                        if (m.activeSessions.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: NexoraColors.pageBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Running: ${m.activeSessions.first.userName} • ${m.activeSessions.first.jobCode}',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: NexoraColors.navy),
                            ),
                          ),
                        ],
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

