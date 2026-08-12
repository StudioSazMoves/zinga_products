import 'package:flutter/material.dart';
import '../../domain/models/warehouse_model.dart';
import '../../domain/models/warehouse_type_model.dart';
import '../../domain/models/warehouse_status_model.dart';
import '../../domain/models/warehouse_location_model.dart';

class WarehouseForm extends StatefulWidget {
  final WarehouseModel? warehouse;
  final Function(WarehouseModel) onSave;

  const WarehouseForm({super.key, this.warehouse, required this.onSave});

  @override
  State<WarehouseForm> createState() => _WarehouseFormState();
}

class _WarehouseFormState extends State<WarehouseForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _codeCtrl;
  late TextEditingController _cityCtrl;

  WarehouseType _selectedType = WarehouseType.mainWarehouse;
  WarehouseStatus _selectedStatus = WarehouseStatus.active;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.warehouse?.name ?? '');
    _codeCtrl = TextEditingController(text: widget.warehouse?.code ?? '');
    _cityCtrl = TextEditingController(text: widget.warehouse?.location.city ?? '');

    if (widget.warehouse != null) {
      _selectedType = widget.warehouse!.type;
      _selectedStatus = widget.warehouse!.status;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newWarehouse = WarehouseModel(
        id: widget.warehouse?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        code: _codeCtrl.text,
        name: _nameCtrl.text,
        type: _selectedType,
        status: _selectedStatus,
        location: WarehouseLocationModel(
          city: _cityCtrl.text,
          province: widget.warehouse?.location.province ?? '',
          district: widget.warehouse?.location.district ?? '',
          address: widget.warehouse?.location.address ?? '',
          postalCode: widget.warehouse?.location.postalCode ?? '',
        ),
        createdDate: widget.warehouse?.createdDate ?? DateTime.now(),
        updatedDate: DateTime.now(),
        createdBy: widget.warehouse?.createdBy ?? 'Admin',
        updatedBy: 'Admin',
      );
      widget.onSave(newWarehouse);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Warehouse Name', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _codeCtrl,
              decoration: const InputDecoration(labelText: 'Warehouse Code', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<WarehouseType>(
              // අලුත් ක්‍රමය: value වෙනුවට initialValue
              initialValue: _selectedType,
              decoration: const InputDecoration(labelText: 'Type', border: OutlineInputBorder()),
              items: WarehouseType.values.map((e) => DropdownMenuItem(value: e, child: Text(e.displayName))).toList(),
              onChanged: (v) => setState(() => _selectedType = v!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<WarehouseStatus>(
              // අලුත් ක්‍රමය: value වෙනුවට initialValue
              initialValue: _selectedStatus,
              decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
              items: WarehouseStatus.values.map((e) => DropdownMenuItem(value: e, child: Text(e.displayName))).toList(),
              onChanged: (v) => setState(() => _selectedStatus = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cityCtrl,
              decoration: const InputDecoration(labelText: 'City', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _submitForm,
                child: Text(widget.warehouse == null ? 'Create Warehouse' : 'Update Warehouse'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}