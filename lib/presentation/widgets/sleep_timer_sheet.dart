import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/sleep_timer_service.dart';
import '../../core/time_formatter.dart';
import '../blocs/player_bloc.dart';
import '../blocs/player_event.dart';

/// Material 3 Expressive sleep timer bottom sheet.
class SleepTimerSheet extends StatelessWidget {
  const SleepTimerSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const SleepTimerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final timerService = SleepTimerService.instance;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),

            Row(
              children: [
                Icon(Icons.bedtime_rounded, color: colorScheme.primary, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Sleep Timer',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Active Countdown Banner
            ValueListenableBuilder<Duration?>(
              valueListenable: timerService.remainingTimeNotifier,
              builder: (context, remaining, _) {
                final isEndTrack = timerService.currentMode == SleepTimerMode.endOfTrack;
                final isActive = timerService.isActive;

                if (!isActive) return const SizedBox.shrink();

                final statusText = isEndTrack
                    ? 'Timer will pause at the end of this track'
                    : 'Audio will pause in ${remaining != null ? TimeFormatter.formatMs(remaining.inMilliseconds) : ''}';

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.hourglass_bottom_rounded,
                          color: colorScheme.onPrimaryContainer, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          statusText,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          timerService.cancel();
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Sleep timer cancelled')),
                          );
                        },
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Options List
            _buildTimerOption(
              context,
              label: '15 Minutes',
              icon: Icons.timer_outlined,
              onTap: () => _setDuration(context, const Duration(minutes: 15)),
            ),
            _buildTimerOption(
              context,
              label: '30 Minutes',
              icon: Icons.timer_outlined,
              onTap: () => _setDuration(context, const Duration(minutes: 30)),
            ),
            _buildTimerOption(
              context,
              label: '45 Minutes',
              icon: Icons.timer_outlined,
              onTap: () => _setDuration(context, const Duration(minutes: 45)),
            ),
            _buildTimerOption(
              context,
              label: '60 Minutes',
              icon: Icons.timer_outlined,
              onTap: () => _setDuration(context, const Duration(minutes: 60)),
            ),
            _buildTimerOption(
              context,
              label: 'End of Track',
              icon: Icons.skip_next_rounded,
              onTap: () {
                final playerBloc = context.read<PlayerBloc>();
                timerService.setEndOfTrack(onTrigger: () {
                  playerBloc.add(const PauseRequested());
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Playback will pause when track finishes')),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _setDuration(BuildContext context, Duration duration) {
    final playerBloc = context.read<PlayerBloc>();
    SleepTimerService.instance.startDurationTimer(
      duration,
      onTrigger: () {
        playerBloc.add(const PauseRequested());
      },
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sleep timer set for ${duration.inMinutes} minutes'),
      ),
    );
  }

  Widget _buildTimerOption(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      leading: Icon(icon, color: colorScheme.onSurfaceVariant),
      title: Text(label, style: theme.textTheme.bodyLarge),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
      onTap: onTap,
    );
  }
}
