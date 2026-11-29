import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design_tokens.dart';
import '../../blocs/library_bloc.dart';
import '../../blocs/library_event.dart';
import '../../blocs/library_state.dart';
import 'folder_manager_page.dart';

/// Material 3 Expressive Library & Storage Settings Page.
class LibrarySettingsPage extends StatelessWidget {
  const LibrarySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library & Storage'),
        centerTitle: false,
      ),
      body: BlocBuilder<LibraryBloc, LibraryState>(
        builder: (context, state) {
          final filter = state.folderFilter;

          return ListView(
            padding: const EdgeInsets.symmetric(
              vertical: DesignTokens.space12,
              horizontal: DesignTokens.space16,
            ),
            children: [
              // Music Folders Section
              _buildSectionHeader(context, 'DIRECTORY MANAGEMENT', Icons.folder_special_rounded),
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
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(DesignTokens.space8),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.folder_shared_rounded, color: colorScheme.primary, size: 20),
                        ),
                        title: const Text('Music Folders Manager', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          filter.excludedPaths.isNotEmpty
                              ? '${filter.excludedPaths.length} directories excluded from library'
                              : 'Manage included & excluded music folders',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const FolderManagerPage()),
                          );
                        },
                      ),
                      const Divider(height: 20),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(DesignTokens.space8),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.filter_alt_rounded, color: colorScheme.primary, size: 20),
                        ),
                        title: const Text('Clutter Filter Threshold', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          filter.minDurationSeconds == 0
                              ? 'Disabled (includes ringtones & voice notes)'
                              : 'Hiding tracks shorter than ${filter.minDurationSeconds} seconds',
                        ),
                        trailing: DropdownButton<int>(
                          value: filter.minDurationSeconds,
                          underline: const SizedBox(),
                          borderRadius: BorderRadius.circular(16),
                          items: const [
                            DropdownMenuItem(value: 0, child: Text('All (0s)')),
                            DropdownMenuItem(value: 15, child: Text('≥ 15s')),
                            DropdownMenuItem(value: 30, child: Text('≥ 30s')),
                            DropdownMenuItem(value: 60, child: Text('≥ 60s')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              context.read<LibraryBloc>().add(
                                    UpdateFolderFilterEvent(
                                      filter.copyWith(minDurationSeconds: val),
                                    ),
                                  );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space24),

              // Library Scans Section
              _buildSectionHeader(context, 'STORAGE & SCANS', Icons.sync_rounded),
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
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(DesignTokens.space8),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.refresh_rounded, color: colorScheme.primary, size: 20),
                        ),
                        title: const Text('Rescan Device Music', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Forces a comprehensive scan for newly added tracks and SD card audio'),
                        trailing: OutlinedButton(
                          child: const Text('Scan Now'),
                          onPressed: () {
                            context.read<LibraryBloc>().add(const RefreshLibraryEvent());
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Scanning storage for new audio tracks...'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ),
                      const Divider(height: 20),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(DesignTokens.space8),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.sd_card_rounded, color: colorScheme.primary, size: 20),
                        ),
                        title: const Text('Storage Safety Guard', style: TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: const Text('Mathematical sandbox isolation • 100% Offline read-only media access'),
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
}
