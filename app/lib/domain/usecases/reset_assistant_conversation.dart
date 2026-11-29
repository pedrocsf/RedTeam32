import 'package:app/domain/repositories/assistant_repository.dart';

class ResetAssistantConversation {
  final AssistantRepository _repository;

  const ResetAssistantConversation(this._repository);

  void call() => _repository.resetConversation();
}
