import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design_tokens.dart';
import '../../blocs/player_bloc.dart';
import '../../blocs/player_event.dart';
import '../../blocs/player_state.dart';
import '../../blocs/settings_bloc.dart';
import '../../blocs/settings_event.dart';
import '../../blocs/settings_state.dart';

/// Material 3 Expressive Audio Engine & Playback Settings Page.
class AudioSettingsPage extends StatelessWidget {
  const AudioSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audio & Playback'),
        centerTitle: false,
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.symmetric(
              vertical: DesignTokens.space12,
              horizontal: DesignTokens.space16,
            ),
            children: [
              // Playback State Section
              _buildSectionHeader(context, 'PLAYBACK BEHAVIOR', Icons.play_arrow_rounded),
              const SizedBox(height: DesignTokens.space8),
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusGroupedOuter),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.space16),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Container(
                          padding: const EdgeInsets.all(DesignTokens.space8),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.history_rounded, color: colorScheme.primary, size: 20),
                        ),
                        title: const Text('Remember Playback Position', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Resumes tracks where you left off if duration > 5s and not near end'),
                        value: state.keepPositionEnabled,
                        onChanged: (value) {
                          context.read<SettingsBloc>().add(ToggleKeepPositionEvent(value));
                        },
                      ),
                      const Divider(height: 20),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(DesignTokens.space8),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.tune_rounded, color: colorScheme.primary, size: 20),
                        ),
                        title: const Text('Track Crossfade', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          state.crossfadeSec == 0 ? 'Disabled (Seamless Gapless)' : '${state.crossfadeSec} seconds crossfade',
                        ),
                        trailing: DropdownButton<int>(
                          value: state.crossfadeSec,
                          underline: const SizedBox(),
                          borderRadius: BorderRadius.circular(16),
                          items: const [
                            DropdownMenuItem(value: 0, child: Text('Off (Gapless)')),
                            DropdownMenuItem(value: 3, child: Text('3s')),
                            DropdownMenuItem(value: 5, child: Text('5s')),
                            DropdownMenuItem(value: 8, child: Text('8s')),
                            DropdownMenuItem(value: 12, child: Text('12s')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              context.read<SettingsBloc>().add(ChangeCrossfadeSecEvent(val));
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space24),

              // Audio Engine Section
              _buildSectionHeader(context, 'AUDIO ENGINE & DSP', Icons.headphones_rounded),
              const SizedBox(height: DesignTokens.space8),
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusGroupedOuter),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stereo Balance
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Stereo L-R Balance',
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          if (state.stereoBalance != 0.0)
                            TextButton.icon(
                              icon: const Icon(Icons.restart_alt_rounded, size: 16),
                              label: const Text('Reset', style: TextStyle(fontSize: 12)),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              onPressed: () {
                                context.read<SettingsBloc>().add(const ChangeStereoBalanceEvent(0.0));
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: DesignTokens.space4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('L (Left)', style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                          Text(
                            state.stereoBalance == 0.0
                                ? 'Center (Balanced)'
                                : (state.stereoBalance < 0
                                    ? 'Left ${(state.stereoBalance.abs() * 100).toInt()}%'
                                    : 'Right ${(state.stereoBalance * 100).toInt()}%'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('R (Right)', style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                        ],
                      ),
                      Slider(
                        value: state.stereoBalance,
                        min: -1.0,
                        max: 1.0,
                        divisions: 20,
                        onChanged: (val) {
                          context.read<SettingsBloc>().add(ChangeStereoBalanceEvent(val));
                        },
                      ),
                      const Divider(height: 20),

                      // ReplayGain Normalizer
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Container(
                          padding: const EdgeInsets.all(DesignTokens.space8),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.equalizer_rounded, color: colorScheme.primary, size: 20),
                        ),
                        title: const Text('Volume Normalization (ReplayGain)', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Prevents sudden volume spikes across disparate recording qualities'),
                        value: state.replayGainEnabled,
                        onChanged: (value) {
                          context.read<SettingsBloc>().add(ToggleReplayGainEvent(value));
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space24),

              // Playback Speed Presets
              _buildSectionHeader(context, 'PLAYBACK SPEED & TEMPO', Icons.speed_rounded),
              const SizedBox(height: DesignTokens.space8),
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusGroupedOuter),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.space16),
                  child: BlocBuilder<PlayerBloc, PlayerState>(
                    builder: (context, playerState) {
                      final currentSpeed = playerState.playbackSpeed;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Native Audio Speed',
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${currentSpeed.toStringAsFixed(2)}x',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onPrimaryContainer,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0].map((speed) {
                              final isSelected = (currentSpeed - speed).abs() < 0.05;
                              return ChoiceChip(
                                label: Text('${speed}x'),
                                selected: isSelected,
                                onSelected: (_) {
                                  context.read<PlayerBloc>().add(SetPlaybackSpeedRequested(speed));
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: colorScheme.primary),
          const SizedBox(width: DesignTokens.space8),
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
