import 'dart:async';
import 'dart:io';

import 'package:app/data/prompts/assistant_prompts.dart';
import 'package:app/domain/entities/app_failure.dart';
import 'package:app/domain/entities/assistant_mode.dart';
import 'package:app/domain/entities/assistant_question.dart';
import 'package:app/domain/repositories/assistant_repository.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiAssistantRepository implements AssistantRepository {
  static const String _modelName = 'gemini-2.5-flash';
  static const double _temperature = 0.7;
  static const int _topK = 40;
  static const double _topP = 0.95;
  static const int _maxResponseChars = 500;
  static const int _maxShortChars = 300;
  static const int _maxCommandChars = 100;
  static const double _sentenceCutoffRatio = 0.7;
  static const String _ellipsis = '...';
  static const String _codeFence = '```';
  static const String _backtick = '`';

  String? _apiKey;
  String? _languageCode;
  ChatSession? _chat;

  @override
  Future<String> ask(
    AssistantQuestion question, {
    required String apiKey,
  }) async {
    try {
      final chat = _ensureChat(apiKey, question.languageCode);
      final prompt = AssistantPrompts.buildPrompt(question);
      final response = await chat.sendMessage(Content.text(prompt));
      final text = response.text?.trim() ?? '';
      if (text.isEmpty) {
        throw const AssistantApiFailure('');
      }
      if (question.mode == AssistantMode.commandOnly) {
        return _sanitizeCommand(text);
      }
      return _limitLength(text, _maxCharsFor(question.mode));
    } on GenerativeAIException catch (error) {
      throw _mapGenerativeError(error);
    } on SocketException {
      throw const NetworkFailure();
    } catch (error) {
      if (error is AppFailure) {
        rethrow;
      }
      if (_isNetworkError(error)) {
        throw const NetworkFailure();
      }
      throw UnexpectedFailure(error.toString());
    }
  }

  @override
  void resetConversation() {
    _chat = null;
    _apiKey = null;
    _languageCode = null;
  }

  ChatSession _ensureChat(String apiKey, String languageCode) {
    final chat = _chat;
    if (chat != null && _apiKey == apiKey && _languageCode == languageCode) {
      return chat;
    }
    _apiKey = apiKey;
    _languageCode = languageCode;
    final model = GenerativeModel(
      model: _modelName,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: _temperature,
        topK: _topK,
        topP: _topP,
      ),
      systemInstruction: Content.system(
        AssistantPrompts.systemPrompt(languageCode),
      ),
    );
    return _chat = model.startChat();
  }

  AppFailure _mapGenerativeError(GenerativeAIException error) {
    final message = error.message;
    if (_containsInvalidKey(message)) {
      return const InvalidApiKeyFailure();
    }
    if (_isNetworkMessage(message)) {
      return const NetworkFailure();
    }
    return AssistantApiFailure(message);
  }

  bool _containsInvalidKey(String message) {
    final lower = message.toLowerCase();
    return lower.contains('api key') || lower.contains('api_key');
  }

  bool _isNetworkError(Object error) {
    return _isNetworkMessage(error.toString());
  }

  bool _isNetworkMessage(String message) {
    return message.contains('Failed host lookup') ||
        message.contains('SocketException');
  }

  int _maxCharsFor(AssistantMode mode) {
    switch (mode) {
      case AssistantMode.explain:
        return _maxResponseChars;
      case AssistantMode.brief:
        return _maxShortChars;
      case AssistantMode.commandOnly:
        return _maxCommandChars;
    }
  }

  String _sanitizeCommand(String text) {
    final cleaned = text
        .replaceAll(_codeFence, '')
        .replaceAll(_backtick, '');
    for (final rawLine in cleaned.split('\n')) {
      final line = rawLine.trim();
      if (line.isNotEmpty) {
        return line;
      }
    }
    return cleaned.trim();
  }

  String _limitLength(String text, int maxChars) {
    if (text.length <= maxChars) {
      return text;
    }
    final truncated = text.substring(0, maxChars);
    final lastPeriod = truncated.lastIndexOf('.');
    final lastExclamation = truncated.lastIndexOf('!');
    final lastQuestion = truncated.lastIndexOf('?');
    var lastSentenceEnd = lastPeriod;
    if (lastExclamation > lastSentenceEnd) {
      lastSentenceEnd = lastExclamation;
    }
    if (lastQuestion > lastSentenceEnd) {
      lastSentenceEnd = lastQuestion;
    }
    if (lastSentenceEnd > maxChars * _sentenceCutoffRatio) {
      return truncated.substring(0, lastSentenceEnd + 1);
    }
    return '${truncated.trim()}$_ellipsis';
  }
}
