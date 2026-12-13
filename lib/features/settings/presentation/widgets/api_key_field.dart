import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// Obscured API key input with a visibility toggle and save action.
class ApiKeyField extends StatefulWidget {
  const ApiKeyField({
    super.key,
    required this.onSave,
    this.hasSavedKey = false,
    this.onRemove,
    this.errorText,
    this.busy = false,
    this.saveLabel = 'Save key',
  });

  final ValueChanged<String> onSave;
  final VoidCallback? onRemove;
  final bool hasSavedKey;
  final String? errorText;
  final bool busy;
  final String saveLabel;

  @override
  State<ApiKeyField> createState() => ApiKeyFieldState();
}

class ApiKeyFieldState extends State<ApiKeyField> {
  final TextEditingController _controller = TextEditingController();
  bool _obscure = true;

  String get text => _controller.text;

  void clear() => _controller.clear();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.hasSavedKey)
          Padding(
            padding: const EdgeInsets.only(bottom: Spacing.sm),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
                const SizedBox(width: Spacing.xs),
                const Expanded(child: Text('A key is saved in secure storage')),
                if (widget.onRemove != null)
                  TextButton(
                    onPressed: widget.busy ? null : widget.onRemove,
                    child: const Text('Remove'),
                  ),
              ],
            ),
          ),
        TextField(
          key: const ValueKey('api-key-field'),
          controller: _controller,
          obscureText: _obscure,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.visiblePassword,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => widget.onSave(_controller.text),
          decoration: InputDecoration(
            labelText: widget.hasSavedKey ? 'Replace API key' : 'API key',
            hintText: 'sk-…',
            errorText: widget.errorText,
            prefixIcon: const Icon(Icons.key_rounded),
            suffixIcon: IconButton(
              tooltip: _obscure ? 'Show key' : 'Hide key',
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(
                _obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),
        const SizedBox(height: Spacing.sm),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.tonal(
            onPressed: widget.busy
                ? null
                : () => widget.onSave(_controller.text),
            child: widget.busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.saveLabel),
          ),
        ),
      ],
    );
  }
}
