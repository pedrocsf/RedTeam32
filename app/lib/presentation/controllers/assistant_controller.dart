import 'package:app/domain/entities/answer_report.dart';
import 'package:app/domain/entities/app_failure.dart';
import 'package:app/domain/entities/assistant_message.dart';
import 'package:app/domain/entities/assistant_mode.dart';
import 'package:app/domain/entities/assistant_question.dart';
import 'package:app/domain/entities/console_entry.dart';
import 'package:app/domain/entities/report_reason.dart';
import 'package:app/domain/usecases/ask_assistant.dart';
import 'package:app/domain/usecases/report_answer.dart';
import 'package:app/domain/usecases/reset_assistant_conversation.dart';
import 'package:flutter/foundation.dart';

class AssistantController extends ChangeNotifier {
  final AskAssistant _askAssistant;
  final ResetAssistantConversation _resetAssistantConversation;
  final ReportAnswer _reportAnswer;

  final List<AssistantMessage> _messages = [];
  final Set<AssistantMessage> _reportedMessages = {};
  AssistantMode _mode = AssistantMode.explain;
  bool _isWaiting = false;
  AppFailure? _failure;
  bool _disposed = false;

  AssistantController({
    required AskAssistant askAssistant,
    required ResetAssistantConversation resetAssistantConversation,
    required ReportAnswer reportAnswer,
  })  : _askAssistant = askAssistant,
        _resetAssistantConversation = resetAssistantConversation,
        _reportAnswer = reportAnswer;

  List<AssistantMessage> get messages =>
      List<AssistantMessage>.unmodifiable(_messages);

  AssistantMode get mode => _mode;

  bool get isWaiting => _isWaiting;

  AppFailure? get failure => _failure;

  bool isReported(AssistantMessage message) =>
      _reportedMessages.contains(message);

  void setMode(AssistantMode mode) {
    if (_mode == mode) {
      return;
    }
    _mode = mode;
    notifyListeners();
  }

  Future<void> ask(
    String text,
    List<ConsoleEntry> entries,
    String languageCode,
  ) async {
    final question = text.trim();
    if (question.isEmpty || _isWaiting) {
      return;
    }
    final mode = _mode;
    _messages.add(AssistantMessage(
      text: question,
      author: AssistantAuthor.user,
    ));
    _failure = null;
    _isWaiting = true;
    notifyListeners();
    try {
      final answer = await _askAssistant(AssistantQuestion(
        text: question,
        mode: mode,
        recentEntries: entries,
        languageCode: languageCode,
      ));
      _messages.add(AssistantMessage(
        text: answer,
        author: AssistantAuthor.assistant,
        isCommand: mode == AssistantMode.commandOnly,
      ));
    } on AppFailure catch (failure) {
      _failure = failure;
    } catch (error) {
      _failure = UnexpectedFailure(error.toString());
    } finally {
      _isWaiting = false;
      notifyListeners();
    }
  }

  Future<AppFailure?> report(
    AssistantMessage message,
    ReportReason reason,
  ) async {
    try {
      await _reportAnswer(AnswerReport(answer: message.text, reason: reason));
    } on AppFailure catch (failure) {
      return failure;
    } catch (error) {
      return UnexpectedFailure(error.toString());
    }
    _reportedMessages.add(message);
    notifyListeners();
    return null;
  }

  void clearFailure() {
    if (_failure == null) {
      return;
    }
    _failure = null;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (_disposed) {
      return;
    }
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _resetAssistantConversation();
    super.dispose();
  }
}
