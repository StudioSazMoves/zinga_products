// lib/features/transfer/presentation/widgets/warehouse_transfer_dialog.dart

import 'package:flutter/material.dart';

class WarehouseTransferDialog {
  static Future<void> show({
    required BuildContext context,
    required String title,
    required Widget content,
    required VoidCallback onSubmit,
  }) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          content: SizedBox(
            width: 600,
            child: SingleChildScrollView(child: content),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                onSubmit();
                Navigator.of(context).pop();
              },
              child: const Text('Save Transfer'),
            ),
          ],
        );
      },
    );
  }
}