// lib/features/suppliers/presentation/widgets/supplier_form.dart

import 'package:flutter/material.dart';
import '../../domain/models/supplier_model.dart';
import '../../domain/models/supplier_status.dart';
import '../../domain/models/supplier_constants.dart';
import '../../domain/models/supplier_contact_model.dart';
import '../../domain/models/supplier_address_model.dart';

class SupplierForm extends StatefulWidget {
  final SupplierModel? initialSupplier;
  final Function(SupplierModel) onSubmit;

  const SupplierForm({super.key, this.initialSupplier, required this.onSubmit});

  @override
  State<SupplierForm> createState() => _SupplierFormState();
}

class _SupplierFormState extends State<SupplierForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _companyController;
  late TextEditingController _codeController;
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _creditLimitController;

  SupplierStatus _selectedStatus = SupplierStatus.active;
  String _selectedType = SupplierConstants.typeLocal;

  @override
  void initState() {
    super.initState();
    _companyController = TextEditingController(text: widget.initialSupplier?.companyName ?? '');
    _codeController = TextEditingController(text: widget.initialSupplier?.supplierCode ?? '');
    _nameController = TextEditingController(text: widget.initialSupplier?.contactInfo.contactPerson ?? '');
    _phoneController = TextEditingController(text: widget.initialSupplier?.contactInfo.primaryPhone ?? '');
    _emailController = TextEditingController(text: widget.initialSupplier?.contactInfo.email ?? '');
    _creditLimitController = TextEditingController(text: widget.initialSupplier?.creditLimit.toString() ?? '0.0');

    _selectedStatus = widget.initialSupplier?.status ?? SupplierStatus.active;
    _selectedType = widget.initialSupplier?.supplierType ?? SupplierConstants.typeLocal;
  }

  @override
  void dispose() {
    _companyController.dispose();
    _codeController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _creditLimitController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final contactInfo = SupplierContactModel(
        contactPerson: _nameController.text.trim(),
        designation: 'Manager',
        email: _emailController.text.trim(),
        primaryPhone: _phoneController.text.trim(),
      );

      const addressInfo = SupplierAddressModel(
        address: 'HQ', city: 'Colombo', district: 'Colombo', province: 'Western', country: 'Sri Lanka', postalCode: '00100',
      );

      final supplier = widget.initialSupplier?.copyWith(
        companyName: _companyController.text.trim(),
        supplierCode: _codeController.text.trim(),
        supplierType: _selectedType,
        contactInfo: contactInfo,
        addressInfo: addressInfo,
        creditLimit: double.tryParse(_creditLimitController.text) ?? 0.0,
        status: _selectedStatus,
        updatedBy: 'AdminUser',
        updatedDate: DateTime.now(),
      ) ??
          SupplierModel(
            supplierId: 'SUP_${DateTime.now().millisecondsSinceEpoch}',
            supplierCode: _codeController.text.trim(),
            companyName: _companyController.text.trim(),
            supplierName: _nameController.text.trim(),
            supplierType: _selectedType,
            contactInfo: contactInfo,
            addressInfo: addressInfo,
            creditLimit: double.tryParse(_creditLimitController.text) ?? 0.0,
            status: _selectedStatus,
            createdBy: 'AdminUser',
            createdDate: DateTime.now(),
          );
      widget.onSubmit(supplier);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.initialSupplier == null ? 'Add New Supplier' : 'Edit Supplier',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _codeController,
                      decoration: const InputDecoration(labelText: 'Supplier Code', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _companyController,
                      decoration: const InputDecoration(labelText: 'Company Name', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Contact Person', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(labelText: 'Primary Phone', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedType,
                      decoration: const InputDecoration(labelText: 'Supplier Type', border: OutlineInputBorder()),
                      items: [
                        SupplierConstants.typeRawMaterial,
                        SupplierConstants.typePackaging,
                        SupplierConstants.typeEquipment,
                        SupplierConstants.typeLocal,
                        SupplierConstants.typeInternational
                      ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) => setState(() => _selectedType = v!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<SupplierStatus>(
                      initialValue: _selectedStatus,
                      decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                      items: SupplierStatus.values
                          .map((s) => DropdownMenuItem(value: s, child: Text(s.name.toUpperCase())))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedStatus = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _submit,
                  child: const Text('Save Supplier', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}