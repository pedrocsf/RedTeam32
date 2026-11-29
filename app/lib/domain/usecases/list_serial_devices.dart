import 'package:app/domain/entities/serial_device.dart';
import 'package:app/domain/repositories/serial_repository.dart';

class ListSerialDevices {
  final SerialRepository _repository;

  const ListSerialDevices(this._repository);

  Future<List<SerialDevice>> call() => _repository.listDevices();
}
