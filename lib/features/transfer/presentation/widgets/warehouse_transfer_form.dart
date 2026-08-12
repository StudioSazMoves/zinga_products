// lib/features/transfer/presentation/widgets/warehouse_transfer_form.dart

import 'package:flutter/material.dart';
import 'package:zinga_products/features/transfer/domain/validators/warehouse_transfer_validator.dart';

class WarehouseTransferForm extends StatefulWidget {
  final Function(Map<String, dynamic>) onSubmit;
  final Map<String, dynamic>? initialData;

  const WarehouseTransferForm({super.key, required this.onSubmit, this.initialData});

  @override
  State<WarehouseTransferForm> createState() => _WarehouseTransferFormState();
}

class _WarehouseTransferFormState extends State<WarehouseTransferForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _transferNumberController;
  late TextEditingController _remarksController;

  String _fromWarehouse = 'Main Central Hub';
  String _toWarehouse = 'Negombo Branch';
  final String _status = 'Pending';
  final DateTime _transferDate = DateTime.now();

  final List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    final data = widget.initialData;
    _transferNumberController = TextEditingController(text: data?['id'] ?? 'TRF-2026-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}');
    _remarksController = TextEditingController(text: data?['remarks'] ?? '');
    _fromWarehouse = data?['from'] ?? 'Main Central Hub';
    _toWarehouse = data?['to'] ?? 'Negombo Branch';
  }

  @override
  void dispose() {
    _transferNumberController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _items.add({
        'product': 'Herbal Extract 500ml',
        'batch': 'BATCH-2026-01',
        'expiry': '2027-08-04',
        'availableQty': 500.0,
        'transferQty': 50.0,
        'unit': 'Units',
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _transferNumberController,
            readOnly: true,
            decoration: const InputDecoration(labelText: 'Transfer Number', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _fromWarehouse,
                  decoration: const InputDecoration(labelText: 'From Warehouse', border: OutlineInputBorder()),
                  items: const ['Main Central Hub', 'Katana Warehouse', 'Negombo Branch', 'Colombo Outlet']
                      .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                      .toList(),
                  onChanged: (String? val) {
                    if (val != null) setState(() => _fromWarehouse = val);
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _toWarehouse,
                  decoration: const InputDecoration(labelText: 'To Warehouse', border: OutlineInputBorder()),
                  items: const ['Main Central Hub', 'Katana Warehouse', 'Negombo Branch', 'Colombo Outlet']
                      .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                      .toList(),
                  onChanged: (String? val) {
                    if (val != null) setState(() => _toWarehouse = val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _remarksController,
            decoration: const InputDecoration(labelText: 'Remarks', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Item Table', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              OutlinedButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Item'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(flex: 2, child: Text(item['product'], style: const TextStyle(fontWeight: FontWeight.bold))),
                      Expanded(child: Text('Avail: ${item['availableQty']}')),
                      Expanded(
                        child: TextFormField(
                          initialValue: item['transferQty'].toString(),
                          decoration: const InputDecoration(labelText: 'Qty', isDense: true),
                          keyboardType: TextInputType.number,
                          onChanged: (val) {
                            item['transferQty'] = double.tryParse(val) ?? 0.0;
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                        onPressed: () => setState(() => _items.removeAt(index)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                final warehouseError = WarehouseTransferValidator.validateWarehouses(_fromWarehouse, _toWarehouse);
                if (warehouseError != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(warehouseError), backgroundColor: Colors.red));
                  return;
                }
                for (var item in _items) {
                  final qtyError = WarehouseTransferValidator.validateQuantity(item['transferQty'], item['availableQty']);
                  if (qtyError != null) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(qtyError), backgroundColor: Colors.red));
                    return;
                  }
                }
                widget.onSubmit({
                  'id': _transferNumberController.text,
                  'date': _transferDate.toIso8601String().substring(0, 10),
                  'from': _fromWarehouse,
                  'to': _toWarehouse,
                  'creator': 'Admin User',
                  'remarks': _remarksController.text,
                  'status': _status,
                  'items': _items,
                });
              },
              child: const Text('Save Enterprise Transfer'),
            ),
          ),
        ],
      ),
    );
  }
}