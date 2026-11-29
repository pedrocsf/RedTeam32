import 'package:app/domain/entities/serial_device.dart';

abstract interface class SerialRepository {
  Future<List<SerialDevice>> listDevices();

  Future<void> connect(SerialDevice device);

  Future<void> disconnect();

  Future<void> send(String command);

  Stream<String> watchLines();
}
