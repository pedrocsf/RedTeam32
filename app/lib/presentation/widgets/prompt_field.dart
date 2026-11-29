import 'package:app/l10n/app_localizations.dart';
import 'package:app/presentation/theme/app_colors.dart';
import 'package:app/presentation/theme/app_spacing.dart';
import 'package:app/presentation/theme/app_typography.dart';
import 'package:flutter/material.dart';

class PromptField extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final bool enabled;
  final bool mono;
  final String? hint;

  const PromptField({
    super.key,
    required this.controller,
    required this.onSubmitted,
    this.enabled = true,
    this.mono = true,
    this.hint,
  });

  @override
  State<PromptField> createState() => _PromptFieldState();
}

class _PromptFieldState extends State<PromptField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    if (!widget.enabled) {
      return;
    }
    final text = widget.controller.text;
    widget.onSubmitted(text);
    widget.controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return TextField(
      controller: widget.controller,
      focusNode: _focusNode,
      enabled: widget.enabled,
      autocorrect: !widget.mono,
      enableSuggestions: !widget.mono,
      style: widget.mono ? AppTypography.mono : AppTypography.body,
      textInputAction: TextInputAction.send,
      onEditingComplete: _submit,
      decoration: InputDecoration(
        hintText: widget.hint ?? localizations.typeCommand,
        prefixIcon: widget.mono ? const _PromptPrefix() : null,
        prefixIconConstraints: const BoxConstraints(),
        suffixIcon: Padding(
          padding: const EdgeInsets.all(AppSpacing.sendButtonInset),
          child: IconButton.filled(
            onPressed: widget.enabled ? _submit : null,
            tooltip: localizations.send,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.onAccent,
              disabledBackgroundColor: AppColors.raised,
              disabledForegroundColor: AppColors.textMuted,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.innerRadius),
              ),
            ),
            icon: const Icon(
              Icons.arrow_upward,
              size: AppSpacing.sendIconSize,
            ),
          ),
        ),
      ),
    );
  }
}

class _PromptPrefix extends StatelessWidget {
  const _PromptPrefix();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.mediumGap,
        right: AppSpacing.smallGap,
      ),
      child: Text(
        '>',
        style: AppTypography.mono.copyWith(color: AppColors.accent),
      ),
    );
  }
}
