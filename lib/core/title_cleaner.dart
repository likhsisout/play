/// Pure utility for display-only track title sanitization.
///
/// NOTE: Invariant: NEVER mutate stored track titles in Hive or domain entities.
/// This cleaner is strictly applied at UI rendering time.
abstract final class TitleCleaner {
  static final RegExp _audioExtRegex = RegExp(r'\.(mp3|m4a|flac|wav|aac|ogg|opus)$', caseSensitive: false);
  static final RegExp _datePrefixRegex = RegExp(r'^(?:\d{8}[_-]\d{6}[_-]?|AUD[_-]\d{8}[_-]WA\d+[_-]?|REC[_-]\d{8}[_-]?)', caseSensitive: false);
  static final RegExp _multiSpaceRegex = RegExp(r'\s+');

  /// Cleans a raw filename or title for pleasant display in tiles and player headers.
  static String clean(String rawTitle) {
    if (rawTitle.isEmpty) return 'Unknown Title';

    var cleaned = rawTitle.trim();

    // Remove file extension if present in title
    cleaned = cleaned.replaceFirst(_audioExtRegex, '');

    // Remove recording/whatsapp audio date prefixes if present
    cleaned = cleaned.replaceFirst(_datePrefixRegex, '');

    // Replace underscores with spaces only if there are underscores and few or no spaces
    if (cleaned.contains('_') && !cleaned.contains(' ')) {
      cleaned = cleaned.replaceAll('_', ' ');
    }

    cleaned = cleaned.replaceAll(_multiSpaceRegex, ' ').trim();

    return cleaned.isNotEmpty ? cleaned : rawTitle;
  }
}
