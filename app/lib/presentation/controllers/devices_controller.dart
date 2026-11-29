import 'dart:async';

import 'package:app/domain/entities/app_failure.dart';
import 'package:app/domain/entities/serial_device.dart';
import 'package:app/domain/usecases/connect_serial_device.dart';
import 'package:app/domain/usecases/list_serial_devices.dart';
import 'package:flutter/foundation.dart';

enum DevicesStatus {
  scanning,
  empty,
  ready,
  connecting,
  connectFailed,
  scanFailed,
}

class DevicesController extends ChangeNotifier {
  static const Duration defaultMinimumScanDuration = Duration(milliseconds: 700);

  final ListSerialDevices _listSerialDevices;
  final ConnectSerialDevice _connectSerialDevice;
  final Duration _minimumScanDuration;

  DevicesStatus _status = DevicesStatus.scanning;
  List<SerialDevice> _devices = const [];
  AppFailure? _failure;
  bool _disposed = false;

  DevicesController({
    required ListSerialDevices listSerialDevices,
    required ConnectSerialDevice connectSerialDevice,
    Duration minimumScanDuration = defaultMinimumScanDuration,
  })  : _listSerialDevices = listSerialDevices,
        _connectSerialDevice = connectSerialDevice,
        _minimumScanDuration = minimumScanDuration;

  DevicesStatus get status => _status;

  List<SerialDevice> get devices => _devices;

  AppFailure? get failure => _failure;

  Future<void> scan() async {
    _status = DevicesStatus.scanning;
    _failure = null;
    notifyListeners();
    final startedAt = DateTime.now();
    try {
      final devices = await _listSerialDevices();
      await _waitMinimumScanDuration(startedAt);
      _devices = devices;
      _status = devices.isEmpty ? DevicesStatus.empty : DevicesStatus.ready;
    } on AppFailure catch (failure) {
      await _waitMinimumScanDuration(startedAt);
      _failure = failure;
      _devices = const [];
      _status = DevicesStatus.scanFailed;
    } catch (error) {
      await _waitMinimumScanDuration(startedAt);
      _failure = UnexpectedFailure(error.toString());
      _devices = const [];
      _status = DevicesStatus.scanFailed;
    }
    notifyListeners();
  }

  Future<bool> connect(SerialDevice device) async {
    _status = DevicesStatus.connecting;
    _failure = null;
    notifyListeners();
    try {
      await _connectSerialDevice(device);
      _status = DevicesStatus.ready;
      notifyListeners();
      return true;
    } on AppFailure catch (failure) {
      _failure = failure;
      _status = DevicesStatus.connectFailed;
      notifyListeners();
      return false;
    } catch (error) {
      _failure = UnexpectedFailure(error.toString());
      _status = DevicesStatus.connectFailed;
      notifyListeners();
      return false;
    }
  }

  Future<void> _waitMinimumScanDuration(DateTime startedAt) async {
    final elapsed = DateTime.now().difference(startedAt);
    if (elapsed >= _minimumScanDuration) {
      return;
    }
    await Future<void>.delayed(_minimumScanDuration - elapsed);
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
    super.dispose();
  }
}
