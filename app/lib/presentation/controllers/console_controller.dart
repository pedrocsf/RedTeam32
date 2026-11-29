import 'dart:async';

import 'package:app/domain/entities/app_failure.dart';
import 'package:app/domain/entities/console_entry.dart';
import 'package:app/domain/usecases/disconnect_serial_device.dart';
import 'package:app/domain/usecases/send_serial_command.dart';
import 'package:app/domain/usecases/watch_serial_lines.dart';
import 'package:flutter/foundation.dart';

class ConsoleController extends ChangeNotifier {
  static const int _maxEntries = 1000;

  final SendSerialCommand _sendSerialCommand;
  final DisconnectSerialDevice _disconnectSerialDevice;
  final WatchSerialLines _watchSerialLines;

  final List<ConsoleEntry> _entries = [];
  StreamSubscription<String>? _linesSubscription;
  bool _isConnected = true;
  AppFailure? _connectionLostFailure;
  bool _disposed = false;

  ConsoleController({
    required SendSerialCommand sendSerialCommand,
    required DisconnectSerialDevice disconnectSerialDevice,
    required WatchSerialLines watchSerialLines,
  })  : _sendSerialCommand = sendSerialCommand,
        _disconnectSerialDevice = disconnectSerialDevice,
        _watchSerialLines = watchSerialLines;

  List<ConsoleEntry> get entries => List<ConsoleEntry>.unmodifiable(_entries);

  bool get isConnected => _isConnected;

  AppFailure? get connectionLostFailure => _connectionLostFailure;

  void start() {
    _linesSubscription ??= _watchSerialLines().listen(
      _onLine,
      onError: _onStreamError,
      onDone: _onStreamDone,
    );
  }

  Future<void> send(String text) async {
    final command = text.trim();
    if (command.isEmpty) {
      return;
    }
    _entries.add(ConsoleEntry(
      text: command,
      origin: ConsoleOrigin.user,
      timestamp: DateTime.now(),
    ));
    notifyListeners();
    try {
      await _sendSerialCommand(command);
    } on AppFailure catch (failure) {
      _markDisconnected(failure);
    } catch (_) {
      _markDisconnected(const SerialWriteFailure());
    }
  }

  Future<void> disconnect() async {
    await _linesSubscription?.cancel();
    _linesSubscription = null;
    await _disconnectSerialDevice();
    _isConnected = false;
    notifyListeners();
  }

  void _onLine(String line) {
    if (line.isEmpty) {
      return;
    }
    _entries.add(ConsoleEntry(
      text: line,
      origin: ConsoleOrigin.device,
      timestamp: DateTime.now(),
    ));
    if (_entries.length > _maxEntries) {
      _entries.removeRange(0, _entries.length - _maxEntries);
    }
    notifyListeners();
  }

  void _onStreamError(Object error) {
    _markDisconnected(
      error is AppFailure ? error : const SerialConnectionLostFailure(),
    );
  }

  void _onStreamDone() {
    if (_linesSubscription == null) {
      return;
    }
    _markDisconnected(const SerialConnectionLostFailure());
  }

  void _markDisconnected(AppFailure failure) {
    _isConnected = false;
    _connectionLostFailure = failure;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (_disposed) {
      return;
    }
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_linesSubscription?.cancel());
    super.dispose();
  }
}
