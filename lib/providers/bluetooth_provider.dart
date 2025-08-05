import 'package:flutter/foundation.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'dart:async';

class BluetoothProvider extends ChangeNotifier {
  BluetoothConnection? _connection;
  StreamSubscription<BluetoothDiscoveryResult>? _discoveryStreamSubscription;
  final List<BluetoothDevice> _devices = [];
  bool _isScanning = false;
  bool _isConnected = false;
  String _connectedDeviceName = '';
  String _lastError = '';

  // Getters
  BluetoothConnection? get connection => _connection;
  List<BluetoothDevice> get devices => _devices;
  bool get isScanning => _isScanning;
  bool get isConnected => _isConnected;
  String get connectedDeviceName => _connectedDeviceName;
  String get lastError => _lastError;

  // Check if Bluetooth is available
  Future<bool> isBluetoothAvailable() async {
    try {
      return await FlutterBluetoothSerial.instance.isAvailable ?? false;
    } catch (e) {
      _lastError = 'Bluetooth not available: $e';
      notifyListeners();
      return false;
    }
  }

  // Request Bluetooth permissions
  Future<bool> requestPermissions() async {
    try {
      return await FlutterBluetoothSerial.instance.requestEnable() ?? false;
    } catch (e) {
      _lastError = 'Permission denied: $e';
      notifyListeners();
      return false;
    }
  }

  // Start scanning for devices
  Future<void> startScan() async {
    if (_isScanning) return;

    _isScanning = true;
    _devices.clear();
    _lastError = '';
    notifyListeners();

    try {
      _discoveryStreamSubscription = FlutterBluetoothSerial.instance
          .startDiscovery()
          .listen(
            (result) {
              // Filter for ESP32 devices
              if (result.device.name?.contains('ESP32') == true ||
                  result.device.name?.contains('Health') == true) {
                if (!_devices.any(
                  (device) => device.address == result.device.address,
                )) {
                  _devices.add(result.device);
                  notifyListeners();
                }
              }
            },
            onError: (error) {
              _lastError = 'Scan error: $error';
              _isScanning = false;
              notifyListeners();
            },
          );

      // Stop scanning after 10 seconds
      Timer(const Duration(seconds: 10), () {
        stopScan();
      });
    } catch (e) {
      _lastError = 'Failed to start scan: $e';
      _isScanning = false;
      notifyListeners();
    }
  }

  // Stop scanning
  void stopScan() {
    _discoveryStreamSubscription?.cancel();
    _isScanning = false;
    notifyListeners();
  }

  // Connect to a device
  Future<bool> connectToDevice(BluetoothDevice device) async {
    try {
      _connection = await BluetoothConnection.toAddress(device.address);
      _isConnected = true;
      _connectedDeviceName = device.name ?? 'Unknown Device';
      _lastError = '';
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = 'Connection failed: $e';
      _isConnected = false;
      _connectedDeviceName = '';
      notifyListeners();
      return false;
    }
  }

  // Disconnect from device
  Future<void> disconnect() async {
    try {
      await _connection?.close();
      _connection = null;
      _isConnected = false;
      _connectedDeviceName = '';
      _lastError = '';
      notifyListeners();
    } catch (e) {
      _lastError = 'Disconnect error: $e';
      notifyListeners();
    }
  }

  // Send data to ESP32
  Future<bool> sendData(String data) async {
    if (!_isConnected || _connection == null) {
      _lastError = 'Not connected to device';
      notifyListeners();
      return false;
    }

    try {
      _connection!.output.add(Uint8List.fromList(data.codeUnits));
      await _connection!.output.allSent;
      return true;
    } catch (e) {
      _lastError = 'Send error: $e';
      notifyListeners();
      return false;
    }
  }

  // Listen for data from ESP32
  Stream<String>? get dataStream {
    if (_connection == null) return null;

    return _connection!.input?.map((data) {
      return String.fromCharCodes(data);
    });
  }

  // Get connected devices
  List<BluetoothDevice> getConnectedDevices() {
    return _devices.where((device) => device.isConnected).toList();
  }

  // Clear error
  void clearError() {
    _lastError = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _discoveryStreamSubscription?.cancel();
    _connection?.close();
    super.dispose();
  }
}
