/// Single registry for every asset the app will use.
///
/// The app currently ships with NO asset files: every visual is drawn with
/// Material icons, gradients and CustomPainters. When assets are added, put
/// the files at the paths below, register the folders under `flutter: assets:`
/// in pubspec.yaml, and replace the fallback widgets noted in each TODO.
abstract final class AppAssets {
  // ---------------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------------

  // TODO(assets): App icon source, 1024x1024 PNG, no transparency for iOS.
  // Generate platform icons with `flutter_launcher_icons`.
  static const String appIcon = 'assets/brand/app_icon.png';

  // TODO(assets): Adaptive icon foreground for Android, 432x432 PNG with the
  // glyph inside the central 264x264 safe zone.
  static const String appIconForeground =
      'assets/brand/app_icon_foreground.png';

  // TODO(assets): Logo mark used in onboarding and the empty chat state.
  // Replaces `BrandMark` in lib/core/widgets/brand_mark.dart.
  static const String logoMark = 'assets/brand/logo_mark.svg';

  // ---------------------------------------------------------------------------
  // Splash
  // ---------------------------------------------------------------------------

  // TODO(assets): Splash image, 768x768 PNG centered on the background color.
  // Generate native splash screens with `flutter_native_splash`.
  static const String splash = 'assets/brand/splash.png';

  // TODO(assets): Optional dark-mode splash variant.
  static const String splashDark = 'assets/brand/splash_dark.png';

  // ---------------------------------------------------------------------------
  // Avatars
  // ---------------------------------------------------------------------------

  // TODO(assets): Assistant avatar, 256x256 PNG. Replaces the gradient
  // sparkle in `AssistantAvatar` (features/chat/presentation/widgets).
  static const String assistantAvatar = 'assets/avatars/assistant.png';

  // TODO(assets): Default user avatar, 256x256 PNG.
  static const String userAvatar = 'assets/avatars/user.png';

  // ---------------------------------------------------------------------------
  // Illustrations (empty states)
  // ---------------------------------------------------------------------------

  // TODO(assets): Replace the icon in `EmptyState` for each case below.
  // Prefer Lottie JSON (add the `lottie` package) or SVG (`flutter_svg`).
  static const String emptyConversations =
      'assets/illustrations/empty_conversations.json';
  static const String emptySearch = 'assets/illustrations/empty_search.json';
  static const String emptyChat = 'assets/illustrations/empty_chat.json';
  static const String offline = 'assets/illustrations/offline.json';
  static const String error = 'assets/illustrations/error.json';
  static const String onboardingPrivacy =
      'assets/illustrations/onboarding_privacy.json';

  // ---------------------------------------------------------------------------
  // Fonts (optional)
  // ---------------------------------------------------------------------------

  // TODO(assets): Brand typeface. Register under `flutter: fonts:` in
  // pubspec.yaml, then set `AppTypography.fontFamily`.
  static const String fontFamily = 'Inter';
  static const String fontRegular = 'assets/fonts/Inter-Regular.ttf';
  static const String fontMedium = 'assets/fonts/Inter-Medium.ttf';
  static const String fontSemiBold = 'assets/fonts/Inter-SemiBold.ttf';
  static const String fontBold = 'assets/fonts/Inter-Bold.ttf';

  // TODO(assets): Monospace font for code blocks; then set it first in
  // `AppTypography.monoFallback`.
  static const String monoFontFamily = 'JetBrainsMono';
  static const String monoRegular = 'assets/fonts/JetBrainsMono-Regular.ttf';
}
