// lib/features/inventory/presentation/screens/inventory_management_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InventoryManagementScreen extends StatefulWidget {
  const InventoryManagementScreen({super.key});

  @override
  State<InventoryManagementScreen> createState() => _InventoryManagementScreenState();
}

class _InventoryManagementScreenState extends State<InventoryManagementScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _imageController = TextEditingController();
  final _descController = TextEditingController(); // 🔴 අලුත්: Description එකට Controller එකක්
  String _selectedCategory = 'Herbal & Wellness';

  final List<String> _categories = [
    'Herbal & Wellness',
    'Premium Tea Collection',
    'Natural Foods & Powders',
    'Seeds & Healthy Foods',
    'Beauty & Wellness',
  ];

  bool _isSaving = false;

  void _showProductDialog(bool isDark, Color primaryGold, {DocumentSnapshot? doc}) {
    if (doc != null) {
      final data = doc.data() as Map<String, dynamic>;
      _nameController.text = data['name'] ?? '';
      _priceController.text = (data['price'] ?? 0.0).toString();
      _stockController.text = (data['stock'] ?? data['qty'] ?? 0).toString();
      _imageController.text = data['image'] ?? '';
      _descController.text = data['description'] ?? ''; // 🔴 අලුත්

      if (_categories.contains(data['category'])) {
        _selectedCategory = data['category'];
      } else {
        _selectedCategory = 'Herbal & Wellness';
      }
    } else {
      _nameController.clear();
      _priceController.clear();
      _stockController.clear();
      _imageController.clear();
      _descController.clear(); // 🔴 අලුත්
      _selectedCategory = 'Herbal & Wellness';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(doc == null ? 'Add New Product' : 'Edit Product ✏️', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: 400,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(labelText: 'Product Name', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                    validator: (value) => value!.isEmpty ? 'Enter product name' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(labelText: 'Price (Rs.)', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                          validator: (value) => value!.isEmpty ? 'Enter price' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _stockController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(labelText: 'Stock Qty', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                          validator: (value) => value!.isEmpty ? 'Enter qty' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    dropdownColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(labelText: 'Category', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                    items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                    onChanged: (val) => setState(() => _selectedCategory = val!),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _imageController,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(labelText: 'Image URL (Cloudinary / Web)', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                  ),
                  const SizedBox(height: 16),
                  // 🔴 අලුත්: Description ගහන්න ලොකු පෙට්ටියක්
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                        labelText: 'Product Description (Optional)',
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
            onPressed: () => _saveProduct(doc?.id),
            child: _isSaving
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 2))
                : const Text('Save Product', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProduct(String? docId) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final productData = {
        'name': _nameController.text.trim(),
        'price': double.tryParse(_priceController.text.trim()) ?? 0.0,
        'stock': int.tryParse(_stockController.text.trim()) ?? 0,
        'qty': int.tryParse(_stockController.text.trim()) ?? 0,
        'image': _imageController.text.trim().isNotEmpty
            ? _imageController.text.trim()
            : 'https://dummyimage.com/300x300/0f3e21/d4af37.png&text=ZINGA+Product',
        'category': _selectedCategory,
        'description': _descController.text.trim(), // 🔴 අලුත්: Description එකත් සේව් කරනවා
      };

      if (docId == null) {
        productData['addedAt'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('products').add(productData);
      } else {
        await FirebaseFirestore.instance.collection('products').doc(docId).update(productData);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved Successfully! ✅'), backgroundColor: Colors.green));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving product: $e'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteProduct(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product? ⚠️'),
        content: const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await FirebaseFirestore.instance.collection('products').doc(docId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product Deleted! 🗑️'), backgroundColor: Colors.redAccent));
      }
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Inventory Management 📦', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    Text('Add, Edit, or Delete Zinga products.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black87, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)),
                  onPressed: () => _showProductDialog(isDark, primaryGold),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Product', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 32),

            Expanded(
              child: Container(
                decoration: BoxDecoration(color: isDark ? const Color(0xFF141414) : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('products').orderBy('addedAt', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No products found in Inventory.', style: TextStyle(color: Colors.grey)));

                    final products = snapshot.data!.docs;

                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: products.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final doc = products[index];
                        final data = doc.data() as Map<String, dynamic>;

                        final String name = data['name'] ?? 'Unnamed Product';
                        final double price = double.tryParse(data['price'].toString()) ?? 0.0;
                        final int stock = data['stock'] ?? data['qty'] ?? 0;
                        final String image = data['image'] ?? '';

                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: image.isNotEmpty
                                ? Image.network(image, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c,e,s) => const Icon(Icons.image, size: 50, color: Colors.grey))
                                : const Icon(Icons.image, size: 50, color: Colors.grey),
                          ),
                          title: Text(name, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                          subtitle: Text('Stock: $stock | Rs. $price', style: TextStyle(color: stock < 5 ? Colors.redAccent : (isDark ? Colors.white54 : Colors.black54))),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_rounded, color: Colors.blueAccent),
                                onPressed: () => _showProductDialog(isDark, primaryGold, doc: doc),
                                tooltip: 'Edit Details',
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                                onPressed: () => _deleteProduct(doc.id),
                                tooltip: 'Delete Product',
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