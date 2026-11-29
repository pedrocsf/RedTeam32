import 'package:app/domain/entities/serial_device.dart';
import 'package:app/domain/repositories/serial_repository.dart';

class ConnectSerialDevice {
  final SerialRepository _repository;

  const ConnectSerialDevice(this._repository);

  Future<void> call(SerialDevice device) => _repository.connect(device);
}
