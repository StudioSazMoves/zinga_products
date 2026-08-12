// lib/features/manufacturing/presentation/screens/manufacturing_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ManufacturingScreen extends StatefulWidget {
  const ManufacturingScreen({super.key});

  @override
  State<ManufacturingScreen> createState() => _ManufacturingScreenState();
}

class _ManufacturingScreenState extends State<ManufacturingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedProductId;
  String? _selectedProductName;
  bool _isSaving = false;

  // 🔴 අලුත් නිෂ්පාදනයක් (Batch) ඇතුලත් කරන Popup එක
  void _showProductionDialog(bool isDark, Color primaryGold) {
    _qtyController.clear();
    _notesController.clear();
    _selectedProductId = null;
    _selectedProductName = null;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text('Log New Production ⚙️', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: 400,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Select Product to Manufacture:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),

                  // 🔴 Inventory එකේ තියෙන බඩු ලිස්ට් එක ඔටෝම මෙතනට එනවා
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('products').snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Text('No products found in inventory.', style: TextStyle(color: Colors.red));

                      final products = snapshot.data!.docs;

                      return DropdownButtonFormField<String>(
                        dropdownColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
                        ),
                        hint: const Text('Choose Product'),
                        items: products.map((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          return DropdownMenuItem<String>(
                            value: doc.id,
                            child: Text(data['name'] ?? 'Unknown'),
                            onTap: () => _selectedProductName = data['name'],
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedProductId = val),
                        validator: (value) => value == null ? 'Please select a product' : null,
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _qtyController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(labelText: 'Quantity Produced (e.g. 100)', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                    validator: (value) => value!.isEmpty ? 'Enter quantity' : null,
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                        labelText: 'Raw Materials Used / Notes (Optional)',
                        hintText: 'e.g. Used 5kg raw ginger & 100 pouches',
                        alignLabelWithHint: true,
                        border: const OutlineInputBorder(),
                        labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black87),
            onPressed: _isSaving ? null : _saveProductionBatch,
            child: _isSaving
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 2))
                : const Text('Complete Batch', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // 🔴 Firebase එකේ සේව් කරලා, Inventory ස්ටොක් එක ඔටෝ අප්ඩේට් කරන Function එක
  Future<void> _saveProductionBatch() async {
    if (!_formKey.currentState!.validate() || _selectedProductId == null) return;
    setState(() => _isSaving = true);

    try {
      final batch = FirebaseFirestore.instance.batch();
      int producedQty = int.tryParse(_qtyController.text.trim()) ?? 0;

      // 1. නිෂ්පාදන ඉතිහාසය (Manufacturing History) සේව් කරනවා
      final productionRef = FirebaseFirestore.instance.collection('manufacturing').doc();
      batch.set(productionRef, {
        'productId': _selectedProductId,
        'productName': _selectedProductName,
        'quantityProduced': producedQty,
        'notes': _notesController.text.trim(),
        'productionDate': FieldValue.serverTimestamp(),
      });

      // 2. මැජික් එක: Inventory එකේ තියෙන බඩුවේ Stock එකට මේ ගාණ ඔටෝ එකතු කරනවා! 🔥
      final productRef = FirebaseFirestore.instance.collection('products').doc(_selectedProductId);
      batch.update(productRef, {
        'stock': FieldValue.increment(producedQty),
        'qty': FieldValue.increment(producedQty),
      });

      // එකපාර Commit කරනවා (දෙකම එකවර වෙනවා)
      await batch.commit();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Production logged! +$producedQty $_selectedProductName added to Inventory! ✅'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // Record එකක් මකනවා නම් (හැබැයි මේකෙන් ස්ටොක් එක ආයෙත් අඩු වෙන්නේ නෑ, History එක විතරයි මැකෙන්නේ)
  Future<void> _deleteRecord(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Record? ⚠️'),
        content: const Text('Are you sure you want to delete this log? (Note: This will not remove the stock from inventory)'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white), onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await FirebaseFirestore.instance.collection('manufacturing').doc(docId).delete();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Record Deleted!'), backgroundColor: Colors.grey));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryGold = const Color(0xFFD4AF37);
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔴 Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Manufacturing & Production ⚙️', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    Text('Log finished goods and auto-update inventory stock.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black87, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)),
                  onPressed: () => _showProductionDialog(isDark, primaryGold),
                  icon: const Icon(Icons.precision_manufacturing_rounded),
                  label: const Text('Log New Batch', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 🔴 Production History List
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: isDark ? const Color(0xFF141414) : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('manufacturing').orderBy('productionDate', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No manufacturing records found.', style: TextStyle(color: Colors.grey)));

                    final records = snapshot.data!.docs;

                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: records.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final doc = records[index];
                        final data = doc.data() as Map<String, dynamic>;

                        final String productName = data['productName'] ?? 'Unknown Product';
                        final int qty = data['quantityProduced'] ?? 0;
                        final String notes = data['notes'] ?? '';

                        String dateStr = 'Just Now';
                        if (data['productionDate'] != null) {
                          dateStr = DateFormat('MMM dd, yyyy - hh:mm a').format((data['productionDate'] as Timestamp).toDate());
                        }

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blueAccent.withAlpha(30),
                            child: const Icon(Icons.factory_rounded, color: Colors.blueAccent),
                          ),
                          title: Text(productName, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 16)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(dateStr, style: TextStyle(color: primaryGold, fontWeight: FontWeight.bold, fontSize: 12)),
                              if (notes.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text('Notes: $notes', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 13)),
                              ]
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(color: Colors.green.withAlpha(20), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green.withAlpha(50))),
                                child: Text('+$qty Added', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 16),
                              IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent), onPressed: () => _deleteRecord(doc.id)),
                            ],
                          ),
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