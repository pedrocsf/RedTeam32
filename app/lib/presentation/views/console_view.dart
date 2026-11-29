import 'dart:async';

import 'package:app/domain/entities/serial_device.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/presentation/controllers/assistant_controller.dart';
import 'package:app/presentation/controllers/console_controller.dart';
import 'package:app/presentation/controllers/settings_controller.dart';
import 'package:app/presentation/theme/app_colors.dart';
import 'package:app/presentation/theme/app_spacing.dart';
import 'package:app/presentation/theme/app_typography.dart';
import 'package:app/presentation/views/assistant_sheet.dart';
import 'package:app/presentation/widgets/console_line.dart';
import 'package:app/presentation/widgets/failure_text.dart';
import 'package:app/presentation/widgets/prompt_field.dart';
import 'package:flutter/material.dart';

class ConsoleView extends StatefulWidget {
  final ConsoleController consoleController;
  final AssistantController assistantController;
  final SettingsController settingsController;
  final SerialDevice device;

  const ConsoleView({
    super.key,
    required this.consoleController,
    required this.assistantController,
    required this.settingsController,
    required this.device,
  });

  @override
  State<ConsoleView> createState() => _ConsoleViewState();
}

class _ConsoleViewState extends State<ConsoleView> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    widget.consoleController.start();
  }

  Future<void> _leave() async {
    if (_leaving) {
      return;
    }
    _leaving = true;
    try {
      await widget.consoleController.disconnect();
    } catch (error, stackTrace) {
      FlutterError.reportError(FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'app',
        context: ErrorDescription('while disconnecting the serial device'),
      ));
    } finally {
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _send() async {
    final text = _inputController.text;
    if (text.trim().isEmpty) {
      return;
    }
    _inputController.clear();
    await widget.consoleController.send(text);
    _jumpToBottom();
  }

  void _jumpToBottom() {
    if (!_scrollController.hasClients) {
      return;
    }
    _scrollController.jumpTo(0);
  }

  Future<void> _openAssistant() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.sheetRadius),
        ),
      ),
      builder: (sheetContext) => AssistantSheet(
        assistantController: widget.assistantController,
        consoleController: widget.consoleController,
        settingsController: widget.settingsController,
        onUseCommand: (command) {
          _inputController.text = command;
        },
      ),
    );
  }

  @override
  void dispose() {
    widget.consoleController.dispose();
    widget.assistantController.dispose();
    _scrollController.dispose();
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          unawaited(_leave());
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              _Header(
                device: widget.device,
                consoleController: widget.consoleController,
                onBack: _leave,
                onAssistant: _openAssistant,
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: widget.consoleController,
                  builder: (context, _) {
                    final entries = widget.consoleController.entries;
                    if (entries.isEmpty) {
                      return _EmptyConsole(
                        onPick: (command) {
                          _inputController.text = command;
                        },
                      );
                    }
                    return ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutter,
                        vertical: AppSpacing.mediumGap,
                      ),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[entries.length - 1 - index];
                        return ConsoleLine(entry: entry);
                      },
                    );
                  },
                ),
              ),
              ListenableBuilder(
                listenable: widget.consoleController,
                builder: (context, _) {
                  final failure = widget.consoleController.connectionLostFailure;
                  final connected = widget.consoleController.isConnected;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      AppSpacing.smallGap,
                      AppSpacing.gutter,
                      AppSpacing.mediumGap,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (failure != null) ...[
                          Row(
                            children: [
                              Expanded(child: FailureText(failure: failure)),
                              TextButton(
                                onPressed: _leave,
                                child: Text(localizations.backToDevices),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.smallGap),
                        ],
                        PromptField(
                          controller: _inputController,
                          enabled: connected,
                          onSubmitted: (_) => _send(),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final SerialDevice device;
  final ConsoleController consoleController;
  final VoidCallback onBack;
  final VoidCallback onAssistant;

  const _Header({
    required this.device,
    required this.consoleController,
    required this.onBack,
    required this.onAssistant,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final name = (device.name == null || device.name!.trim().isEmpty)
        ? localizations.unknownDevice
        : device.name!;
    return Container(
      constraints: const BoxConstraints(minHeight: AppSpacing.headerHeight),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smallGap),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            tooltip: localizations.backToDevices,
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(width: AppSpacing.smallGap),
          Expanded(
            child: ListenableBuilder(
              listenable: consoleController,
              builder: (context, _) {
                final connected = consoleController.isConnected;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name,
                      style: AppTypography.labelStrong,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.titleGap),
                    Row(
                      children: [
                        Container(
                          width: AppSpacing.statusDotSize,
                          height: AppSpacing.statusDotSize,
                          decoration: BoxDecoration(
                            color: connected
                                ? AppColors.accent
                                : AppColors.outline,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.statusDotGap),
                        Text(
                          connected
                              ? localizations.connected
                              : localizations.disconnected,
                          style: AppTypography.status,
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          TextButton(
            onPressed: onAssistant,
            child: Text(localizations.assistant),
          ),
        ],
      ),
    );
  }
}

class _EmptyConsole extends StatelessWidget {
  final ValueChanged<String> onPick;

  const _EmptyConsole({required this.onPick});

  static const List<String> _suggestions = ['help', 'scanap', 'stopscan'];

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Align(
      alignment: Alignment.bottomLeft,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              localizations.consoleEmptyHint,
              style: AppTypography.bodyMuted,
            ),
            const SizedBox(height: AppSpacing.mediumGap),
            for (final command in _suggestions)
              InkWell(
                onTap: () => onPick(command),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSpacing.touchTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.smallGap,
                    ),
                    child: Row(
                      children: [
                        Text(
                          '> ',
                          style: AppTypography.mono.copyWith(
                            color: AppColors.accent,
                          ),
                        ),
                        Text(command, style: AppTypography.mono),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
