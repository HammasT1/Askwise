import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// Chat-specific colors that don't map cleanly onto [ColorScheme].
@immutable
final class ChatColors extends ThemeExtension<ChatColors> {
  const ChatColors({
    required this.userBubbleGradient,
    required this.onUserBubble,
    required this.assistantBubble,
    required this.assistantBubbleBorder,
    required this.onAssistantBubble,
    required this.codeBackground,
    required this.codeHeader,
    required this.codeForeground,
    required this.timestamp,
    required this.glassTint,
    required this.glassBorder,
    required this.glassBlurSigma,
    required this.ambientBlobs,
    required this.dangerSurface,
    required this.onDangerSurface,
  });

  final Gradient userBubbleGradient;
  final Color onUserBubble;
  final Color assistantBubble;
  final Color assistantBubbleBorder;
  final Color onAssistantBubble;
  final Color codeBackground;
  final Color codeHeader;
  final Color codeForeground;
  final Color timestamp;
  final Color glassTint;
  final Color glassBorder;
  final double glassBlurSigma;

  /// Colors for the animated ambient background blobs.
  final List<Color> ambientBlobs;
  final Color dangerSurface;
  final Color onDangerSurface;

  static ChatColors of(BuildContext context) =>
      Theme.of(context).extension<ChatColors>()!;

  static const ChatColors light = ChatColors(
    userBubbleGradient: AppPalette.accentGradient,
    onUserBubble: Colors.white,
    assistantBubble: AppPalette.lightSurface,
    assistantBubbleBorder: AppPalette.lightOutline,
    onAssistantBubble: AppPalette.lightInk,
    codeBackground: Color(0xFF14141F),
    codeHeader: Color(0xFF1E1E2C),
    codeForeground: Color(0xFFE4E4F0),
    timestamp: AppPalette.lightInkMuted,
    glassTint: Color(0xB8FFFFFF),
    glassBorder: Color(0x66FFFFFF),
    glassBlurSigma: 18,
    ambientBlobs: [Color(0x665B4BEA), Color(0x55E64980), Color(0x4D22B8CF)],
    dangerSurface: Color(0xFFFFF0F0),
    onDangerSurface: Color(0xFFA51D2D),
  );

  static const ChatColors dark = ChatColors(
    userBubbleGradient: AppPalette.accentGradient,
    onUserBubble: Colors.white,
    assistantBubble: AppPalette.darkSurfaceLow,
    assistantBubbleBorder: AppPalette.darkOutline,
    onAssistantBubble: AppPalette.darkInk,
    codeBackground: Color(0xFF0A0A10),
    codeHeader: Color(0xFF16161F),
    codeForeground: Color(0xFFE4E4F0),
    timestamp: AppPalette.darkInkMuted,
    glassTint: Color(0xB013131C),
    glassBorder: Color(0x1FFFFFFF),
    glassBlurSigma: 22,
    ambientBlobs: [Color(0x595B4BEA), Color(0x409333EA), Color(0x3322B8CF)],
    dangerSurface: Color(0xFF2A1316),
    onDangerSurface: Color(0xFFFFB3B8),
  );

  @override
  ChatColors copyWith({
    Gradient? userBubbleGradient,
    Color? onUserBubble,
    Color? assistantBubble,
    Color? assistantBubbleBorder,
    Color? onAssistantBubble,
    Color? codeBackground,
    Color? codeHeader,
    Color? codeForeground,
    Color? timestamp,
    Color? glassTint,
    Color? glassBorder,
    double? glassBlurSigma,
    List<Color>? ambientBlobs,
    Color? dangerSurface,
    Color? onDangerSurface,
  }) => ChatColors(
    userBubbleGradient: userBubbleGradient ?? this.userBubbleGradient,
    onUserBubble: onUserBubble ?? this.onUserBubble,
    assistantBubble: assistantBubble ?? this.assistantBubble,
    assistantBubbleBorder: assistantBubbleBorder ?? this.assistantBubbleBorder,
    onAssistantBubble: onAssistantBubble ?? this.onAssistantBubble,
    codeBackground: codeBackground ?? this.codeBackground,
    codeHeader: codeHeader ?? this.codeHeader,
    codeForeground: codeForeground ?? this.codeForeground,
    timestamp: timestamp ?? this.timestamp,
    glassTint: glassTint ?? this.glassTint,
    glassBorder: glassBorder ?? this.glassBorder,
    glassBlurSigma: glassBlurSigma ?? this.glassBlurSigma,
    ambientBlobs: ambientBlobs ?? this.ambientBlobs,
    dangerSurface: dangerSurface ?? this.dangerSurface,
    onDangerSurface: onDangerSurface ?? this.onDangerSurface,
  );

  @override
  ChatColors lerp(ThemeExtension<ChatColors>? other, double t) {
    if (other is! ChatColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return ChatColors(
      userBubbleGradient: Gradient.lerp(
        userBubbleGradient,
        other.userBubbleGradient,
        t,
      )!,
      onUserBubble: c(onUserBubble, other.onUserBubble),
      assistantBubble: c(assistantBubble, other.assistantBubble),
      assistantBubbleBorder: c(
        assistantBubbleBorder,
        other.assistantBubbleBorder,
      ),
      onAssistantBubble: c(onAssistantBubble, other.onAssistantBubble),
      codeBackground: c(codeBackground, other.codeBackground),
      codeHeader: c(codeHeader, other.codeHeader),
      codeForeground: c(codeForeground, other.codeForeground),
      timestamp: c(timestamp, other.timestamp),
      glassTint: c(glassTint, other.glassTint),
      glassBorder: c(glassBorder, other.glassBorder),
      glassBlurSigma: lerpDouble(glassBlurSigma, other.glassBlurSigma, t)!,
      ambientBlobs: [
        for (var i = 0; i < ambientBlobs.length; i++)
          c(
            ambientBlobs[i],
            other.ambientBlobs[i % other.ambientBlobs.length],
          ),
      ],
      dangerSurface: c(dangerSurface, other.dangerSurface),
      onDangerSurface: c(onDangerSurface, other.onDangerSurface),
    );
  }
}
