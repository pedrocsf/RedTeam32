import 'package:app/domain/entities/language_preference.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/presentation/controllers/settings_controller.dart';
import 'package:app/presentation/theme/app_colors.dart';
import 'package:app/presentation/theme/app_spacing.dart';
import 'package:app/presentation/theme/app_typography.dart';
import 'package:app/presentation/widgets/outlined_button.dart';
import 'package:app/presentation/widgets/primary_button.dart';
import 'package:app/presentation/widgets/section_label.dart';
import 'package:flutter/material.dart';

enum _SettingsConfirmation { none, apiKeySaved, apiKeyRemoved }

class SettingsView extends StatefulWidget {
  final SettingsController settingsController;

  const SettingsView({super.key, required this.settingsController});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  static const String _repositoryUrl = 'github.com/pedrocsf/RedTeam32';

  final TextEditingController _apiKeyController = TextEditingController();
  bool _obscure = true;
  _SettingsConfirmation _confirmation = _SettingsConfirmation.none;

  @override
  void initState() {
    super.initState();
    _apiKeyController.text = widget.settingsController.apiKey ?? '';
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = _apiKeyController.text;
    if (value.trim().isEmpty) {
      return;
    }
    await widget.settingsController.saveApiKey(value);
    if (!mounted) {
      return;
    }
    setState(() {
      _confirmation = _SettingsConfirmation.apiKeySaved;
    });
  }

  Future<void> _remove() async {
    await widget.settingsController.removeApiKey();
    if (!mounted) {
      return;
    }
    setState(() {
      _apiKeyController.clear();
      _confirmation = _SettingsConfirmation.apiKeyRemoved;
    });
  }

  String _confirmationText(AppLocalizations localizations) {
    switch (_confirmation) {
      case _SettingsConfirmation.none:
        return '';
      case _SettingsConfirmation.apiKeySaved:
        return localizations.apiKeySaved;
      case _SettingsConfirmation.apiKeyRemoved:
        return localizations.apiKeyRemoved;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final materialLocalizations = MaterialLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smallGap),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: materialLocalizations.backButtonTooltip,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: AppSpacing.smallGap),
                  Expanded(
                    child: Text(
                      localizations.settingsTitle,
                      style: AppTypography.sheetTitle,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: widget.settingsController,
                builder: (context, _) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.gutter),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SectionLabel(text: localizations.apiKeyLabel),
                        const SizedBox(height: AppSpacing.smallGap),
                        Text(
                          localizations.apiKeyHelper,
                          style: AppTypography.meta,
                        ),
                        const SizedBox(height: AppSpacing.mediumGap),
                        TextField(
                          controller: _apiKeyController,
                          obscureText: _obscure,
                          autocorrect: false,
                          enableSuggestions: false,
                          style: AppTypography.mono,
                          decoration: InputDecoration(
                            hintText: localizations.apiKeyHint,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscure = !_obscure;
                                });
                              },
                              tooltip: _obscure
                                  ? localizations.showApiKey
                                  : localizations.hideApiKey,
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.mediumGap),
                        PrimaryButton(
                          label: localizations.save,
                          onPressed: _save,
                        ),
                        if (widget.settingsController.hasApiKey) ...[
                          const SizedBox(height: AppSpacing.smallGap),
                          AppOutlinedButton(
                            label: localizations.remove,
                            onPressed: _remove,
                          ),
                        ],
                        if (_confirmation != _SettingsConfirmation.none) ...[
                          const SizedBox(height: AppSpacing.smallGap),
                          Text(
                            _confirmationText(localizations),
                            style: AppTypography.meta.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sectionGap),
                        SectionLabel(text: localizations.languageLabel),
                        const SizedBox(height: AppSpacing.smallGap),
                        const Divider(height: 1),
                        _LanguageRow(
                          label: localizations.languageSystem,
                          selected: widget.settingsController.language ==
                              LanguagePreference.system,
                          onTap: () => widget.settingsController
                              .saveLanguage(LanguagePreference.system),
                        ),
                        const Divider(height: 1),
                        _LanguageRow(
                          label: localizations.languagePortuguese,
                          selected: widget.settingsController.language ==
                              LanguagePreference.portuguese,
                          onTap: () => widget.settingsController
                              .saveLanguage(LanguagePreference.portuguese),
                        ),
                        const Divider(height: 1),
                        _LanguageRow(
                          label: localizations.languageEnglish,
                          selected: widget.settingsController.language ==
                              LanguagePreference.english,
                          onTap: () => widget.settingsController
                              .saveLanguage(LanguagePreference.english),
                        ),
                        const Divider(height: 1),
                        const SizedBox(height: AppSpacing.sectionGap),
                        SectionLabel(text: localizations.aboutLabel),
                        const SizedBox(height: AppSpacing.smallGap),
                        Text(
                          localizations.aboutText,
                          style: AppTypography.bodyMuted,
                        ),
                        const SizedBox(height: AppSpacing.mediumGap),
                        const Text(
                          _repositoryUrl,
                          style: AppTypography.mono,
                        ),
                        const SizedBox(height: AppSpacing.sectionGap),
                        SectionLabel(text: localizations.responsibleUseLabel),
                        const SizedBox(height: AppSpacing.smallGap),
                        Text(
                          localizations.responsibleUseText,
                          style: AppTypography.bodyMuted,
                        ),
                        const SizedBox(height: AppSpacing.largeGap),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.languageRowHeight,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.smallGap),
          child: Row(
            children: [
              Expanded(child: Text(label, style: AppTypography.label)),
              if (selected)
                const Icon(
                  Icons.check,
                  color: AppColors.accent,
                  size: AppSpacing.checkIconSize,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
