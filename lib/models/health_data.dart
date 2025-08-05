class HealthData {
  final DateTime timestamp;
  final int heartRate;
  final int spo2;
  final int irValue;
  final bool fingerDetected;
  final bool validHR;
  final bool validSpO2;

  HealthData({
    required this.timestamp,
    required this.heartRate,
    required this.spo2,
    required this.irValue,
    required this.fingerDetected,
    required this.validHR,
    required this.validSpO2,
  });

  factory HealthData.fromJson(Map<String, dynamic> json) {
    return HealthData(
      timestamp: DateTime.now(),
      heartRate: json['heartRate'] ?? 0,
      spo2: json['spo2'] ?? 0,
      irValue: json['irValue'] ?? 0,
      fingerDetected: json['fingerDetected'] ?? false,
      validHR: json['validHR'] ?? false,
      validSpO2: json['validSpO2'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'heartRate': heartRate,
      'spo2': spo2,
      'irValue': irValue,
      'fingerDetected': fingerDetected,
      'validHR': validHR,
      'validSpO2': validSpO2,
    };
  }

  HealthData copyWith({
    DateTime? timestamp,
    int? heartRate,
    int? spo2,
    int? irValue,
    bool? fingerDetected,
    bool? validHR,
    bool? validSpO2,
  }) {
    return HealthData(
      timestamp: timestamp ?? this.timestamp,
      heartRate: heartRate ?? this.heartRate,
      spo2: spo2 ?? this.spo2,
      irValue: irValue ?? this.irValue,
      fingerDetected: fingerDetected ?? this.fingerDetected,
      validHR: validHR ?? this.validHR,
      validSpO2: validSpO2 ?? this.validSpO2,
    );
  }
} 