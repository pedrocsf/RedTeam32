import 'package:app/domain/entities/assistant_mode.dart';
import 'package:app/domain/entities/console_entry.dart';

class AssistantQuestion {
  final String text;
  final AssistantMode mode;
  final List<ConsoleEntry> recentEntries;
  final String languageCode;

  const AssistantQuestion({
    required this.text,
    required this.mode,
    required this.recentEntries,
    required this.languageCode,
  });
}
