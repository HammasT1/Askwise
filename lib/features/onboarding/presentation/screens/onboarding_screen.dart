import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/ai_config.dart';
import '../../../../core/config/app_constants.dart';
import '../../../../core/error/result.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/ambient_background.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/staggered_entrance.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../settings/presentation/widgets/api_key_field.dart';

/// First run: explains privacy and collects an API key, or enters demo mode.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final TextEditingController _baseUrl;
  String? _error;
  bool _busy = false;
  bool _showAdvanced = false;

  @override
  void initState() {
    super.initState();
    _baseUrl = TextEditingController(
      text: ref.read(settingsControllerProvider).baseUrl,
    );
  }

  @override
  void dispose() {
    _baseUrl.dispose();
    super.dispose();
  }

  SettingsController get _controller =>
      ref.read(settingsControllerProvider.notifier);

  Future<void> _connect(String key) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    var result = await _controller.saveApiKey(key);
    if (result.isOk && _showAdvanced) {
      result = await _controller.setBaseUrl(_baseUrl.text);
    }
    if (result.isOk) {
      result = await _controller.completeOnboarding(
        providerKind: AiProviderKind.openAiCompatible,
      );
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result case Err(:final failure)) _error = failure.description;
    });
  }

  Future<void> _demo() async {
    setState(() => _busy = true);
    final result = await _controller.completeOnboarding(
      providerKind: AiProviderKind.mock,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result case Err(:final failure)) _error = failure.description;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Spacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const StaggeredEntrance(
                      index: 0,
                      child: Center(child: BrandMark(size: 80)),
                    ),
                    const SizedBox(height: Spacing.lg),
                    StaggeredEntrance(
                      index: 1,
                      child: Text(
                        'Welcome to ${AppConstants.appName}',
                        style: theme.textTheme.headlineLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: Spacing.xs),
                    StaggeredEntrance(
                      index: 2,
                      child: Text(
                        AppConstants.appTagline,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: Spacing.xl),
                    StaggeredEntrance(
                      index: 3,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(Spacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Connect your AI provider',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: Spacing.md),
                              const PrivacyNotes(),
                              const SizedBox(height: Spacing.sm),
                              ApiKeyField(
                                errorText: _error,
                                busy: _busy,
                                saveLabel: 'Connect',
                                onSave: _connect,
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () => setState(
                                    () => _showAdvanced = !_showAdvanced,
                                  ),
                                  icon: Icon(
                                    _showAdvanced
                                        ? Icons.expand_less_rounded
                                        : Icons.expand_more_rounded,
                                  ),
                                  label: const Text('Custom endpoint'),
                                ),
                              ),
                              AnimatedSize(
                                duration: Durations2.medium,
                                curve: Curves2.emphasized,
                                child: _showAdvanced
                                    ? TextField(
                                        controller: _baseUrl,
                                        keyboardType: TextInputType.url,
                                        autocorrect: false,
                                        decoration: const InputDecoration(
                                          labelText: 'Base URL',
                                          prefixIcon: Icon(Icons.link_rounded),
                                        ),
                                      )
                                    : const SizedBox(width: double.infinity),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: Spacing.lg),
                    StaggeredEntrance(
                      index: 4,
                      child: GradientButton(
                        onPressed: _busy ? null : _demo,
                        icon: Icons.science_outlined,
                        label: 'Try demo mode (no key needed)',
                        expand: true,
                      ),
                    ),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      'You can change this any time in Settings.',
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
