
import 'package:material_ui/material_ui.dart';
import '../../../../app/theme/colors.dart';
class WorkoutSyncStatusCard extends StatelessWidget {
  final bool isOnline;
  final bool isSyncing;
  final int pendingCount;
  final String? errorMessage;
  final VoidCallback onRetry;
  const WorkoutSyncStatusCard({
    super.key,
    required this.isOnline,
    required this.isSyncing,
    required this.pendingCount,
    required this.errorMessage,
    required this.onRetry,
  });
  @override
  Widget build(BuildContext context) {
    late IconData statusIcon;
    late Color statusColor;
    late Color statusBackground;
    late String title;
    late String description;
    if (errorMessage != null) {
      statusIcon = Icons.error_outline_rounded;
      statusColor = PulseFitColors.error;
      statusBackground = PulseFitColors.error.withValues(alpha: 0.08);
      title = 'Synchronisation Failed';
      description = errorMessage!;
    } else if (!isOnline) {
      statusIcon = Icons.cloud_off_outlined;
      statusColor = PulseFitColors.textSecondary;
      statusBackground = PulseFitColors.background;
      title = 'Offline Mode';
      description = pendingCount > 0
          ? '$pendingCount ${pendingCount == 1 ? 'change is' : 'changes are'} saved on this device and waiting to sync.'
          : 'Your saved workouts are available on this device.';
    } else if (pendingCount > 0) {
      statusIcon = Icons.sync_rounded;
      statusColor = const Color(0xFFD49A27);
      statusBackground = const Color(0xFFFFF5DF);
      title = 'Changes Waiting to Sync';
      description =
          '$pendingCount ${pendingCount == 1 ? 'change is' : 'changes are'} waiting to synchronise with the server.';
    } else {
      statusIcon = Icons.check_circle_outline_rounded;
      statusColor = PulseFitColors.secondary;
      statusBackground = PulseFitColors.progressBackground;
      title = 'All Changes Synchronised';
      description = 'Your workouts are up to date with the server.';
    }
    final showRetryButton =
        pendingCount > 0 || errorMessage != null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PulseFitColors.border),
        boxShadow: [
          BoxShadow(
            color: PulseFitColors.primary.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  statusIcon,
                  color: statusColor,
                  size: 23,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: statusColor == PulseFitColors.textSecondary
                            ? PulseFitColors.primary
                            : statusColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: const TextStyle(
                        color: PulseFitColors.textSecondary,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showRetryButton) ...[
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isSyncing ? null : onRetry,
                icon: isSyncing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: PulseFitColors.secondary,
                        ),
                      )
                    : const Icon(Icons.sync_rounded),
                label: Text(
                  isSyncing ? 'Synchronising...' : 'Retry Synchronisation',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: PulseFitColors.secondary,
                  side: const BorderSide(
                    color: PulseFitColors.secondary,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
