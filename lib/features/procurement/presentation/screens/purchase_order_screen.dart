// lib/features/procurement/presentation/screens/purchase_order_screen.dart

import 'package:flutter/material.dart';
import '../../domain/models/purchase_order_model.dart';

/// Enterprise Purchase Order & Supplier Lifecycle Management Screen.
class PurchaseOrderScreen extends StatefulWidget {
  const PurchaseOrderScreen({super.key});

  @override
  State<PurchaseOrderScreen> createState() => _PurchaseOrderScreenState();
}

class _PurchaseOrderScreenState extends State<PurchaseOrderScreen> {
  final List<PurchaseOrderModel> _samplePOs = [
    PurchaseOrderModel(
      poId: 'PO_001',
      poNumber: 'PO-2026-001',
      supplierId: 'SUP_01',
      supplierName: 'Ceylon Herbals Extractors (Pvt) Ltd',
      orderDate: DateTime.now().subtract(const Duration(days: 2)),
      expectedDeliveryDate: DateTime.now().add(const Duration(days: 5)),
      lines: [
        PurchaseOrderLineModel(itemId: 'RM_01', itemName: 'Raw Ashwagandha Root', orderedQuantity: 500, receivedQuantity: 0, unitCost: 450.0, taxRate: 0.0),
        PurchaseOrderLineModel(itemId: 'RM_02', itemName: 'Pure Sesame Carrier Oil', orderedQuantity: 200, receivedQuantity: 0, unitCost: 1200.0, taxRate: 0.0),
      ],
      status: 'Ordered',
      warehouseId: 'WH_MAIN',
      createdBy: 'procurement_mgr',
    ),
    PurchaseOrderModel(
      poId: 'PO_002',
      poNumber: 'PO-2026-002',
      supplierId: 'SUP_02',
      supplierName: 'Global Packaging Solutions',
      orderDate: DateTime.now().subtract(const Duration(days: 5)),
      expectedDeliveryDate: DateTime.now().subtract(const Duration(days: 1)),
      lines: [
        PurchaseOrderLineModel(itemId: 'PKG_01', itemName: 'Amber Glass Bottles 500ml', orderedQuantity: 1000, receivedQuantity: 1000, unitCost: 85.0, taxRate: 0.0),
      ],
      status: 'Received',
      warehouseId: 'WH_MAIN',
      createdBy: 'procurement_mgr',
    ),
  ];

  void _showNewPoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create New Purchase Order'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Select Supplier', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'SUP_01', child: Text('Ceylon Herbals Extractors (Pvt) Ltd')),
                  DropdownMenuItem(value: 'SUP_02', child: Text('Global Packaging Solutions')),
                ],
                onChanged: (val) {},
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Expected Delivery Date', border: OutlineInputBorder()),
                initialValue: '2026-04-15',
              ),
              const SizedBox(height: 16),
              TextFormField(
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Procurement Notes / Terms', border: OutlineInputBorder()),
                initialValue: 'Standard Net 30 payment terms. Deliver to Main Warehouse.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Purchase order generated successfully and submitted for approval!')),
              );
            },
            child: const Text('Save & Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ZINGA PRODUCTS - Purchase Order & Supplier Management'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () => _showNewPoDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create Purchase Order'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Active Purchase Orders & Procurement Lifecycle',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListView.builder(
                  itemCount: _samplePOs.length,
                  itemBuilder: (context, index) {
                    final po = _samplePOs[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: po.status == 'Received'
                            ? Colors.green.withValues(alpha: 0.1)
                            : Colors.orange.withValues(alpha: 0.1),
                        child: Icon(
                          po.status == 'Received' ? Icons.check_circle_rounded : Icons.local_shipping_rounded,
                          color: po.status == 'Received' ? Colors.green : Colors.orange,
                        ),
                      ),
                      title: Text('${po.poNumber} • ${po.supplierName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Items: ${po.lines.length} | Total: LKR ${po.totalAmount.toStringAsFixed(2)} | Expected: ${po.expectedDeliveryDate.toIso8601String().substring(0, 10)}'),
                      trailing: Chip(
                        label: Text(po.status, style: const TextStyle(color: Colors.white, fontSize: 12)),
                        backgroundColor: po.status == 'Received' ? Colors.green : Colors.orange,
                      ),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Viewing details for Purchase Order: ${po.poNumber}')),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}