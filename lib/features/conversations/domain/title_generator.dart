import '../../../core/config/app_constants.dart';

/// Builds a conversation title from the first user message.
abstract final class TitleGenerator {
  static const String fallback = 'New chat';

  static final RegExp _codeFence = RegExp(r'```[\s\S]*?(```|$)');
  static final RegExp _markdown = RegExp(r'[`*_>#~\[\]()|]');
  static final RegExp _url = RegExp(r'https?://\S+');
  static final RegExp _spaces = RegExp(r'\s+');

  static String fromMessage(
    String message, {
    int maxLength = AppConstants.maxTitleLength,
  }) {
    var text = message
        .replaceAll(_codeFence, ' ')
        .replaceAll(_url, ' ')
        .replaceAll(_markdown, ' ')
        .replaceAll(_spaces, ' ')
        .trim();
    if (text.isEmpty) return fallback;

    // Prefer the first sentence if it is reasonably short.
    final sentenceEnd = text.indexOf(RegExp(r'[.?!](\s|$)'));
    if (sentenceEnd > 8 && sentenceEnd < maxLength) {
      text = text.substring(0, sentenceEnd + 1);
    }

    if (text.length > maxLength) {
      final cut = text.substring(0, maxLength);
      final lastSpace = cut.lastIndexOf(' ');
      text =
          '${(lastSpace > maxLength * 0.5 ? cut.substring(0, lastSpace) : cut).trimRight()}…';
    }
    return text[0].toUpperCase() + text.substring(1);
  }

  /// Short single-line preview for list rows.
  static String preview(String message, {int maxLength = 120}) {
    // Placeholder survives markdown stripping, then becomes "[code]".
    const marker = '\u0000';
    final text = message
        .replaceAll(_codeFence, ' $marker ')
        .replaceAll(_markdown, '')
        .replaceAll(marker, '[code]')
        .replaceAll(_spaces, ' ')
        .trim();
    return text.length <= maxLength
        ? text
        : '${text.substring(0, maxLength).trimRight()}…';
  }
}
