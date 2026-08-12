// lib/features/production/presentation/widgets/machine_status_widget.dart

import 'package:flutter/material.dart';

/// Represents real-time equipment and machine operational status.
class MachineStatusWidget extends StatelessWidget {
  final String machineName;
  final String status; // Running, Idle, Maintenance, Stopped
  final String currentBatch;

  const MachineStatusWidget({
    super.key,
    required this.machineName,
    required this.status,
    required this.currentBatch,
  });

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'running':
        return Colors.green;
      case 'idle':
        return Colors.orange;
      case 'maintenance':
        return Colors.purple;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor();
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.1),
          child: Icon(Icons.settings_suggest, color: statusColor),
        ),
        title: Text(machineName, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Batch: ${currentBatch.isEmpty ? "None" : currentBatch}'),
        trailing: Chip(
          label: Text(
            status.toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
          ),
          backgroundColor: statusColor,
        ),
      ),
    );
  }
}