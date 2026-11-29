import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:app/domain/entities/app_failure.dart';
import 'package:app/domain/entities/serial_device.dart';
import 'package:app/domain/repositories/serial_repository.dart';
import 'package:usb_serial/transaction.dart';
import 'package:usb_serial/usb_serial.dart';

class UsbSerialRepository implements SerialRepository {
  static const int _baudRate = 115200;
  static const int _dataBits = UsbPort.DATABITS_8;
  static const int _stopBits = UsbPort.STOPBITS_1;
  static const int _parity = UsbPort.PARITY_NONE;
  static const List<int> _terminator = [13, 10];

  UsbPort? _port;
  Transaction<String>? _transaction;
  StreamController<String>? _linesController;
  StreamSubscription<String>? _linesSubscription;
  StreamSubscription<UsbEvent>? _usbEventSubscription;
  int? _connectedDeviceId;

  @override
  Future<List<SerialDevice>> listDevices() async {
    final devices = await UsbSerial.listDevices();
    return devices
        .map(
          (device) => SerialDevice(
            id: device.deviceId.toString(),
            name: device.productName,
            manufacturer: device.manufacturerName,
          ),
        )
        .toList();
  }

  @override
  Future<void> connect(SerialDevice device) async {
    await disconnect();

    final usbDevice = await _findUsbDevice(device.id);
    if (usbDevice == null) {
      throw const SerialOpenFailure();
    }

    final port = await usbDevice.create();
    if (port == null) {
      throw const SerialOpenFailure();
    }

    try {
      final opened = await port.open();
      if (!opened) {
        throw const SerialOpenFailure();
      }

      await port.setDTR(true);
      await port.setRTS(true);
      await port.setPortParameters(
        _baudRate,
        _dataBits,
        _stopBits,
        _parity,
      );

      final inputStream = port.inputStream;
      if (inputStream == null) {
        throw const SerialOpenFailure();
      }

      _port = port;
      _connectedDeviceId = usbDevice.deviceId;
      _linesController = StreamController<String>.broadcast();
      _transaction = Transaction.stringTerminated(
        inputStream,
        Uint8List.fromList(_terminator),
      );
      _linesSubscription = _transaction!.stream.listen(
        (line) => _linesController?.add(line.trim()),
        onError: (Object error) {
          _linesController?.addError(const SerialConnectionLostFailure());
        },
        onDone: () {
          _linesController?.addError(const SerialConnectionLostFailure());
        },
      );
      _usbEventSubscription = UsbSerial.usbEventStream?.listen(_onUsbEvent);
    } catch (error) {
      await _closePort(port);
      _port = null;
      _connectedDeviceId = null;
      if (error is AppFailure) {
        rethrow;
      }
      throw const SerialOpenFailure();
    }
  }

  @override
  Future<void> disconnect() async {
    await _usbEventSubscription?.cancel();
    _usbEventSubscription = null;
    await _linesSubscription?.cancel();
    _linesSubscription = null;
    _transaction?.dispose();
    _transaction = null;
    await _linesController?.close();
    _linesController = null;
    _connectedDeviceId = null;
    final port = _port;
    _port = null;
    if (port != null) {
      await port.close();
    }
  }

  @override
  Future<void> send(String command) async {
    final port = _port;
    if (port == null) {
      throw const SerialWriteFailure();
    }
    try {
      await port.write(Uint8List.fromList(utf8.encode('$command\r\n')));
    } catch (_) {
      throw const SerialWriteFailure();
    }
  }

  @override
  Stream<String> watchLines() {
    final controller = _linesController;
    if (controller == null) {
      return const Stream<String>.empty();
    }
    return controller.stream;
  }

  void _onUsbEvent(UsbEvent event) {
    if (event.event != UsbEvent.ACTION_USB_DETACHED) {
      return;
    }
    final device = event.device;
    if (device == null) {
      return;
    }
    if (device.deviceId != _connectedDeviceId) {
      return;
    }
    _linesController?.addError(const SerialConnectionLostFailure());
  }

  Future<void> _closePort(UsbPort port) async {
    try {
      await port.close();
    } catch (error, stackTrace) {
      developer.log(
        'Failed to close the serial port',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<UsbDevice?> _findUsbDevice(String id) async {
    final devices = await UsbSerial.listDevices();
    for (final device in devices) {
      if (device.deviceId.toString() == id) {
        return device;
      }
    }
    return null;
  }
}
