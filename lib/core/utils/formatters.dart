String formatDuration(int totalSeconds) {
  final safe = totalSeconds < 0 ? 0 : totalSeconds;
  final hrs = safe ~/ 3600;
  final mins = (safe % 3600) ~/ 60;
  final secs = safe % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(hrs)}:${two(mins)}:${two(secs)}';
}

String formatStatusLabel(String status) {
  switch (status) {
    case 'in_progress':
      return 'In Progress';
    case 'pending':
      return 'Pending';
    case 'paused':
      return 'Paused';
    case 'completed':
      return 'Completed';
    case 'cancelled':
      return 'Cancelled';
    case 'running':
      return 'Running';
    case 'stopped':
      return 'Stopped';
    case 'idle':
      return 'Idle';
    default:
      return status;
  }
}

String formatShortDateTime(DateTime dt) {
  final local = dt.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)} ${two(local.hour)}:${two(local.minute)}';
}

