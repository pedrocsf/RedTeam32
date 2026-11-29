import 'package:app/domain/entities/console_entry.dart';
import 'package:app/presentation/theme/app_colors.dart';
import 'package:app/presentation/theme/app_spacing.dart';
import 'package:app/presentation/theme/app_typography.dart';
import 'package:flutter/material.dart';

class ConsoleLine extends StatelessWidget {
  final ConsoleEntry entry;

  const ConsoleLine({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final isUser = entry.origin == ConsoleOrigin.user;
    return Padding(
      padding: EdgeInsets.only(
        top: isUser ? AppSpacing.mediumGap : 2,
        bottom: 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: isUser
                ? _UserLine(text: entry.text)
                : SelectableText(entry.text, style: AppTypography.output),
          ),
          if (isUser) ...[
            const SizedBox(width: AppSpacing.smallGap),
            Text(_formatTime(entry.timestamp), style: AppTypography.timestamp),
          ],
        ],
      ),
    );
  }
}

class _UserLine extends StatelessWidget {
  final String text;

  const _UserLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: AppTypography.command,
        children: [
          const TextSpan(text: '> ', style: TextStyle(color: AppColors.accent)),
          TextSpan(text: text),
        ],
      ),
    );
  }
}

String _formatTime(DateTime time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  final second = time.second.toString().padLeft(2, '0');
  return '$hour:$minute:$second';
}
