// lib/features/suppliers/presentation/screens/suppliers_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  String _selectedCategory = 'Raw Materials';
  String _searchQuery = '';
  bool _isSaving = false;

  final List<String> _categories = [
    'Raw Materials',
    'Packaging',
    'Machinery & Tools',
    'Logistics & Delivery',
    'Other Services'
  ];

  // 🔴 Supplier කෙනෙක් අලුතින් දාන / Edit කරන Popup එක
  void _showSupplierDialog(bool isDark, Color primaryGold, {DocumentSnapshot? doc}) {
    if (doc != null) {
      final data = doc.data() as Map<String, dynamic>;
      _nameController.text = data['name'] ?? '';
      _contactPersonController.text = data['contactPerson'] ?? '';
      _phoneController.text = data['phone'] ?? '';
      _emailController.text = data['email'] ?? '';
      _addressController.text = data['address'] ?? '';

      if (_categories.contains(data['category'])) {
        _selectedCategory = data['category'];
      } else {
        _selectedCategory = 'Raw Materials';
      }
    } else {
      _nameController.clear();
      _contactPersonController.clear();
      _phoneController.clear();
      _emailController.clear();
      _addressController.clear();
      _selectedCategory = 'Raw Materials';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(doc == null ? 'Add New Supplier 🏢' : 'Edit Supplier ✏️', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: 450,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(labelText: 'Company / Supplier Name', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                    validator: (value) => value!.isEmpty ? 'Enter supplier name' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedCategory,
                          dropdownColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(labelText: 'Category', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                          items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                          onChanged: (val) => setState(() => _selectedCategory = val!),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _contactPersonController,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(labelText: 'Contact Person', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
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
                          keyboardType: TextInputType.phone,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(labelText: 'Phone / WhatsApp', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                          validator: (value) => value!.isEmpty ? 'Enter phone number' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(labelText: 'Email Address', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _addressController,
                    maxLines: 2,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(labelText: 'Physical Address / Website URL', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black87),
            onPressed: () => _saveSupplier(doc?.id),
            child: _isSaving
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 2))
                : const Text('Save Supplier', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _saveSupplier(String? docId) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final supplierData = {
        'name': _nameController.text.trim(),
        'category': _selectedCategory,
        'contactPerson': _contactPersonController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'address': _addressController.text.trim(),
      };

      if (docId == null) {
        supplierData['addedAt'] = FieldValue.serverTimestamp() as String;
        await FirebaseFirestore.instance.collection('suppliers').add(supplierData);
      } else {
        await FirebaseFirestore.instance.collection('suppliers').doc(docId).update(supplierData);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Supplier Saved Successfully! ✅'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving supplier: $e'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteSupplier(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Supplier? ⚠️'),
        content: const Text('Are you sure you want to delete this supplier from the directory?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white), onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await FirebaseFirestore.instance.collection('suppliers').doc(docId).delete();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Supplier Deleted! 🗑️'), backgroundColor: Colors.redAccent));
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
            // 🔴 Header Area
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Global Supplier Directory 🌐', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    Text('Manage contacts for raw materials, packaging, and logistics.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black87, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)),
                  onPressed: () => _showSupplierDialog(isDark, primaryGold),
                  icon: const Icon(Icons.domain_add_rounded),
                  label: const Text('Add Supplier', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 🔴 Search Bar
            TextField(
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: 'Search suppliers by name, category, or country...',
                hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
                prefixIcon: Icon(Icons.search, color: primaryGold),
                filled: true,
                fillColor: isDark ? const Color(0xFF141414) : Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 24),

            // 🔴 Suppliers List / Grid
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: isDark ? const Color(0xFF141414) : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('suppliers').orderBy('addedAt', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No suppliers found. Add your first supplier! 📦', style: TextStyle(color: Colors.grey)));

                    final suppliers = snapshot.data!.docs;

                    // Search Filter Logic
                    final displaySuppliers = suppliers.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final name = (data['name'] ?? '').toString().toLowerCase();
                      final category = (data['category'] ?? '').toString().toLowerCase();
                      return name.contains(_searchQuery) || category.contains(_searchQuery);
                    }).toList();

                    if (displaySuppliers.isEmpty) {
                      return const Center(child: Text('No matching suppliers found.', style: TextStyle(color: Colors.grey)));
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: displaySuppliers.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final doc = displaySuppliers[index];
                        final data = doc.data() as Map<String, dynamic>;

                        final String name = data['name'] ?? 'Unknown Company';
                        final String category = data['category'] ?? 'General';
                        final String phone = data['phone'] ?? 'No Phone';
                        final String email = data['email'] ?? 'No Email';
                        final String contactPerson = data['contactPerson'] ?? '';

                        // Icon Color based on Category
                        Color catColor = Colors.blueAccent;
                        IconData catIcon = Icons.business_rounded;
                        if (category == 'Packaging') { catColor = Colors.orangeAccent; catIcon = Icons.inventory_2_rounded; }
                        else if (category == 'Raw Materials') { catColor = Colors.green; catIcon = Icons.eco_rounded; }
                        else if (category == 'Logistics & Delivery') { catColor = Colors.purpleAccent; catIcon = Icons.local_shipping_rounded; }

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundColor: catColor.withAlpha(30),
                            child: Icon(catIcon, color: catColor),
                          ),
                          title: Text(name, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 16)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: catColor.withAlpha(20), borderRadius: BorderRadius.circular(4)),
                                child: Text(category, style: TextStyle(color: catColor, fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.phone_rounded, size: 14, color: isDark ? Colors.white54 : Colors.black54),
                                  const SizedBox(width: 4),
                                  Text(phone, style: TextStyle(color: isDark ? Colors.white70 : Colors.black87)),
                                  const SizedBox(width: 16),
                                  Icon(Icons.email_rounded, size: 14, color: isDark ? Colors.white54 : Colors.black54),
                                  const SizedBox(width: 4),
                                  Text(email, style: TextStyle(color: isDark ? Colors.white70 : Colors.black87)),
                                ],
                              ),
                              if (contactPerson.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text('Contact: $contactPerson', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 12)),
                                ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_rounded, color: Colors.blueAccent),
                                tooltip: 'Edit Details',
                                onPressed: () => _showSupplierDialog(isDark, primaryGold, doc: doc),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                                tooltip: 'Delete Supplier',
                                onPressed: () => _deleteSupplier(doc.id),
                              ),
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