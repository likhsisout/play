import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app_theme.dart';
import '../../../core/design_tokens.dart';
import '../../../core/dynamic_theme_cubit.dart';
import '../../blocs/settings_bloc.dart';
import '../../blocs/settings_event.dart';
import '../../blocs/settings_state.dart';
import '../../widgets/squiggly_seek_bar.dart';

/// Material 3 Expressive Appearance & Theming Settings Page.
class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Appearance & Themes'),
        centerTitle: false,
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final isDynamicSelected = state.accentColorKey == AppAccents.dynamicKey;

          return ListView(
            padding: const EdgeInsets.symmetric(
              vertical: DesignTokens.space12,
              horizontal: DesignTokens.space16,
            ),
            children: [
              // Theme Mode Card
              _buildSectionHeader(context, 'THEME MODE', Icons.brightness_6_rounded),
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
                      Text(
                        'Display Mode',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: DesignTokens.space12),
                      SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_rounded, size: 18),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded, size: 18),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded, size: 18),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {state.themeMode},
                        onSelectionChanged: (modes) {
                          final mode = modes.first;
                          context.read<SettingsBloc>().add(ChangeThemeModeEvent(mode));
                          context.read<DynamicThemeCubit>().setThemeMode(mode);
                        },
                      ),
                      const SizedBox(height: DesignTokens.space16),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Container(
                          padding: const EdgeInsets.all(DesignTokens.space8),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.contrast_rounded, color: colorScheme.primary, size: 20),
                        ),
                        title: const Text('AMOLED Pure Black', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('True #000000 background for maximum OLED battery savings'),
                        value: state.amoledDark,
                        onChanged: (value) {
                          context.read<SettingsBloc>().add(ToggleAmoledDarkEvent(value));
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space24),

              // Color Palettes
              _buildSectionHeader(context, 'COLOR PALETTES', Icons.palette_rounded),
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
                      // Dynamic Monet Palette
                      PressableScale(
                        child: GestureDetector(
                          onTap: () {
                            context.read<SettingsBloc>().add(const ChangeAccentColorEvent(AppAccents.dynamicKey));
                            context.read<DynamicThemeCubit>().setAccentKey(AppAccents.dynamicKey);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(DesignTokens.space16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  colorScheme.primaryContainer.withValues(alpha: 0.8),
                                  colorScheme.secondaryContainer.withValues(alpha: 0.6),
                                  colorScheme.surfaceContainerHigh,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isDynamicSelected ? colorScheme.primary : Colors.transparent,
                                width: 2,
                              ),
                              boxShadow: isDynamicSelected
                                  ? [
                                      BoxShadow(
                                        color: colorScheme.primary.withValues(alpha: 0.25),
                                        blurRadius: 14,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const SweepGradient(
                                      colors: [
                                        Color(0xFF6750A4),
                                        Color(0xFF0061A4),
                                        Color(0xFF006A6A),
                                        Color(0xFF2E6C38),
                                        Color(0xFF8C5000),
                                        Color(0xFFB3261E),
                                        Color(0xFF9B4062),
                                        Color(0xFF6750A4),
                                      ],
                                    ),
                                  ),
                                  child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
                                ),
                                const SizedBox(width: DesignTokens.space12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            'Dynamic Monet Engine',
                                            style: theme.textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(width: DesignTokens.space8),
                                          if (isDynamicSelected)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: colorScheme.primary,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                'ACTIVE',
                                                style: theme.textTheme.labelSmall?.copyWith(
                                                  color: colorScheme.onPrimary,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 0.6,
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Extracts rich colors dynamically from system wallpaper & album art',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDynamicSelected ? colorScheme.primary : colorScheme.outline,
                                      width: 2,
                                    ),
                                  ),
                                  child: isDynamicSelected
                                      ? Center(
                                          child: Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: colorScheme.primary,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: DesignTokens.space16),

                      Text(
                        'Curated Accent Palettes',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: DesignTokens.space8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 2.3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: AppAccents.options.where((o) => !o.isDynamic).length,
                        itemBuilder: (context, index) {
                          final staticOptions = AppAccents.options.where((o) => !o.isDynamic).toList();
                          final option = staticOptions[index];
                          final isSelected = state.accentColorKey == option.key;
                          final accentColor = option.color ?? colorScheme.primary;

                          return PressableScale(
                            child: GestureDetector(
                              onTap: () {
                                context.read<SettingsBloc>().add(ChangeAccentColorEvent(option.key));
                                context.read<DynamicThemeCubit>().setAccentKey(option.key);
                              },
                              child: AnimatedContainer(
                                duration: DesignTokens.durationQuick,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? accentColor.withValues(alpha: 0.16)
                                      : colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected ? accentColor : colorScheme.outlineVariant.withValues(alpha: 0.4),
                                    width: isSelected ? 2.0 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: accentColor,
                                        shape: BoxShape.circle,
                                      ),
                                      child: isSelected
                                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        option.label,
                                        style: theme.textTheme.titleSmall?.copyWith(
                                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                          color: isSelected ? accentColor : colorScheme.onSurface,
                                          fontSize: 13,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space24),

              // Seekbar Wave Style
              _buildSectionHeader(context, 'PLAYER SEEKBAR STYLE', Icons.graphic_eq_rounded),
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
                      Text(
                        'Sinusoidal Waves vs. Sleek Straight Track',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: DesignTokens.space4),
                      Text(
                        'Choose the seekbar motion physics on the full now-playing screen',
                        style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: DesignTokens.space16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildProgressStyleTile(
                              context,
                              label: 'Sinusoidal Wave',
                              isStraight: false,
                              isSelected: state.progressBarStyle != 'straight',
                              onTap: () {
                                context.read<SettingsBloc>().add(const ChangeProgressBarStyleEvent('wave'));
                              },
                            ),
                          ),
                          const SizedBox(width: DesignTokens.space12),
                          Expanded(
                            child: _buildProgressStyleTile(
                              context,
                              label: 'Sleek Straight',
                              isStraight: true,
                              isSelected: state.progressBarStyle == 'straight',
                              onTap: () {
                                context.read<SettingsBloc>().add(const ChangeProgressBarStyleEvent('straight'));
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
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

  Widget _buildProgressStyleTile(
    BuildContext context, {
    required String label,
    required bool isStraight,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PressableScale(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: DesignTokens.durationQuick,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primaryContainer.withValues(alpha: 0.4)
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? colorScheme.primary : colorScheme.outlineVariant.withValues(alpha: 0.4),
              width: isSelected ? 2.0 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? colorScheme.primary : colorScheme.onSurface,
                    ),
                  ),
                  if (isSelected)
                    Icon(Icons.check_circle_rounded, color: colorScheme.primary, size: 18),
                ],
              ),
              const SizedBox(height: DesignTokens.space8),
              IgnorePointer(
                child: SizedBox(
                  height: 24,
                  child: SquigglySeekBar(
                    positionMs: 45000,
                    durationMs: 120000,
                    isPlaying: true,
                    isStraight: isStraight,
                    onSeek: (_) {},
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
