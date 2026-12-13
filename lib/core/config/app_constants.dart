abstract final class AppConstants {
  static const String appName = 'Askwise';
  static const String appTagline = 'Ask anything. Think clearly.';
  static const String appVersion = '1.0.0';

  /// Width at which the layout switches to two panes.
  static const double twoPaneBreakpoint = 720;

  /// Width of the conversation list pane in two-pane mode.
  static const double listPaneWidth = 340;

  /// Max width of chat content on very wide screens.
  static const double maxChatContentWidth = 820;

  /// Max characters in a generated conversation title.
  static const int maxTitleLength = 48;

  /// How many messages of history are sent with each request.
  static const int maxHistoryMessages = 40;

  /// Minimum interval between streamed UI updates (~25 fps of text, which
  /// keeps markdown re-layout cheap while scrolling stays at full frame rate).
  static const Duration streamUiThrottle = Duration(milliseconds: 40);

  static const Duration searchDebounce = Duration(milliseconds: 250);
}
