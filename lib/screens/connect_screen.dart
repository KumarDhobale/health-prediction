import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bluetooth_provider.dart';
import '../utils/theme.dart';

class ConnectScreen extends StatelessWidget {
  const ConnectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BluetoothProvider>(
      builder: (context, bt, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Device Connection')),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bt.isConnected
                      ? 'Connected to: ${bt.connectedDeviceName}'
                      : 'Not connected',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: bt.isConnected
                            ? AppTheme.primaryGreen
                            : AppTheme.darkGrey,
                      ),
                ),
                const SizedBox(height: 16),
                if (!bt.isConnected) ...[
                  ElevatedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: Text(bt.isScanning ? 'Scanning...' : 'Scan for Devices'),
                    onPressed: bt.isScanning ? null : () => bt.startScan(),
                  ),
                  const SizedBox(height: 16),
                  if (bt.devices.isNotEmpty)
                    Expanded(
                      child: ListView.builder(
                        itemCount: bt.devices.length,
                        itemBuilder: (context, index) {
                          final device = bt.devices[index];
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.bluetooth),
                              title: Text(device.name ?? 'Unknown'),
                              subtitle: Text(device.address),
                              trailing: ElevatedButton(
                                child: const Text('Connect'),
                                onPressed: () => bt.connectToDevice(device),
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  else if (bt.isScanning)
                    const Center(child: CircularProgressIndicator()),
                  if (bt.lastError.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        bt.lastError,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                ] else ...[
                  ElevatedButton.icon(
                    icon: const Icon(Icons.link_off),
                    label: const Text('Disconnect'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () => bt.disconnect(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}