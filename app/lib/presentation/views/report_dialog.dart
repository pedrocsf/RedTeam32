import 'package:app/domain/entities/app_failure.dart';
import 'package:app/domain/entities/report_reason.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/presentation/theme/app_colors.dart';
import 'package:app/presentation/theme/app_spacing.dart';
import 'package:app/presentation/theme/app_typography.dart';
import 'package:app/presentation/widgets/failure_text.dart';
import 'package:flutter/material.dart';

class ReportDialog extends StatefulWidget {
  final Future<AppFailure?> Function(ReportReason reason) onSubmit;

  const ReportDialog({super.key, required this.onSubmit});

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  ReportReason? _reason;
  AppFailure? _failure;
  bool _isSending = false;

  Future<void> _submit() async {
    final reason = _reason;
    if (reason == null || _isSending) {
      return;
    }
    setState(() {
      _isSending = true;
      _failure = null;
    });
    final failure = await widget.onSubmit(reason);
    if (!mounted) {
      return;
    }
    if (failure == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isSending = false;
      _failure = failure;
    });
  }

  String _label(ReportReason reason, AppLocalizations localizations) {
    return switch (reason) {
      ReportReason.offensive => localizations.reportReasonOffensive,
      ReportReason.dangerous => localizations.reportReasonDangerous,
      ReportReason.incorrect => localizations.reportReasonIncorrect,
      ReportReason.other => localizations.reportReasonOther,
    };
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final failure = _failure;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      scrollable: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.sheetRadius),
      ),
      title: Text(localizations.reportTitle, style: AppTypography.sheetTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(localizations.reportHelper, style: AppTypography.meta),
          const SizedBox(height: AppSpacing.mediumGap),
          for (final reason in ReportReason.values)
            _ReasonRow(
              label: _label(reason, localizations),
              selected: _reason == reason,
              onTap: _isSending
                  ? null
                  : () {
                      setState(() {
                        _reason = reason;
                      });
                    },
            ),
          if (failure != null) ...[
            const SizedBox(height: AppSpacing.smallGap),
            FailureText(failure: failure),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: AppColors.text),
          child: Text(localizations.cancel),
        ),
        TextButton(
          onPressed: _reason == null || _isSending ? null : _submit,
          child: Text(localizations.reportSubmit),
        ),
      ],
    );
  }
}

class _ReasonRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _ReasonRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.touchTarget),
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
