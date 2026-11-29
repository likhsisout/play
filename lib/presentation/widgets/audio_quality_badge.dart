import 'package:flutter/material.dart';
import '../../core/design_tokens.dart';
import '../../domain/track.dart';
import 'stats_for_nerds_sheet.dart';

/// Clickable audio quality and format badge displayed beneath the seekbar,
/// mirroring BitChord's signature quality badge.
///
/// Tapping the badge opens the "Stats for Nerds" bottom sheet with complete
/// offline file and codec telemetry.
class AudioQualityBadge extends StatelessWidget {
  final Track track;

  const AudioQualityBadge({super.key, required this.track});

  String _getQualityLabel(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.flac')) return 'LOSSLESS • FLAC';
    if (lower.endsWith('.wav')) return 'LOSSLESS • WAV';
    if (lower.endsWith('.alac')) return 'LOSSLESS • ALAC';
    if (lower.endsWith('.aiff') || lower.endsWith('.aif')) return 'LOSSLESS • AIFF';
    if (lower.endsWith('.mp3')) return 'MP3';
    if (lower.endsWith('.m4a') || lower.endsWith('.aac')) return 'AAC';
    if (lower.endsWith('.opus')) return 'OPUS';
    if (lower.endsWith('.ogg')) return 'OGG';
    return 'AUDIO';
  }

  bool _isLossless(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.flac') ||
        lower.endsWith('.wav') ||
        lower.endsWith('.alac') ||
        lower.endsWith('.aiff') ||
        lower.endsWith('.aif');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final path = track.uri;
    final isLossless = _isLossless(path);
    final label = _getQualityLabel(path);

    return InkWell(
      onTap: () => StatsForNerdsSheet.show(context, track),
      borderRadius: BorderRadius.circular(DesignTokens.radiusBadge),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isLossless
              ? (theme.brightness == Brightness.dark
                  ? Colors.amber.withValues(alpha: 0.18)
                  : Colors.amber.withValues(alpha: 0.15))
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(DesignTokens.radiusBadge),
          border: Border.all(
            color: isLossless
                ? Colors.amber.withValues(alpha: 0.4)
                : colorScheme.outlineVariant.withValues(alpha: 0.4),
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLossless) ...[
              const Icon(
                Icons.album_rounded,
                size: 11,
                color: Colors.amber,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: isLossless
                    ? Colors.amber
                    : colorScheme.onSurfaceVariant.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
