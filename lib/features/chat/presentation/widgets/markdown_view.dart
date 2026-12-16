import 'package:flutter/material.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:highlight/languages/all.dart';
import 'package:markdown/markdown.dart' as md;

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/chat_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/clipboard_helper.dart';

/// Renders assistant markdown (GitHub flavored) with custom code blocks.
class MarkdownView extends StatelessWidget {
  const MarkdownView({super.key, required this.data});

  final String data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chat = ChatColors.of(context);
    final text = theme.textTheme;
    final body = text.bodyLarge?.copyWith(color: chat.onAssistantBubble);

    final sheet = MarkdownStyleSheet.fromTheme(theme).copyWith(
      p: body,
      a: body?.copyWith(
        color: theme.colorScheme.primary,
        decoration: TextDecoration.underline,
        decorationColor: theme.colorScheme.primary.withValues(alpha: 0.4),
      ),
      h1: text.headlineSmall,
      h2: text.titleLarge,
      h3: text.titleMedium,
      h4: text.titleSmall,
      listBullet: body,
      strong: const TextStyle(fontWeight: FontWeight.w700),
      blockSpacing: Spacing.sm,
      listIndent: Spacing.lg,
      code:
          AppTypography.mono(
            (body?.fontSize ?? 16) * 0.88,
            theme.colorScheme.secondary,
          ).copyWith(
            backgroundColor: theme.colorScheme.secondary.withValues(
              alpha: 0.10,
            ),
          ),
      // The code card draws its own chrome.
      codeblockDecoration: const BoxDecoration(),
      codeblockPadding: EdgeInsets.zero,
      blockquoteDecoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: theme.colorScheme.primary, width: 3),
        ),
        color: theme.colorScheme.primary.withValues(alpha: 0.06),
      ),
      blockquotePadding: const EdgeInsets.fromLTRB(
        Spacing.md,
        Spacing.xs,
        Spacing.sm,
        Spacing.xs,
      ),
      tableBorder: TableBorder.all(
        color: theme.colorScheme.outlineVariant,
        borderRadius: Radii.smAll,
      ),
      // Size columns to their content and let wide tables scroll sideways
      // (the package adds the scroll view for intrinsic widths). The default
      // flex widths squeeze columns on phones and split words mid-word.
      tableColumnWidth: const IntrinsicColumnWidth(),
      tableScrollbarThumbVisibility: false,
      tableHead: text.labelLarge,
      tableBody: text.bodyMedium,
      tableCellsPadding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.xs,
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
    );

    return MarkdownBody(
      data: data,
      styleSheet: sheet,
      softLineBreak: true,
      extensionSet: md.ExtensionSet.gitHubFlavored,
      builders: {'pre': CodeBlockBuilder()},
      onTapLink: (text, href, title) {
        // No browser dependency yet: links are copied instead of opened.
        if (href != null) {
          ClipboardHelper.copy(context, href, confirmation: 'Link copied');
        }
      },
    );
  }
}

class CodeBlockBuilder extends MarkdownElementBuilder {
  @override
  bool isBlockElement() => true;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    var language = '';
    final first = element.children?.firstOrNull;
    if (first is md.Element) {
      final cls = first.attributes['class'] ?? '';
      if (cls.startsWith('language-')) language = cls.substring(9);
    }
    var code = element.textContent;
    if (code.endsWith('\n')) code = code.substring(0, code.length - 1);
    return CodeBlock(code: code, language: language);
  }
}

/// Dark code card with a language label, copy button and horizontal scroll.
class CodeBlock extends StatelessWidget {
  const CodeBlock({super.key, required this.code, this.language = ''});

  final String code;
  final String language;

  static const Map<String, String> _aliases = {
    'js': 'javascript',
    'jsx': 'javascript',
    'ts': 'typescript',
    'tsx': 'typescript',
    'py': 'python',
    'sh': 'bash',
    'shell': 'bash',
    'zsh': 'bash',
    'console': 'bash',
    'yml': 'yaml',
    'kt': 'kotlin',
    'rb': 'ruby',
    'rs': 'rust',
    'golang': 'go',
    'c++': 'cpp',
    'csharp': 'cs',
    'c#': 'cs',
    'html': 'xml',
    'objc': 'objectivec',
    'md': 'markdown',
    'jsonc': 'json',
    'text': 'plaintext',
    'txt': 'plaintext',
  };

  static final Map<String, TextStyle> _theme = {
    ...atomOneDarkTheme,
    'root': (atomOneDarkTheme['root'] ?? const TextStyle()).copyWith(
      backgroundColor: Colors.transparent,
    ),
  };

  /// Canonical highlight.js name, or `plaintext` when unsupported.
  static String resolveLanguage(String raw) {
    final lower = raw.trim().toLowerCase();
    final name = _aliases[lower] ?? lower;
    return allLanguages.containsKey(name) ? name : 'plaintext';
  }

  @override
  Widget build(BuildContext context) {
    final chat = ChatColors.of(context);
    final label = language.isEmpty ? 'code' : language.toLowerCase();
    final fontSize = Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: Spacing.xxs),
      decoration: BoxDecoration(
        color: chat.codeBackground,
        borderRadius: Radii.mdAll,
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ColoredBox(
            color: chat.codeHeader,
            child: Padding(
              padding: const EdgeInsets.only(left: Spacing.md),
              child: Row(
                children: [
                  Icon(
                    Icons.code_rounded,
                    size: 16,
                    color: chat.codeForeground.withValues(alpha: 0.6),
                  ),
                  const SizedBox(width: Spacing.xs),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.mono(
                        12,
                        chat.codeForeground.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => ClipboardHelper.copy(
                      context,
                      code,
                      confirmation: 'Code copied',
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: chat.codeForeground.withValues(
                        alpha: 0.85,
                      ),
                    ),
                    icon: const Icon(Icons.content_copy_rounded, size: 16),
                    label: Text('Copy', semanticsLabel: 'Copy $label code'),
                  ),
                ],
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(Spacing.md),
            child: HighlightView(
              code,
              language: resolveLanguage(language),
              theme: _theme,
              textStyle: AppTypography.mono(
                fontSize * 0.92,
                chat.codeForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
