import 'package:app/domain/entities/assistant_message.dart';
import 'package:app/domain/entities/assistant_mode.dart';
import 'package:app/domain/entities/console_entry.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/presentation/controllers/assistant_controller.dart';
import 'package:app/presentation/controllers/console_controller.dart';
import 'package:app/presentation/controllers/settings_controller.dart';
import 'package:app/presentation/theme/app_colors.dart';
import 'package:app/presentation/theme/app_spacing.dart';
import 'package:app/presentation/theme/app_typography.dart';
import 'package:app/presentation/views/report_dialog.dart';
import 'package:app/presentation/views/settings_view.dart';
import 'package:app/presentation/widgets/failure_text.dart';
import 'package:app/presentation/widgets/primary_button.dart';
import 'package:app/presentation/widgets/prompt_field.dart';
import 'package:flutter/material.dart';

class AssistantSheet extends StatefulWidget {
  final AssistantController assistantController;
  final ConsoleController consoleController;
  final SettingsController settingsController;
  final ValueChanged<String> onUseCommand;

  const AssistantSheet({
    super.key,
    required this.assistantController,
    required this.consoleController,
    required this.settingsController,
    required this.onUseCommand,
  });

  @override
  State<AssistantSheet> createState() => _AssistantSheetState();
}

class _AssistantSheetState extends State<AssistantSheet> {
  static const double _heightFraction = 0.88;

  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final text = _inputController.text;
    if (text.trim().isEmpty) {
      return;
    }
    _inputController.clear();
    final entries = List<ConsoleEntry>.of(widget.consoleController.entries);
    final languageCode = Localizations.localeOf(context).languageCode;
    await widget.assistantController.ask(text, entries, languageCode);
  }

  Future<void> _openSettings() async {
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (context) => SettingsView(
          settingsController: widget.settingsController,
        ),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openReport(AssistantMessage message) async {
    await showDialog<void>(
      context: context,
      builder: (context) => ReportDialog(
        onSubmit: (reason) => widget.assistantController.report(
          message,
          reason,
        ),
      ),
    );
  }

  void _useCommand(String command) {
    widget.onUseCommand(command);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final viewInsets = mediaQuery.viewInsets.bottom;
    final availableHeight =
        mediaQuery.size.height - viewInsets - topPadding;
    final sheetHeight = (mediaQuery.size.height * _heightFraction)
        .clamp(0.0, availableHeight);
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: SizedBox(
        height: sheetHeight,
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.smallGap),
            Container(
              width: AppSpacing.sheetHandleWidth,
              height: AppSpacing.sheetHandleHeight,
              decoration: BoxDecoration(
                color: AppColors.outline,
                borderRadius:
                    BorderRadius.circular(AppSpacing.sheetHandleRadius),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.mediumGap,
                AppSpacing.smallGap,
                AppSpacing.smallGap,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      localizations.assistantTitle,
                      style: AppTypography.sheetTitle,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: localizations.close,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            ListenableBuilder(
              listenable: Listenable.merge([
                widget.assistantController,
                widget.settingsController,
              ]),
              builder: (context, _) {
                if (!widget.settingsController.hasApiKey) {
                  return const SizedBox.shrink();
                }
                return _ModeTabs(
                  controller: widget.assistantController,
                  localizations: localizations,
                );
              },
            ),
            const Divider(height: 1),
            Expanded(
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  widget.assistantController,
                  widget.settingsController,
                ]),
                builder: (context, _) {
                  return _buildBody(localizations);
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.smallGap,
                  AppSpacing.gutter,
                  AppSpacing.mediumGap,
                ),
                child: ListenableBuilder(
                  listenable: Listenable.merge([
                    widget.assistantController,
                    widget.settingsController,
                  ]),
                  builder: (context, _) {
                    if (!widget.settingsController.hasApiKey) {
                      return const SizedBox.shrink();
                    }
                    final failure = widget.assistantController.failure;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (failure != null) ...[
                          FailureText(failure: failure),
                          const SizedBox(height: AppSpacing.smallGap),
                        ],
                        PromptField(
                          controller: _inputController,
                          mono: false,
                          hint: localizations.assistantFieldHint,
                          enabled: !widget.assistantController.isWaiting,
                          onSubmitted: (_) => _ask(),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(AppLocalizations localizations) {
    final controller = widget.assistantController;
    if (!widget.settingsController.hasApiKey) {
      return _NeedsApiKey(
        localizations: localizations,
        onOpenSettings: _openSettings,
      );
    }
    final messages = controller.messages;
    if (messages.isEmpty) {
      return Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          child: Text(
            localizations.assistantEmpty,
            style: AppTypography.bodyMuted,
          ),
        ),
      );
    }
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(AppSpacing.gutter),
      itemCount: messages.length + (controller.isWaiting ? 1 : 0),
      itemBuilder: (context, index) {
        if (controller.isWaiting && index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.mediumGap),
            child: Text(
              localizations.assistantThinking,
              style: AppTypography.bodyMuted,
            ),
          );
        }
        final message = messages[
            messages.length - 1 - (controller.isWaiting ? index - 1 : index)];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.mediumGap),
          child: _MessageView(
            message: message,
            localizations: localizations,
            reported: controller.isReported(message),
            onUseCommand: _useCommand,
            onReport: () => _openReport(message),
          ),
        );
      },
    );
  }
}

class _ModeTabs extends StatelessWidget {
  final AssistantController controller;
  final AppLocalizations localizations;

  const _ModeTabs({
    required this.controller,
    required this.localizations,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Row(
          children: [
            _tab(AssistantMode.explain, localizations.modeExplain),
            _tab(AssistantMode.brief, localizations.modeBrief),
            _tab(AssistantMode.commandOnly, localizations.modeCommandOnly),
          ],
        );
      },
    );
  }

  Widget _tab(AssistantMode mode, String label) {
    final selected = controller.mode == mode;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: () => controller.setMode(mode),
          child: Container(
            height: AppSpacing.touchTarget,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: selected ? AppColors.accent : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: AppTypography.label.copyWith(
                color: selected ? AppColors.text : AppColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  final AssistantMessage message;
  final AppLocalizations localizations;
  final bool reported;
  final ValueChanged<String> onUseCommand;
  final VoidCallback onReport;

  const _MessageView({
    required this.message,
    required this.localizations,
    required this.reported,
    required this.onUseCommand,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    if (message.author == AssistantAuthor.user) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * _messageWidthFraction,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.mediumGap,
            vertical: AppSpacing.smallGap,
          ),
          decoration: BoxDecoration(
            color: AppColors.raised,
            borderRadius: BorderRadius.circular(AppSpacing.radius),
          ),
          child: Text(message.text, style: AppTypography.body),
        ),
      );
    }
    if (message.isCommand) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.mediumGap),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.outline),
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                style: AppTypography.mono,
                children: [
                  const TextSpan(
                    text: '> ',
                    style: TextStyle(color: AppColors.accent),
                  ),
                  TextSpan(text: message.text),
                ],
              ),
            ),
            Row(
              children: [
                _ReportAction(
                  localizations: localizations,
                  reported: reported,
                  onReport: onReport,
                ),
                const SizedBox(width: AppSpacing.smallGap),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => onUseCommand(message.text),
                      child: Text(localizations.useCommand),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(message.text, style: AppTypography.body),
        _ReportAction(
          localizations: localizations,
          reported: reported,
          onReport: onReport,
        ),
      ],
    );
  }
}

class _ReportAction extends StatelessWidget {
  final AppLocalizations localizations;
  final bool reported;
  final VoidCallback onReport;

  const _ReportAction({
    required this.localizations,
    required this.reported,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    if (reported) {
      return Text(localizations.reportSent, style: AppTypography.status);
    }
    return IconButton(
      onPressed: onReport,
      tooltip: localizations.reportTitle,
      color: AppColors.textMuted,
      icon: const Icon(
        Icons.flag_outlined,
        size: AppSpacing.reportIconSize,
      ),
    );
  }
}

const double _messageWidthFraction = 0.75;

class _NeedsApiKey extends StatelessWidget {
  final AppLocalizations localizations;
  final VoidCallback onOpenSettings;

  const _NeedsApiKey({
    required this.localizations,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            localizations.assistantNeedsApiKey,
            style: AppTypography.bodyMuted,
          ),
          const SizedBox(height: AppSpacing.mediumGap),
          PrimaryButton(
            label: localizations.openSettings,
            onPressed: onOpenSettings,
          ),
        ],
      ),
    );
  }
}
