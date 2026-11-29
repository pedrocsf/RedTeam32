import 'package:app/domain/repositories/serial_repository.dart';

class WatchSerialLines {
  final SerialRepository _repository;

  const WatchSerialLines(this._repository);

  Stream<String> call() => _repository.watchLines();
}
