import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/ai_config.dart';
import '../../../../core/config/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../backup/presentation/backup_actions_ui.dart';
import '../../domain/entities/app_settings.dart';
import '../controllers/settings_controller.dart';
import '../widgets/api_key_field.dart';
import '../widgets/settings_section.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final GlobalKey<ApiKeyFieldState> _keyField = GlobalKey();
  late final TextEditingController _baseUrl;
  late final TextEditingController _customModel;
  String? _keyError;
  String? _urlError;
  bool _busy = false;

  SettingsController get _controller =>
      ref.read(settingsControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsControllerProvider);
    _baseUrl = TextEditingController(text: settings.baseUrl);
    _customModel = TextEditingController(text: settings.model);
  }

  @override
  void dispose() {
    _baseUrl.dispose();
    _customModel.dispose();
    super.dispose();
  }

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _run(
    Future<Result<Unit>> Function() action, {
    String? success,
    void Function(Failure)? onError,
  }) async {
    setState(() => _busy = true);
    final result = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok():
        if (success != null) _snack(success);
      case Err(:final failure):
        if (onError != null) {
          onError(failure);
        } else {
          _snack(failure.description);
        }
    }
  }

  Future<void> _saveKey(String key) async {
    setState(() => _keyError = null);
    await _run(
      () => _controller.saveApiKey(key),
      success: 'API key saved securely',
      onError: (f) => setState(() => _keyError = f.description),
    );
    if (_keyError == null) _keyField.currentState?.clear();
  }

  Future<void> _saveBaseUrl() async {
    setState(() => _urlError = null);
    await _run(
      () => _controller.setBaseUrl(_baseUrl.text),
      success: 'Endpoint saved',
      onError: (f) => setState(() => _urlError = f.description),
    );
  }

  Future<void> _clearData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_forever_rounded),
        title: const Text('Delete all chats?'),
        content: const Text(
          'This permanently removes every conversation stored on this '
          'device. Your settings and API key are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete all'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await _run(_controller.clearAllData, success: 'All chats deleted');
    }
  }

  Future<void> _withBusy(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportBackup() =>
      _withBusy(() => BackupActionsUi.exportBackup(context, ref));

  Future<void> _restoreBackup() =>
      _withBusy(() => BackupActionsUi.restoreBackup(context, ref));

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final compactSegments = MediaQuery.sizeOf(context).width < 480;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                Spacing.md,
                Spacing.md,
                Spacing.md,
                bottomInset + Spacing.xl,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Spacing.xs,
                    0,
                    Spacing.xs,
                    Spacing.lg,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Settings',
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                ),
                SettingsSection(
                  title: 'Appearance',
                  icon: Icons.palette_outlined,
                  children: [
                    SegmentedButton<AppThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: AppThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded),
                          label: Text('System'),
                        ),
                        ButtonSegment(
                          value: AppThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: AppThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (s) =>
                          _run(() => _controller.setThemeMode(s.first)),
                    ),
                  ],
                ),
                SettingsSection(
                  title: 'AI provider',
                  icon: Icons.auto_awesome_outlined,
                  description:
                      'Demo mode answers locally with sample responses. '
                      'Switch to a real provider to chat with a model.',
                  children: [
                    SegmentedButton<AiProviderKind>(
                      // Phones drop the icons so "OpenAI-compatible" stays
                      // on one line.
                      segments: [
                        ButtonSegment(
                          value: AiProviderKind.mock,
                          icon: compactSegments
                              ? null
                              : const Icon(Icons.science_outlined),
                          label: const Text('Demo'),
                        ),
                        ButtonSegment(
                          value: AiProviderKind.openAiCompatible,
                          icon: compactSegments
                              ? null
                              : const Icon(Icons.cloud_outlined),
                          label: const Text('OpenAI-compatible'),
                        ),
                      ],
                      selected: {settings.providerKind},
                      onSelectionChanged: (s) =>
                          _run(() => _controller.setProviderKind(s.first)),
                    ),
                    if (settings.providerKind ==
                        AiProviderKind.openAiCompatible) ...[
                      const SizedBox(height: Spacing.lg),
                      TextField(
                        controller: _baseUrl,
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        onSubmitted: (_) => _saveBaseUrl(),
                        decoration: InputDecoration(
                          labelText: 'Base URL',
                          helperText:
                              'e.g. https://api.openai.com/v1 or any '
                              'OpenAI-compatible server',
                          helperMaxLines: 2,
                          errorText: _urlError,
                          prefixIcon: const Icon(Icons.link_rounded),
                          suffixIcon: IconButton(
                            tooltip: 'Save base URL',
                            onPressed: _busy ? null : _saveBaseUrl,
                            icon: const Icon(Icons.check_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(height: Spacing.lg),
                      ApiKeyField(
                        key: _keyField,
                        hasSavedKey: settings.hasApiKey,
                        errorText: _keyError,
                        busy: _busy,
                        onSave: _saveKey,
                        onRemove: () => _run(
                          _controller.deleteApiKey,
                          success: 'API key removed',
                        ),
                      ),
                    ],
                    // Demo replies ignore the model, so the picker only
                    // appears for a real provider.
                    if (settings.providerKind ==
                        AiProviderKind.openAiCompatible) ...[
                      const SizedBox(height: Spacing.lg),
                      _ModelPicker(
                        current: settings.model,
                        customController: _customModel,
                        onSelected: (id) => _run(
                          () => _controller.setModel(id),
                          success: 'Model set to $id',
                        ),
                      ),
                    ],
                  ],
                ),
                SettingsSection(
                  title: 'Data',
                  icon: Icons.storage_rounded,
                  description:
                      'Conversations are stored only on this device. Back '
                      'them up to a file to move them or keep them safe. '
                      'Backups never include your API key.',
                  children: [
                    Wrap(
                      spacing: Spacing.sm,
                      runSpacing: Spacing.sm,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: _busy ? null : _exportBackup,
                          icon: const Icon(Icons.upload_file_rounded),
                          label: const Text('Export backup'),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: _busy ? null : _restoreBackup,
                          icon: const Icon(Icons.restore_rounded),
                          label: const Text('Restore from backup'),
                        ),
                      ],
                    ),
                    const SizedBox(height: Spacing.md),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _clearData,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                      icon: const Icon(Icons.delete_sweep_outlined),
                      label: const Text('Delete all chats'),
                    ),
                  ],
                ),
                const SettingsSection(
                  title: 'Privacy',
                  icon: Icons.shield_outlined,
                  children: [_PrivacyNotes()],
                ),
                Center(
                  child: Column(
                    children: [
                      const BrandMark(size: 36),
                      const SizedBox(height: Spacing.xs),
                      Text(
                        '${AppConstants.appName} ${AppConstants.appVersion}',
                        style: theme.textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModelPicker extends ConsumerWidget {
  const _ModelPicker({
    required this.current,
    required this.customController,
    required this.onSelected,
  });

  final String current;
  final TextEditingController customController;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final models = ref.watch(availableModelsProvider);
    return switch (models) {
      AsyncValue(:final value?) when value.isNotEmpty => LayoutBuilder(
        builder: (context, constraints) => DropdownMenu<String>(
          width: constraints.maxWidth,
          label: const Text('Model'),
          leadingIcon: const Icon(Icons.memory_rounded),
          initialSelection: current,
          enableFilter: true,
          requestFocusOnTap: true,
          menuHeight: 320,
          onSelected: (id) {
            if (id != null && id != current) onSelected(id);
          },
          dropdownMenuEntries: [
            for (final m in {...value.map((m) => m.id), current})
              DropdownMenuEntry(value: m, label: m),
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
      AsyncValue(:final error) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: customController,
            autocorrect: false,
            onSubmitted: onSelected,
            decoration: InputDecoration(
              labelText: 'Model',
              helperText: error is Failure
                  ? 'Couldn\'t list models (${error.title.toLowerCase()}). '
                        'Enter a model id manually.'
                  : 'Enter a model id, e.g. gpt-4o-mini',
              helperMaxLines: 2,
              prefixIcon: const Icon(Icons.memory_rounded),
              suffixIcon: IconButton(
                tooltip: 'Save model',
                onPressed: () => onSelected(customController.text),
                icon: const Icon(Icons.check_rounded),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => ref.invalidate(availableModelsProvider),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry loading models'),
            ),
          ),
        ],
      ),
    };
  }
}

class _PrivacyNotes extends StatelessWidget {
  const _PrivacyNotes();

  static const _points = [
    (
      Icons.lock_outline_rounded,
      'Your API key and endpoint are kept in the platform\'s secure storage '
          '(Keychain, Keystore, libsecret, DPAPI) and never logged.',
    ),
    (
      Icons.phone_android_rounded,
      'Chats are saved in a local database on this device only.',
    ),
    (
      Icons.send_rounded,
      'Messages are sent directly to the provider you configure — there is '
          'no Askwise server in between.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (icon, text) in _points)
        Padding(
          padding: const EdgeInsets.only(bottom: Spacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

/// Shared with onboarding.
class PrivacyNotes extends StatelessWidget {
  const PrivacyNotes({super.key});

  @override
  Widget build(BuildContext context) => const _PrivacyNotes();
}
