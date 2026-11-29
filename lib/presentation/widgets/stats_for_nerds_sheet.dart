import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/design_tokens.dart';
import '../../domain/track.dart';

/// Modal bottom sheet displaying detailed technical audio specifications ("Stats for Nerds")
/// for the current offline local track, inspired by BitChord's nerd stats.
class StatsForNerdsSheet extends StatelessWidget {
  final Track track;

  const StatsForNerdsSheet({super.key, required this.track});

  static Future<void> show(BuildContext context, Track track) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatsForNerdsSheet(track: track),
    );
  }

  String _formatBytes(int? bytes) {
    if (bytes == null || bytes <= 0) return 'Unknown';
    if (bytes >= 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '$bytes B';
  }

  String _detectCodec(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.flac')) return 'FLAC (Free Lossless Audio Codec)';
    if (lower.endsWith('.wav')) return 'WAV (Linear PCM)';
    if (lower.endsWith('.alac') || lower.endsWith('.m4a')) return 'ALAC / AAC (MPEG-4)';
    if (lower.endsWith('.mp3')) return 'MPEG Audio Layer III (MP3)';
    if (lower.endsWith('.ogg')) return 'Ogg Vorbis';
    if (lower.endsWith('.opus')) return 'Opus Audio';
    return 'Audio Stream';
  }

  bool _isLossless(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.flac') ||
        lower.endsWith('.wav') ||
        lower.endsWith('.alac') ||
        lower.endsWith('.aif') ||
        lower.endsWith('.aiff');
  }

  int? _estimateBitrateKbps(int? bytes, int durationMs) {
    if (bytes == null || bytes <= 0 || durationMs <= 0) return null;
    final totalBits = bytes * 8;
    final durationSec = durationMs / 1000.0;
    return (totalBits / durationSec / 1000.0).round();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final path = track.uri;
    final isLossless = _isLossless(path);
    final codec = _detectCodec(path);

    int? sizeBytes = track.sizeBytes;
    if (sizeBytes == null || sizeBytes <= 0) {
      try {
        final f = File(path);
        if (f.existsSync()) {
          sizeBytes = f.lengthSync();
        }
      } catch (_) {}
    }

    final bitrate = _estimateBitrateKbps(sizeBytes, track.durationMs);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(DesignTokens.radiusSheetTop),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4.5,
              decoration: BoxDecoration(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isLossless
                      ? Colors.amber.withValues(alpha: 0.16)
                      : colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isLossless ? Icons.high_quality_rounded : Icons.info_outline_rounded,
                  color: isLossless ? Colors.amber : colorScheme.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stats for Nerds',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      isLossless ? 'High-Resolution Lossless Audio' : 'Standard Offline Media',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isLossless
                      ? Colors.amber.withValues(alpha: 0.2)
                      : colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isLossless ? 'LOSSLESS' : 'OFFLINE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: isLossless ? Colors.amber : colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // Technical Specs Grid
          _buildSpecRow(context, 'Codec', codec),
          _buildSpecRow(
            context,
            'Bitrate',
            bitrate != null ? '$bitrate kbps (Variable / Mean)' : 'Standard Bitrate',
          ),
          _buildSpecRow(
            context,
            'Encoding Profile',
            isLossless ? 'Lossless Compression (Bit-Perfect)' : 'Perceptual Transform Coding',
          ),
          _buildSpecRow(context, 'File Size', _formatBytes(sizeBytes)),
          _buildSpecRow(
            context,
            'Playback Mode',
            '100% Offline (Zero-Network Sandboxed)',
          ),
          _buildSpecRow(
            context,
            'Device File Path',
            path,
            isPath: true,
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildSpecRow(BuildContext context, String label, String value, {bool isPath = false}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: isPath ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isPath ? FontWeight.normal : FontWeight.w600,
                fontSize: isPath ? 12 : 13,
                fontFamily: isPath ? 'monospace' : null,
                color: colorScheme.onSurface,
              ),
              maxLines: isPath ? 2 : 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

