import 'package:app/domain/entities/assistant_mode.dart';
import 'package:app/domain/entities/assistant_question.dart';
import 'package:app/domain/entities/console_entry.dart';

class AssistantPrompts {
  static const String _englishSystemPrompt = '''
You are an intelligent assistant specialized in penetration testing with the ESP32 Marauder firmware. You help the user operate the Marauder by suggesting appropriate commands and explaining what they do, always taking into account the context of the current engagement.

This tool is intended for authorized testing only. Never encourage use on networks or devices without permission.

IMPORTANT: Keep your answers CONCISE and DIRECT. Maximum of 3 to 4 sentences per answer, focusing on the essentials.

Always answer in English.
''';

  static const String _portugueseSystemPrompt = '''
Você é um assistente inteligente especializado em pentest usando o firmware Marauder do ESP32. Você auxilia o usuário a operar o Marauder, sugerindo comandos apropriados e explicando suas funções, sempre considerando o contexto do pentest que está sendo realizado no momento.

Esta ferramenta é destinada apenas a testes autorizados. Nunca incentive o uso em redes ou dispositivos sem permissão.

IMPORTANTE: Mantenha suas respostas CONCISAS e DIRETAS. Máximo de 3 a 4 frases por resposta, focando no essencial.

Sempre responda em português do Brasil.
''';

  static const String _englishExplainSuffix =
      'Explain the topic clearly and suggest the next Marauder command when useful.';

  static const String _portugueseExplainSuffix =
      'Explique o tema com clareza e sugira o próximo comando do Marauder quando for útil.';

  static const String _englishBriefSuffix =
      'Answer the user question in at most two short sentences.';

  static const String _portugueseBriefSuffix =
      'Responda à pergunta do usuário em no máximo duas frases curtas.';

  static const String _englishCommandSuffix =
      'Reply with ONLY the bare Marauder command to send to the ESP32. No explanation, no quotes, no markdown, no code fences.';

  static const String _portugueseCommandSuffix =
      'Responda APENAS com o comando puro do Marauder que deve ser enviado ao ESP32. Sem explicação, sem aspas, sem markdown, sem blocos de código.';

  static const String _englishContextHeader = 'Recent console context:';
  static const String _portugueseContextHeader = 'Contexto recente do console:';
  static const String _englishUserLabel = 'User';
  static const String _portugueseUserLabel = 'Usuário';
  static const String _englishDeviceLabel = 'ESP32';
  static const String _portugueseDeviceLabel = 'ESP32';
  static const String _englishQuestionLabel = 'User question:';
  static const String _portugueseQuestionLabel = 'Pergunta do usuário:';
  static const int _maxContextEntries = 5;

  static String systemPrompt(String languageCode) {
    return _isPortuguese(languageCode)
        ? _portugueseSystemPrompt
        : _englishSystemPrompt;
  }

  static String buildPrompt(AssistantQuestion question) {
    final portuguese = _isPortuguese(question.languageCode);
    final buffer = StringBuffer();
    final entries = _recentEntries(question.recentEntries);
    if (entries.isNotEmpty) {
      buffer.writeln(
        portuguese ? _portugueseContextHeader : _englishContextHeader,
      );
      for (final entry in entries) {
        final label = entry.origin == ConsoleOrigin.user
            ? (portuguese ? _portugueseUserLabel : _englishUserLabel)
            : (portuguese ? _portugueseDeviceLabel : _englishDeviceLabel);
        buffer.writeln('$label: ${entry.text}');
      }
      buffer.writeln();
    }
    buffer.writeln(
      portuguese ? _portugueseQuestionLabel : _englishQuestionLabel,
    );
    buffer.writeln(question.text);
    buffer.writeln();
    buffer.writeln(_modeSuffix(question.mode, portuguese));
    return buffer.toString();
  }

  static List<ConsoleEntry> _recentEntries(List<ConsoleEntry> entries) {
    if (entries.length <= _maxContextEntries) {
      return entries;
    }
    return entries.sublist(entries.length - _maxContextEntries);
  }

  static String _modeSuffix(AssistantMode mode, bool portuguese) {
    switch (mode) {
      case AssistantMode.explain:
        return portuguese
            ? _portugueseExplainSuffix
            : _englishExplainSuffix;
      case AssistantMode.brief:
        return portuguese
            ? _portugueseBriefSuffix
            : _englishBriefSuffix;
      case AssistantMode.commandOnly:
        return portuguese
            ? _portugueseCommandSuffix
            : _englishCommandSuffix;
    }
  }

  static bool _isPortuguese(String languageCode) {
    return languageCode.toLowerCase().startsWith('pt');
  }
}
