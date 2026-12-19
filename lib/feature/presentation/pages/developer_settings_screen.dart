import 'package:dev_republic_interview_task/core/di/di.dart';
import 'package:dev_republic_interview_task/core/network/mock_order_server.dart';
import 'package:flutter/material.dart';

class DeveloperSettingsScreen extends StatefulWidget {
  const DeveloperSettingsScreen({super.key});

  @override
  State<DeveloperSettingsScreen> createState() =>
      _DeveloperSettingsScreenState();
}

class _DeveloperSettingsScreenState extends State<DeveloperSettingsScreen> {
  final MockOrderServer _server = sl<MockOrderServer>();

  @override
  Widget build(BuildContext context) {
    final config = _server.config;
    final storedOrders = _server.storedOrders;
    final serverDate = _server.serverCurrentDate;
    final formattedServerDate =
        '${serverDate.year}-${serverDate.month.toString().padLeft(2, '0')}-${serverDate.day.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Developer Settings (Mock Server)'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<MockResponseScenario>(
            initialValue: config.scenario,
            decoration: const InputDecoration(
              labelText: 'Response Scenario',
              border: OutlineInputBorder(),
            ),
            items: MockResponseScenario.values.map((scenario) {
              return DropdownMenuItem<MockResponseScenario>(
                value: scenario,
                child: Text(scenario.label),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  config.scenario = value;
                });
              }
            },
          ),
          if (config.scenario == MockResponseScenario.randomFailure) ...[
            const SizedBox(height: 16),
            Text(
              'Random Failure Rate: ${(config.randomFailureRate * 100).round()}%',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Slider(
              value: config.randomFailureRate,
              min: 0,
              max: 1,
              divisions: 10,
              label: '${(config.randomFailureRate * 100).round()}%',
              onChanged: (value) {
                setState(() {
                  config.randomFailureRate = value;
                });
              },
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Latency Range: ${config.minLatencyMs}ms – ${config.maxLatencyMs}ms',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          RangeSlider(
            values: RangeValues(
              config.minLatencyMs.toDouble(),
              config.maxLatencyMs.toDouble(),
            ),
            min: 0,
            max: 3000,
            divisions: 30,
            labels: RangeLabels(
              '${config.minLatencyMs}ms',
              '${config.maxLatencyMs}ms',
            ),
            onChanged: (values) {
              setState(() {
                config.minLatencyMs = values.start.round();
                config.maxLatencyMs = values.end.round();
              });
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Server Date Offset: ${config.serverDateOffsetDays} day(s)  (Server Date: $formattedServerDate)',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Slider(
            value: config.serverDateOffsetDays.toDouble(),
            min: -45,
            max: 45,
            divisions: 90,
            label: '${config.serverDateOffsetDays}d',
            onChanged: (value) {
              setState(() {
                config.serverDateOffsetDays = value.round();
              });
            },
          ),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('Reset (0d)'),
                onPressed: () {
                  setState(() {
                    config.serverDateOffsetDays = 0;
                  });
                },
              ),
              ActionChip(
                label: const Text('+31 days'),
                onPressed: () {
                  setState(() {
                    config.serverDateOffsetDays = 31;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Simulate Offline'),
            subtitle: const Text('Requests fail before reaching the mock server'),
            value: config.simulateOffline,
            onChanged: (value) {
              setState(() {
                config.simulateOffline = value;
              });
            },
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mock Server Store (${storedOrders.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextButton.icon(
                onPressed: storedOrders.isEmpty
                    ? null
                    : () {
                        setState(() {
                          _server.clearStoredOrders();
                        });
                      },
                icon: const Icon(Icons.delete_sweep_outlined),
                label: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (storedOrders.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: Text('No orders stored on mock server')),
            )
          else
            ...storedOrders.map((entry) {
              final total = (entry.order.totalCents / 100).toStringAsFixed(2);
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    '${entry.serverOrderNumber} • ${entry.order.customerName}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'ID: ${entry.order.clientOrderId}\nDate: ${entry.order.orderDate} • Items: ${entry.order.items.length}',
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    '₹$total',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
