import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/time_formatter.dart';
import '../../domain/track.dart';

/// Material 3 Expressive bottom sheet for viewing audio file technical details and metadata.
class TrackDetailsSheet extends StatelessWidget {
  final Track track;

  const TrackDetailsSheet({super.key, required this.track});

  static void show(BuildContext context, Track track) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => TrackDetailsSheet(track: track),
    );
  }

  String _getFileExtension(String path) {
    final dotIndex = path.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < path.length - 1) {
      return path.substring(dotIndex + 1).toUpperCase();
    }
    return 'AUDIO';
  }

  String _getFileSize(String rawPath) {
    try {
      final path = rawPath.startsWith('file://') ? rawPath.replaceFirst('file://', '') : rawPath;
      final file = File(path);
      if (file.existsSync()) {
        final bytes = file.lengthSync();
        final mb = bytes / (1024 * 1024);
        return '${mb.toStringAsFixed(2)} MB';
      }
    } catch (_) {}
    return 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final extension = _getFileExtension(track.uri);
    final fileSize = _getFileSize(track.uri);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),

              Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: colorScheme.primary, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'Track Details',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      extension,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _buildDetailItem(
                context,
                icon: Icons.title_rounded,
                label: 'Title',
                value: track.title,
              ),
              _buildDetailItem(
                context,
                icon: Icons.person_rounded,
                label: 'Artist',
                value: track.artist,
              ),
              _buildDetailItem(
                context,
                icon: Icons.album_rounded,
                label: 'Album',
                value: track.album,
              ),
              _buildDetailItem(
                context,
                icon: Icons.timer_outlined,
                label: 'Duration',
                value: TimeFormatter.formatMs(track.durationMs),
              ),
              _buildDetailItem(
                context,
                icon: Icons.sd_card_outlined,
                label: 'File Size',
                value: fileSize,
              ),
              _buildDetailItem(
                context,
                icon: Icons.folder_open_rounded,
                label: 'File Path',
                value: track.uri,
                isPath: true,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    bool isPath = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: isPath ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (isPath)
            IconButton(
              icon: const Icon(Icons.copy_rounded, size: 20),
              tooltip: 'Copy Path',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('File path copied to clipboard')),
                );
              },
            ),
        ],
      ),
    );
  }
}
