import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/player_bloc.dart';
import '../blocs/player_event.dart';
import '../blocs/player_state.dart';

/// Interactive playback speed sheet featuring a continuous precision slider (0.5x - 2.5x)
/// alongside fast Material 3 Expressive preset pills.
class PlaybackSpeedSheet extends StatelessWidget {
  const PlaybackSpeedSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<PlayerBloc>(),
        child: const PlaybackSpeedSheet(),
      ),
    );
  }

  static const List<double> _presets = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocBuilder<PlayerBloc, PlayerState>(
      buildWhen: (prev, curr) => prev.playbackSpeed != curr.playbackSpeed,
      builder: (context, state) {
        final currentSpeed = state.playbackSpeed;

        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHigh,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            top: 12,
            left: 24,
            right: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 28,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 4),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.speed_rounded, color: colorScheme.onPrimaryContainer, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Playback Speed',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${currentSpeed.toStringAsFixed(2)}x',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Continuous Slider (0.50x to 2.50x)
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 6,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                  activeTrackColor: colorScheme.primary,
                  inactiveTrackColor: colorScheme.surfaceContainerHighest,
                ),
                child: Slider(
                  value: currentSpeed.clamp(0.5, 2.5),
                  min: 0.5,
                  max: 2.5,
                  divisions: 40, // 0.05 increments
                  onChanged: (val) {
                    final rounded = double.parse(val.toStringAsFixed(2));
                    HapticFeedback.selectionClick();
                    context.read<PlayerBloc>().add(SetPlaybackSpeedRequested(rounded));
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Quick Presets Row
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _presets.map((preset) {
                  final isSelected = (currentSpeed - preset).abs() < 0.01;
                  return ChoiceChip(
                    label: Text(
                      preset == 1.0 ? '1.0x (Normal)' : '${preset}x',
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: colorScheme.primaryContainer,
                    labelStyle: TextStyle(
                      color: isSelected ? colorScheme.onPrimaryContainer : colorScheme.onSurface,
                    ),
                    onSelected: (_) {
                      HapticFeedback.lightImpact();
                      context.read<PlayerBloc>().add(SetPlaybackSpeedRequested(preset));
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
