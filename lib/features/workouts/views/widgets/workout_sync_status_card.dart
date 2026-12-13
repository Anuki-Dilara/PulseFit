import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/colors.dart';

class WorkoutSyncStatusCard extends StatelessWidget {
  final bool hasNetworkConnection;
  final bool isBackendAvailable;
  final bool isSyncing;
  final int pendingCount;
  final String? errorMessage;
  final VoidCallback onRetry;
  final bool showSyncSuccess;
  const WorkoutSyncStatusCard({
    super.key,
    required this.hasNetworkConnection,
    required this.isBackendAvailable,
    required this.isSyncing,
    required this.pendingCount,
    required this.errorMessage,
    required this.onRetry,
    this.showSyncSuccess = false,
  });
  @override
  Widget build(BuildContext context) {
    late IconData statusIcon;
    late Color statusColor;
    late Color statusBackground;
    late String title;
    late String description;

    if (!hasNetworkConnection) {
      if (showSyncSuccess) {
        statusIcon = Icons.cloud_done_outlined;
        statusColor = const Color(0xFF26966F);
        statusBackground = const Color(0xFFE6F6EF);
        title = 'Everything up to date';
        description = 'Your workouts are saved and up to date.';
      } else if (!hasNetworkConnection) {
        statusIcon = Icons.cloud_off_outlined;
        statusColor = PulseFitColors.textSecondary;
        statusBackground = PulseFitColors.background;
        title = "You're offline";
        description = 'Your saved workouts are available on this device.';
      }
    } else if (!isBackendAvailable) {
      if (pendingCount > 0) {
        statusIcon = Icons.cloud_upload_outlined;
        statusColor = const Color(0xFFD49A27);
        statusBackground = const Color(0xFFFFF5DF);
        title = 'Waiting for server';
        description = 'Your changes are saved on this device and will sync when PulseFit is available.';
      } else {
        statusIcon = Icons.cloud_off_outlined;
        statusColor = PulseFitColors.error;
        statusBackground = PulseFitColors.error.withValues(alpha: 0.08);
        title = "Couldn't connect to the server";
        description = "PulseFit is temporarily unavailable. We'll try again automatically.";
      }
    } else if (errorMessage != null) {
      statusIcon = Icons.sync_problem_outlined;
      statusColor = PulseFitColors.error;
      statusBackground = PulseFitColors.error.withValues(alpha: 0.08);
      title = "Couldn't sync your changes";
      description = "We'll try again automatically.";
    } else if (pendingCount > 0) {
      statusIcon = Icons.sync_rounded;
      statusColor = PulseFitColors.secondary;
      statusBackground = PulseFitColors.progressBackground;

      title = isSyncing ? 'Syncing changes' : 'Changes waiting to sync';
      description = isSyncing
          ? 'Your workouts are being updated.'
          : 'Your saved changes are waiting to sync.';
    } else {
      statusIcon = Icons.cloud_done_outlined;
      statusColor = const Color(0xFF26966F);
      statusBackground = const Color(0xFFE6F6EF);
      title = 'Everything up to date';
      description = 'Your workouts are saved and up to date.';
    }

    final showRetryButton =
        !showSyncSuccess &&
        hasNetworkConnection &&
        (!isBackendAvailable || errorMessage != null);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: PulseFitColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PulseFitColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(statusIcon, color: statusColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: const TextStyle(
                        color: PulseFitColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showRetryButton) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: isSyncing ? null : onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: Text(isSyncing ? 'Retrying...' : 'Try again'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
