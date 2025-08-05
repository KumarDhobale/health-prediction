import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_data_provider.dart';
import '../utils/theme.dart';
import '../widgets/health_status_card.dart';
import '../widgets/connection_status.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final healthProvider = Provider.of<HealthDataProvider>(context);
    final data = healthProvider.currentData;
    final hr = data?.heartRate ?? 0;
    final spo2 = data?.spo2 ?? 0;
    final hrStatus = healthProvider.getHeartRateStatus();
    final spo2Status = healthProvider.getSpO2Status();
    final hrColor = healthProvider.getHeartRateColor();
    final spo2Color = healthProvider.getSpO2Color();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Health Monitor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            const ConnectionStatus(),
            const SizedBox(height: 16),
            HealthStatusCard(
              title: 'Heart Rate',
              value: hr > 0 ? hr.toString() : '--',
              unit: 'BPM',
              status: hrStatus,
              statusColor: hrColor,
              progressValue: hr > 0 ? (hr.clamp(50, 120) - 50) / 70 : 0,
              message: hr > 0 
                ? 'Your heart rate is within the normal range.\nKeep up the good work!'
                : 'Waiting for data...',
            ),
            const SizedBox(height: 16),
            HealthStatusCard(
              title: 'SpO₂',
              value: spo2 > 0 ? spo2.toString() : '--',
              unit: '%',
              status: spo2Status,
              statusColor: spo2Color,
              progressValue: spo2 > 0 ? (spo2 - 85) / 15 : 0,
              message: spo2 > 0 
                ? 'Your oxygen saturation is excellent.\nKeep breathing deeply!'
                : 'Waiting for data...',
            ),
          ],
        ),
      ),
    );
  }
}