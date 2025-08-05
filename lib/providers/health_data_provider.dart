import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import '../models/health_data.dart';

class HealthDataProvider extends ChangeNotifier {
  HealthData? _currentData;
  final List<HealthData> _historicalData = [];
  bool _isConnected = false;
  bool _isMonitoring = false;
  String _status = 'Disconnected';

  // Getters
  HealthData? get currentData => _currentData;
  List<HealthData> get historicalData => _historicalData;
  bool get isConnected => _isConnected;
  bool get isMonitoring => _isMonitoring;
  String get status => _status;

  // Update connection status
  void updateConnectionStatus(bool connected) {
    _isConnected = connected;
    _status = connected ? 'Connected' : 'Disconnected';
    notifyListeners();
  }

  // Update monitoring status
  void updateMonitoringStatus(bool monitoring) {
    _isMonitoring = monitoring;
    notifyListeners();
  }

  // Process incoming data from ESP32
  void processData(String jsonData) {
    try {
      final Map<String, dynamic> data = json.decode(jsonData);

      final healthData = HealthData(
        timestamp: DateTime.now(),
        heartRate: data['heartRate'] ?? 0,
        spo2: data['spo2'] ?? 0,
        irValue: data['irValue'] ?? 0,
        fingerDetected: data['fingerDetected'] ?? false,
        validHR: data['validHR'] ?? false,
        validSpO2: data['validSpO2'] ?? false,
      );

      _currentData = healthData;

      // Add to historical data (keep last 100 readings)
      _historicalData.add(healthData);
      if (_historicalData.length > 100) {
        _historicalData.removeAt(0);
      }

      _status = healthData.fingerDetected ? 'Monitoring' : 'Waiting for finger';
      notifyListeners();
    } catch (e) {
      debugPrint('Error processing data: $e');
    }
  }

  // Get heart rate status
  String getHeartRateStatus() {
    if (_currentData == null || _currentData!.heartRate == 0) {
      return 'No data';
    }

    final hr = _currentData!.heartRate;
    if (hr < 60) return 'Low';
    if (hr > 100) return 'High';
    return 'Normal';
  }

  // Get SpO2 status
  String getSpO2Status() {
    if (_currentData == null || _currentData!.spo2 == 0) {
      return 'No data';
    }

    final spo2 = _currentData!.spo2;
    if (spo2 < 90) return 'Low';
    if (spo2 < 95) return 'Fair';
    return 'Excellent';
  }

  // Get heart rate color
  Color getHeartRateColor() {
    final status = getHeartRateStatus();
    switch (status) {
      case 'Low':
        return Colors.blue;
      case 'High':
        return Colors.red;
      case 'Normal':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // Get SpO2 color
  Color getSpO2Color() {
    final status = getSpO2Status();
    switch (status) {
      case 'Low':
        return Colors.red;
      case 'Fair':
        return Colors.orange;
      case 'Excellent':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // Clear data
  void clearData() {
    _currentData = null;
    _historicalData.clear();
    _status = 'Disconnected';
    notifyListeners();
  }

  // Get recent data for charts
  List<HealthData> getRecentData(int count) {
    if (_historicalData.length <= count) {
      return _historicalData;
    }
    return _historicalData.sublist(_historicalData.length - count);
  }
}
