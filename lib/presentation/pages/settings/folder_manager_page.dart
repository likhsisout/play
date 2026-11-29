import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design_tokens.dart';
import '../../../domain/folder_filter.dart';
import '../../../domain/navigation_enums.dart';
import '../../../domain/track.dart';
import '../../blocs/library_bloc.dart';
import '../../blocs/library_event.dart';
import '../../blocs/library_state.dart';

class _FolderInfo {
  final String path;
  final String displayName;
  final int trackCount;

  const _FolderInfo({
    required this.path,
    required this.displayName,
    required this.trackCount,
  });
}

/// Dedicated Material 3 Expressive Music Folders Manager Page.
/// Allows inclusion/exclusion of audio directories, clutter filtering, and search.
class FolderManagerPage extends StatefulWidget {
  const FolderManagerPage({super.key});

  @override
  State<FolderManagerPage> createState() => _FolderManagerPageState();
}

class _FolderManagerPageState extends State<FolderManagerPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_FolderInfo> _extractFolders(List<Track> tracks) {
    final folderCounts = <String, int>{};

    for (final track in tracks) {
      final raw = track.uri.startsWith('file://')
          ? track.uri.replaceFirst('file://', '')
          : track.uri;
      final lastSlash = raw.lastIndexOf('/');
      final dirPath = lastSlash > 0 ? raw.substring(0, lastSlash) : '/storage/emulated/0/Music';
      folderCounts[dirPath] = (folderCounts[dirPath] ?? 0) + 1;
    }

    final list = folderCounts.entries.map((e) {
      final segments = e.key.split('/');
      final name = segments.isNotEmpty && segments.last.isNotEmpty
          ? segments.last
          : 'Music';
      return _FolderInfo(
        path: e.key,
        displayName: name,
        trackCount: e.value,
      );
    }).toList();

    list.sort((a, b) => a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Music Folders Manager'),
        centerTitle: false,
      ),
      body: BlocBuilder<LibraryBloc, LibraryState>(
        builder: (context, state) {
          final allFolders = _extractFolders(state.allTracks);
          final filteredFolders = _searchQuery.isEmpty
              ? allFolders
              : allFolders.where((f) {
                  return f.displayName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                      f.path.toLowerCase().contains(_searchQuery.toLowerCase());
                }).toList();

          final currentFilter = state.folderFilter;

          return ListView(
            padding: const EdgeInsets.symmetric(
              vertical: DesignTokens.space12,
              horizontal: DesignTokens.space16,
            ),
            children: [
              // Search Field
              SearchBar(
                controller: _searchController,
                hintText: 'Search scanned folders...',
                leading: const Icon(Icons.search_rounded),
                trailing: [
                  if (_searchQuery.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    ),
                ],
                elevation: const WidgetStatePropertyAll(0),
                backgroundColor: WidgetStatePropertyAll(colorScheme.surfaceContainerLow),
                onChanged: (q) => setState(() => _searchQuery = q.trim()),
              ),
              const SizedBox(height: DesignTokens.space16),

              // Filter Mode Segmented Button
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
                        'Scanning Mode',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: DesignTokens.space12),
                      SegmentedButton<FolderFilterMode>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        segments: const [
                          ButtonSegment(
                            value: FolderFilterMode.allExceptHidden,
                            icon: Icon(Icons.block_rounded, size: 18),
                            label: Text('Exclude Selected'),
                          ),
                          ButtonSegment(
                            value: FolderFilterMode.onlySelected,
                            icon: Icon(Icons.check_circle_outline_rounded, size: 18),
                            label: Text('Whitelist Only'),
                          ),
                        ],
                        selected: {currentFilter.mode},
                        onSelectionChanged: (modes) {
                          final mode = modes.first;
                          context.read<LibraryBloc>().add(
                                UpdateFolderFilterEvent(currentFilter.copyWith(mode: mode)),
                              );
                        },
                      ),
                      const SizedBox(height: DesignTokens.space8),
                      Text(
                        currentFilter.mode == FolderFilterMode.allExceptHidden
                            ? 'Plays audio from all folders except those added to the exclusion list.'
                            : 'Plays audio only from explicitly whitelisted directories.',
                        style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space16),

              // Minimum Duration Clutter Slider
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Filter Short Audio Clutter',
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              currentFilter.minDurationSeconds == 0
                                  ? 'All Durations'
                                  : '≥ ${currentFilter.minDurationSeconds}s',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onPrimaryContainer,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: DesignTokens.space4),
                      Text(
                        'Automatically hides notification sounds, WhatsApp voice notes, and ringtones',
                        style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: DesignTokens.space8),
                      Slider(
                        value: currentFilter.minDurationSeconds.toDouble(),
                        min: 0,
                        max: 60,
                        divisions: 4,
                        label: '${currentFilter.minDurationSeconds}s',
                        onChanged: (val) {
                          context.read<LibraryBloc>().add(
                                UpdateFolderFilterEvent(
                                  currentFilter.copyWith(minDurationSeconds: val.toInt()),
                                ),
                              );
                        },
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('0s (Off)', style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                          Text('15s', style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                          Text('30s', style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                          Text('45s', style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                          Text('60s', style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space24),

              // Discovered Folders List
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'DISCOVERED DIRECTORIES (${filteredFolders.length})',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      currentFilter.mode == FolderFilterMode.allExceptHidden
                          ? '${currentFilter.excludedPaths.length} excluded'
                          : '${currentFilter.includedPaths.length} included',
                      style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),

              if (filteredFolders.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'No directories found',
                      style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ),
                )
              else
                Card(
                  elevation: 0,
                  color: colorScheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusGroupedOuter),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    itemCount: filteredFolders.length,
                    separatorBuilder: (_, _) => const Divider(height: 1, indent: 64),
                    itemBuilder: (context, index) {
                      final folder = filteredFolders[index];
                      final isExcluded = currentFilter.excludedPaths.contains(folder.path);
                      final isIncluded = currentFilter.includedPaths.contains(folder.path);

                      final isChecked = currentFilter.mode == FolderFilterMode.allExceptHidden
                          ? !isExcluded
                          : isIncluded;

                      return ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(DesignTokens.space8),
                          decoration: BoxDecoration(
                            color: isChecked
                                ? colorScheme.primaryContainer.withValues(alpha: 0.6)
                                : colorScheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isChecked ? Icons.folder_rounded : Icons.folder_off_rounded,
                            color: isChecked ? colorScheme.primary : colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          folder.displayName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            decoration: (!isChecked && currentFilter.mode == FolderFilterMode.allExceptHidden)
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        subtitle: Text(
                          '${folder.trackCount} tracks • ${folder.path}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Switch(
                          value: isChecked,
                          onChanged: (val) {
                            FolderFilter updated;
                            if (currentFilter.mode == FolderFilterMode.allExceptHidden) {
                              final updatedExcluded = Set<String>.from(currentFilter.excludedPaths);
                              if (val) {
                                updatedExcluded.remove(folder.path);
                              } else {
                                updatedExcluded.add(folder.path);
                              }
                              updated = currentFilter.copyWith(excludedPaths: updatedExcluded);
                            } else {
                              final updatedIncluded = Set<String>.from(currentFilter.includedPaths);
                              if (val) {
                                updatedIncluded.add(folder.path);
                              } else {
                                updatedIncluded.remove(folder.path);
                              }
                              updated = currentFilter.copyWith(includedPaths: updatedIncluded);
                            }

                            context.read<LibraryBloc>().add(UpdateFolderFilterEvent(updated));

                            if (!val) {
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Excluded "${folder.displayName}" from library'),
                                  duration: const Duration(seconds: 4),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    onPressed: () {
                                      context.read<LibraryBloc>().add(
                                            UpdateFolderFilterEvent(currentFilter),
                                          );
                                    },
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: DesignTokens.space32),
            ],
          );
        },
      ),
    );
  }
}
