abstract final class Routes {
  static const String onboarding = '/onboarding';
  static const String chats = '/chats';
  static const String settings = '/settings';

  static String chat(String id) => '$chats/$id';

  /// Conversation id when [location] is a chat route.
  static String? chatIdOf(Uri location) {
    final segments = location.pathSegments;
    return segments.length >= 2 && segments.first == 'chats'
        ? segments[1]
        : null;
  }
}
