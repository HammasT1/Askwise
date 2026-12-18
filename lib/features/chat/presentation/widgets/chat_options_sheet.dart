import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../conversations/domain/personas.dart';
import '../../../conversations/domain/usecases/conversation_usecases.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';

/// What the user saved in [ChatOptionsSheet].
/// A `null` [model] means "use the default from settings".
typedef ChatOptions = ({String? systemPrompt, String? model});

/// Bottom sheet for per-conversation settings. Returns `null` on cancel.
class ChatOptionsSheet extends StatefulWidget {
  const ChatOptionsSheet({
    super.key,
    required this.systemPrompt,
    required this.model,
    required this.defaultModel,
  });

  final String? systemPrompt;

  /// This conversation's model; `null` uses [defaultModel].
  final String? model;

  /// The model from settings. `null` hides the model picker (demo mode,
  /// where replies don't depend on the model).
  final String? defaultModel;

  static Future<ChatOptions?> show(
    BuildContext context, {
    required String? systemPrompt,
    required String? model,
    required String? defaultModel,
  }) => showModalBottomSheet<ChatOptions>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => ChatOptionsSheet(
      systemPrompt: systemPrompt,
      model: model,
      defaultModel: defaultModel,
    ),
  );

  static IconData iconFor(Persona persona) => switch (persona.id) {
    'code-reviewer' => Icons.code_rounded,
    'tutor' => Icons.school_outlined,
    'translator' => Icons.translate_rounded,
    'concise' => Icons.bolt_rounded,
    'writer' => Icons.edit_note_rounded,
    _ => Icons.person_outline_rounded,
  };

  @override
  State<ChatOptionsSheet> createState() => _ChatOptionsSheetState();
}

class _ChatOptionsSheetState extends State<ChatOptionsSheet> {
  late final TextEditingController _prompt = TextEditingController(
    text: widget.systemPrompt ?? '',
  )..addListener(_onPromptChanged);
  late String? _model = widget.model;

  void _onPromptChanged() => setState(() {});

  @override
  void dispose() {
    _prompt
      ..removeListener(_onPromptChanged)
      ..dispose();
    super.dispose();
  }

  void _apply(Persona? persona) {
    final text = persona?.prompt ?? '';
    _prompt.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _save() => Navigator.pop<ChatOptions>(context, (
    systemPrompt: _prompt.text.trim().isEmpty ? null : _prompt.text.trim(),
    model: SetConversationModel.normalize(_model),
  ));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = _prompt.text.trim();
    final selected = Persona.matching(text);
    final tooLong = text.length > SetSystemPrompt.maxLength;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Spacing.lg,
            0,
            Spacing.lg,
            Spacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text('Chat settings', style: theme.textTheme.titleLarge),
              ),
              if (widget.defaultModel case final defaultModel?) ...[
                const SizedBox(height: Spacing.lg),
                Text('Model', style: theme.textTheme.titleSmall),
                const SizedBox(height: Spacing.sm),
                _ModelField(
                  value: _model,
                  defaultModel: defaultModel,
                  onChanged: (m) => setState(() => _model = m),
                ),
              ],
              const SizedBox(height: Spacing.lg),
              Text('Persona', style: theme.textTheme.titleSmall),
              const SizedBox(height: Spacing.xxs),
              Text(
                'Pick a preset or write your own instructions. They are sent '
                'with every message in this chat.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: Spacing.sm),
              Wrap(
                spacing: Spacing.xs,
                runSpacing: Spacing.xs,
                children: [
                  ChoiceChip(
                    label: const Text('None'),
                    selected: text.isEmpty,
                    onSelected: (_) => _apply(null),
                  ),
                  for (final persona in Persona.presets)
                    Tooltip(
                      message: persona.description,
                      child: ChoiceChip(
                        avatar: Icon(
                          ChatOptionsSheet.iconFor(persona),
                          size: 18,
                        ),
                        label: Text(persona.name),
                        selected: selected?.id == persona.id,
                        onSelected: (_) => _apply(persona),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Spacing.md),
              TextField(
                controller: _prompt,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Instructions',
                  hintText: 'e.g. Answer like a friendly Flutter expert.',
                  alignLabelWithHint: true,
                  counterText: '${text.length} / ${SetSystemPrompt.maxLength}',
                  errorText: tooLong ? 'Instructions are too long' : null,
                ),
              ),
              const SizedBox(height: Spacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: Spacing.xs),
                  FilledButton(
                    onPressed: tooLong ? null : _save,
                    child: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Model choice for one conversation: a list from the provider, or a text
/// field when the provider can't list its models.
class _ModelField extends ConsumerStatefulWidget {
  const _ModelField({
    required this.value,
    required this.defaultModel,
    required this.onChanged,
  });

  final String? value;
  final String defaultModel;
  final ValueChanged<String?> onChanged;

  @override
  ConsumerState<_ModelField> createState() => _ModelFieldState();
}

class _ModelFieldState extends ConsumerState<_ModelField> {
  /// Dropdown value standing for "use the default from settings".
  static const String _default = '';

  late final TextEditingController _custom = TextEditingController(
    text: widget.value ?? '',
  );

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final models = ref.watch(availableModelsProvider);
    return switch (models) {
      AsyncValue(:final value?) when value.isNotEmpty => LayoutBuilder(
        builder: (context, constraints) => DropdownMenu<String>(
          key: const ValueKey('chat-model-menu'),
          width: constraints.maxWidth,
          leadingIcon: const Icon(Icons.memory_rounded),
          initialSelection: widget.value ?? _default,
          enableFilter: true,
          requestFocusOnTap: true,
          menuHeight: 320,
          onSelected: (id) =>
              widget.onChanged(id == null || id == _default ? null : id),
          dropdownMenuEntries: [
            DropdownMenuEntry(
              value: _default,
              label: 'Default (${widget.defaultModel})',
            ),
            for (final id in {...value.map((m) => m.id), ?widget.value})
              DropdownMenuEntry(value: id, label: id),
          ],
        ),
      ),
      AsyncValue(isLoading: true) => const Row(
        children: [
          SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: Spacing.sm),
          Text('Loading models…'),
        ],
      ),
      AsyncValue(:final error) => TextField(
        controller: _custom,
        autocorrect: false,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          labelText: 'Model id',
          hintText: widget.defaultModel,
          helperText: error is Failure
              ? 'Couldn\'t list models (${error.title.toLowerCase()}). '
                    'Leave empty to use ${widget.defaultModel}.'
              : 'Leave empty to use ${widget.defaultModel}.',
          helperMaxLines: 2,
          prefixIcon: const Icon(Icons.memory_rounded),
        ),
      ),
    };
  }
}
