// lib/features/customers/presentation/widgets/customer_form.dart

import 'package:flutter/material.dart';
import '../../domain/models/customer_model.dart';
import '../../domain/models/customer_status.dart';
import '../../domain/models/customer_constants.dart';
import '../../domain/models/customer_contact_model.dart';

class CustomerForm extends StatefulWidget {
  final CustomerModel? initialCustomer;
  final Function(CustomerModel) onSubmit;

  const CustomerForm({super.key, this.initialCustomer, required this.onSubmit});

  @override
  State<CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends State<CustomerForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _codeController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _creditLimitController;

  CustomerStatus _selectedStatus = CustomerStatus.pending;
  String _selectedType = CustomerConstants.typeRetail;
  String _selectedGroup = CustomerConstants.groupGeneral;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialCustomer?.fullName ?? '');
    _codeController = TextEditingController(text: widget.initialCustomer?.customerCode ?? '');
    _phoneController = TextEditingController(text: widget.initialCustomer?.contactInfo.primaryPhone ?? '');
    _emailController = TextEditingController(text: widget.initialCustomer?.contactInfo.email ?? '');
    _creditLimitController = TextEditingController(text: widget.initialCustomer?.creditLimit.toString() ?? '0.0');

    _selectedStatus = widget.initialCustomer?.status ?? CustomerStatus.pending;
    _selectedType = widget.initialCustomer?.customerType ?? CustomerConstants.typeRetail;
    _selectedGroup = widget.initialCustomer?.customerGroup ?? CustomerConstants.groupGeneral;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _creditLimitController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final contactInfo = CustomerContactModel(
        email: _emailController.text.trim(),
        primaryPhone: _phoneController.text.trim(),
      );

      final customer = widget.initialCustomer?.copyWith(
        fullName: _nameController.text.trim(),
        customerCode: _codeController.text.trim(),
        contactInfo: contactInfo,
        creditLimit: double.tryParse(_creditLimitController.text) ?? 0.0,
        status: _selectedStatus,
        customerType: _selectedType,
        customerGroup: _selectedGroup,
        updatedBy: 'AdminUser',
        updatedDate: DateTime.now(),
      ) ??
          CustomerModel(
            customerId: 'CUST_${DateTime.now().millisecondsSinceEpoch}',
            customerCode: _codeController.text.trim(),
            fullName: _nameController.text.trim(),
            contactInfo: contactInfo,
            creditLimit: double.tryParse(_creditLimitController.text) ?? 0.0,
            status: _selectedStatus,
            customerType: _selectedType,
            customerGroup: _selectedGroup,
            createdBy: 'AdminUser',
            createdDate: DateTime.now(),
          );
      widget.onSubmit(customer);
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
                widget.initialCustomer == null ? 'Add New Customer' : 'Edit Customer',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _codeController,
                      decoration: const InputDecoration(labelText: 'Customer Code', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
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
                      controller: _phoneController,
                      decoration: const InputDecoration(labelText: 'Primary Phone', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: 'Email Address', border: OutlineInputBorder()),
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
                      decoration: const InputDecoration(labelText: 'Customer Type', border: OutlineInputBorder()),
                      items: [CustomerConstants.typeRetail, CustomerConstants.typeWholesale, CustomerConstants.typeCorporate]
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedType = v!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<CustomerStatus>(
                      initialValue: _selectedStatus,
                      decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                      items: CustomerStatus.values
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
                  child: const Text('Save Customer', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}