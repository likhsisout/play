/// Utility for formatting playback milliseconds and Durations.
class TimeFormatter {
  const TimeFormatter._();

  /// Formats millisecond integers into `m:ss` or `h:mm:ss`.
  static String formatMs(int milliseconds) {
    if (milliseconds <= 0) return '0:00';

    final totalSeconds = (milliseconds / 1000).floor();
    final seconds = totalSeconds % 60;
    final totalMinutes = (totalSeconds / 60).floor();
    final minutes = totalMinutes % 60;
    final hours = (totalMinutes / 60).floor();

    final secondsStr = seconds.toString().padLeft(2, '0');

    if (hours > 0) {
      final minutesStr = minutes.toString().padLeft(2, '0');
      return '$hours:$minutesStr:$secondsStr';
    }

    return '$minutes:$secondsStr';
  }

  /// Formats a [Duration] object into `m:ss` or `h:mm:ss`.
  static String formatDuration(Duration? duration) {
    if (duration == null) return '0:00';
    return formatMs(duration.inMilliseconds);
  }
}
