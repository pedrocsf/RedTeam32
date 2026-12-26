import 'package:app/domain/entities/app_failure.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/presentation/theme/app_colors.dart';
import 'package:app/presentation/theme/app_typography.dart';
import 'package:flutter/material.dart';

extension AppFailureLocalization on AppFailure {
  String localizedText(AppLocalizations localizations) {
    return switch (this) {
      SerialOpenFailure() => localizations.failureSerialOpen,
      SerialWriteFailure() => localizations.failureSerialWrite,
      SerialConnectionLostFailure() => localizations.failureConnectionLost,
      MissingApiKeyFailure() => localizations.failureMissingApiKey,
      InvalidApiKeyFailure() => localizations.failureInvalidApiKey,
      NetworkFailure() => localizations.failureNetwork,
      AssistantApiFailure(:final detail) =>
        localizations.failureAssistantApi(detail),
      ReportFailure() => localizations.failureReport,
      UnexpectedFailure(:final detail) =>
        localizations.failureUnexpected(detail),
    };
  }
}

class FailureText extends StatelessWidget {
  final AppFailure failure;

  const FailureText({super.key, required this.failure});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Text(
      failure.localizedText(localizations),
      style: AppTypography.meta.copyWith(color: AppColors.accent),
    );
  }
}
