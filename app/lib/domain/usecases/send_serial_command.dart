import 'package:app/domain/repositories/serial_repository.dart';

class SendSerialCommand {
  final SerialRepository _repository;

  const SendSerialCommand(this._repository);

  Future<void> call(String command) => _repository.send(command);
}
