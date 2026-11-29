import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';

/// Material 3 Expressive About & Privacy Invariants Page.
class AboutSettingsPage extends StatelessWidget {
  const AboutSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('About & Privacy'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          vertical: DesignTokens.space12,
          horizontal: DesignTokens.space16,
        ),
        children: [
          // App Hero Card
          Card(
            elevation: 0,
            color: colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DesignTokens.radiusGroupedOuter),
            ),
            child: Padding(
              padding: const EdgeInsets.all(DesignTokens.space24),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.25),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(Icons.music_note_rounded, color: colorScheme.primary, size: 40),
                  ),
                  const SizedBox(height: DesignTokens.space16),
                  Text(
                    'Resonance',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version 1.0.0 (Release Build)',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_user_rounded, color: colorScheme.primary, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '100% Offline • Zero Telemetry',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: DesignTokens.space24),

          // Privacy Invariants Card
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 2),
            child: Text(
              'MATHEMATICAL PRIVACY INVARIANTS',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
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
                  _buildInvariantTile(
                    context,
                    icon: Icons.wifi_off_rounded,
                    title: 'Zero Network Permissions',
                    subtitle: 'Resonance does not include android.permission.INTERNET. It cannot make any web requests or transmit data.',
                  ),
                  const Divider(height: 24),
                  _buildInvariantTile(
                    context,
                    icon: Icons.shield_rounded,
                    title: 'Zero SDK Analytics or Trackers',
                    subtitle: 'No Firebase, Sentry, Google Analytics, or remote loggers. Your listening history never leaves your device.',
                  ),
                  const Divider(height: 24),
                  _buildInvariantTile(
                    context,
                    icon: Icons.sd_card_rounded,
                    title: 'Read-Only Media Access',
                    subtitle: 'Queries only local audio media and album covers without write access or file tampering.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: DesignTokens.space24),

          // Technical Specifications Card
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 2),
            child: Text(
              'ARCHITECTURE & DESIGN',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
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
                  _buildSpecTile(context, 'UI Framework', 'Flutter 3 & Material 3 Expressive (M3E)'),
                  const Divider(height: 16),
                  _buildSpecTile(context, 'State Management', 'flutter_bloc & Clean Architecture'),
                  const Divider(height: 16),
                  _buildSpecTile(context, 'Audio Engine', 'Low-latency native playback with pitch/speed control'),
                  const Divider(height: 16),
                  _buildSpecTile(context, 'Local Storage', 'Hive lightweight encrypted-ready key-value store'),
                ],
              ),
            ),
          ),
          const SizedBox(height: DesignTokens.space24),

          // Open Source Licenses Button
          OutlinedButton.icon(
            icon: const Icon(Icons.source_rounded),
            label: const Text('View Open Source Licenses'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () {
              showLicensePage(
                context: context,
                applicationName: 'Resonance',
                applicationVersion: '1.0.0',
                applicationIcon: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(Icons.music_note_rounded, color: colorScheme.primary, size: 36),
                ),
                applicationLegalese: '100% Offline Music Player • Zero Telemetry & Privacy First',
              );
            },
          ),
          const SizedBox(height: DesignTokens.space32),
        ],
      ),
    );
  }

  Widget _buildInvariantTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(DesignTokens.space8),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.5),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: colorScheme.primary, size: 20),
        ),
        const SizedBox(width: DesignTokens.space12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpecTile(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface)),
        Text(value, style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
      ],
    );
  }
}
