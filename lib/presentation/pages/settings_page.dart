import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/design_tokens.dart';
import '../blocs/library_bloc.dart';
import '../blocs/library_state.dart';
import '../blocs/settings_bloc.dart';
import '../blocs/settings_state.dart';
import 'settings/about_settings_page.dart';
import 'settings/appearance_settings_page.dart';
import 'settings/audio_settings_page.dart';
import 'settings/library_settings_page.dart';

/// Premium Material 3 Expressive Settings Hub.
/// Organized into distinct, navigable categories with smooth transitions.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: false,
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          return BlocBuilder<LibraryBloc, LibraryState>(
            builder: (context, libraryState) {
              final modeName = switch (settingsState.themeMode) {
                ThemeMode.system => 'System theme',
                ThemeMode.light => 'Light theme',
                ThemeMode.dark => 'Dark theme',
              };

              final accentSummary = settingsState.accentColorKey == 'dynamic'
                  ? 'Dynamic Monet'
                  : '${settingsState.accentColorKey[0].toUpperCase()}${settingsState.accentColorKey.substring(1)} accent';

              final clutterSummary = libraryState.folderFilter.minDurationSeconds > 0
                  ? 'Clutter filter ≥ ${libraryState.folderFilter.minDurationSeconds}s'
                  : 'All durations included';

              final excludedCount = libraryState.folderFilter.excludedPaths.length;
              final folderSummary = excludedCount > 0
                  ? '$excludedCount folders excluded • $clutterSummary'
                  : 'All folders active • $clutterSummary';

              return ListView(
                padding: const EdgeInsets.symmetric(
                  vertical: DesignTokens.space12,
                  horizontal: DesignTokens.space16,
                ),
                children: [
                  // Resonance Hero Header Banner
                  Container(
                    padding: const EdgeInsets.all(DesignTokens.space16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colorScheme.primaryContainer.withValues(alpha: 0.6),
                          colorScheme.surfaceContainerHigh,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(DesignTokens.radiusGroupedOuter),
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(DesignTokens.space12),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.graphic_eq_rounded,
                            color: colorScheme.onPrimary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: DesignTokens.space16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Resonance Player Hub',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '100% Offline • High-Fidelity Audio • M3 Expressive',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space24),

                  // Category Cards Group
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'PREFERENCES & CONTROLS',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),

                  // 1. Appearance & Theming Category
                  _buildCategoryCard(
                    context,
                    icon: Icons.palette_rounded,
                    title: 'Appearance & Themes',
                    subtitle: '$modeName • $accentSummary • ${settingsState.progressBarStyle == 'straight' ? 'Straight bar' : 'Waveform bar'}',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AppearanceSettingsPage()),
                      );
                    },
                  ),
                  const SizedBox(height: DesignTokens.space12),

                  // 2. Audio & Playback Category
                  _buildCategoryCard(
                    context,
                    icon: Icons.headphones_rounded,
                    title: 'Audio & Playback',
                    subtitle: settingsState.crossfadeSec == 0
                        ? 'Gapless audio • ReplayGain ${settingsState.replayGainEnabled ? "on" : "off"} • Position restore'
                        : '${settingsState.crossfadeSec}s crossfade • ReplayGain ${settingsState.replayGainEnabled ? "on" : "off"}',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AudioSettingsPage()),
                      );
                    },
                  ),
                  const SizedBox(height: DesignTokens.space12),

                  // 3. Library & Storage Category
                  _buildCategoryCard(
                    context,
                    icon: Icons.folder_special_rounded,
                    title: 'Library & Storage',
                    subtitle: folderSummary,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LibrarySettingsPage()),
                      );
                    },
                  ),
                  const SizedBox(height: DesignTokens.space12),

                  // 4. About & Privacy Category
                  _buildCategoryCard(
                    context,
                    icon: Icons.verified_user_rounded,
                    title: 'About & Privacy',
                    subtitle: 'Version 1.0.0 • Zero network access • Math sandbox isolation',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AboutSettingsPage()),
                      );
                    },
                  ),
                  const SizedBox(height: DesignTokens.space32),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PressableScale(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Card(
          elevation: 0,
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.radiusGroupedOuter),
            side: BorderSide(
              color: colorScheme.outlineVariant.withValues(alpha: 0.35),
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.space16,
              vertical: DesignTokens.space16,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(DesignTokens.space12),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.65),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: colorScheme.primary, size: 24),
                ),
                const SizedBox(width: DesignTokens.space16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: DesignTokens.space8),
                Icon(
                  Icons.chevron_right_rounded,
                  color: colorScheme.onSurfaceVariant,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
