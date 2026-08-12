// lib/features/customers/presentation/widgets/customer_details_dialog.dart

import 'package:flutter/material.dart';
import '../../domain/models/customer_model.dart';

class CustomerDetailsDialog extends StatelessWidget {
  final CustomerModel customer;

  const CustomerDetailsDialog({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Customer Profile'),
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
              _buildInfoRow('Full Name', customer.fullName),
              _buildInfoRow('Customer Code', customer.customerCode),
              _buildInfoRow('Type', customer.customerType),
              _buildInfoRow('Group', customer.customerGroup),
              const Divider(height: 32),
              const Text('Contact Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              _buildInfoRow('Primary Phone', customer.contactInfo.primaryPhone),
              _buildInfoRow('Email', customer.contactInfo.email.isNotEmpty ? customer.contactInfo.email : 'N/A'),
              const Divider(height: 32),
              const Text('Financial Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              _buildInfoRow('Credit Limit', 'Rs. ${customer.creditLimit.toStringAsFixed(2)}'),
              _buildInfoRow('Loyalty Points', customer.loyaltyPoints.toString()),
              _buildInfoRow('Status', customer.status.name.toUpperCase()),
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