import 'package:app/domain/repositories/serial_repository.dart';

class DisconnectSerialDevice {
  final SerialRepository _repository;

  const DisconnectSerialDevice(this._repository);

  Future<void> call() => _repository.disconnect();
}
