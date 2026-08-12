// lib/features/suppliers/presentation/widgets/supplier_details_dialog.dart

import 'package:flutter/material.dart';
import '../../domain/models/supplier_model.dart';

class SupplierDetailsDialog extends StatelessWidget {
  final SupplierModel supplier;

  const SupplierDetailsDialog({super.key, required this.supplier});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Supplier Profile'),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInfoRow('Company Name', supplier.companyName),
              _buildInfoRow('Supplier Code', supplier.supplierCode),
              _buildInfoRow('Supplier Type', supplier.supplierType),
              _buildInfoRow('Status', supplier.status.name.toUpperCase()),
              const Divider(height: 32),
              const Text('Contact Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              _buildInfoRow('Contact Person', supplier.contactInfo.contactPerson),
              _buildInfoRow('Primary Phone', supplier.contactInfo.primaryPhone),
              _buildInfoRow('Email', supplier.contactInfo.email.isNotEmpty ? supplier.contactInfo.email : 'N/A'),
              const Divider(height: 32),
              const Text('Financial & Terms', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              _buildInfoRow('Credit Limit', '${supplier.currency} ${supplier.creditLimit.toStringAsFixed(2)}'),
              _buildInfoRow('Payment Terms', supplier.paymentTerms),
              _buildInfoRow('Rating', '${supplier.rating} / 5.0'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}