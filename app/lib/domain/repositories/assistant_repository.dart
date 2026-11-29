import 'package:app/domain/entities/assistant_question.dart';

abstract interface class AssistantRepository {
  Future<String> ask(AssistantQuestion question, {required String apiKey});

  void resetConversation();
}
