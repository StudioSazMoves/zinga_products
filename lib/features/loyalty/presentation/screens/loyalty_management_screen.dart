// lib/features/loyalty/presentation/screens/loyalty_management_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoyaltyManagementScreen extends StatefulWidget {
  const LoyaltyManagementScreen({super.key});

  @override
  State<LoyaltyManagementScreen> createState() => _LoyaltyManagementScreenState();
}

class _LoyaltyManagementScreenState extends State<LoyaltyManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _pointsController = TextEditingController();

  String _searchQuery = '';
  bool _isSaving = false;

  // 🔴 Customer කෙනෙක් අලුතින් දාන්න හරි, Points Edit කරන්න හරි එන Popup එක
  void _showCustomerDialog(bool isDark, Color primaryGold, {DocumentSnapshot? doc}) {
    if (doc != null) {
      final data = doc.data() as Map<String, dynamic>;
      _nameController.text = data['name'] ?? '';
      _phoneController.text = data['phone'] ?? '';
      _pointsController.text = (data['points'] ?? 0).toString();
    } else {
      _nameController.clear();
      _phoneController.clear();
      _pointsController.text = '0'; // Default points
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(doc == null ? 'Add Customer 👤' : 'Edit Loyalty Points ⭐', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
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
                    decoration: InputDecoration(labelText: 'Customer Name', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                    validator: (value) => value!.isEmpty ? 'Enter customer name' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(labelText: 'Phone Number (e.g. 071xxxxxxx)', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                    validator: (value) => value!.isEmpty ? 'Enter phone number' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _pointsController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(labelText: 'Loyalty Points (1 Point = Rs. 1)', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                    validator: (value) => value!.isEmpty ? 'Enter points' : null,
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
            onPressed: () => _saveCustomer(doc?.id),
            child: _isSaving
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 2))
                : const Text('Save Customer', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // 🔴 Firebase එකට Customer ව Save කරන කෑල්ල
  Future<void> _saveCustomer(String? docId) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final customerData = {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'points': int.tryParse(_pointsController.text.trim()) ?? 0,
      };

      if (docId == null) {
        customerData['joinedAt'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('customers').add(customerData);
      } else {
        await FirebaseFirestore.instance.collection('customers').doc(docId).update(customerData);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Customer Saved Successfully! ✅'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving customer: $e'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // 🔴 Points එකතු කරන / අඩු කරන පොඩි Popup එක (Quick Add/Redeem)
  Future<void> _quickUpdatePoints(String docId, int currentPoints, int change, String action) async {
    int newPoints = currentPoints + change;
    if (newPoints < 0) newPoints = 0; // Points සෘණ වෙන්න බෑනේ

    try {
      await FirebaseFirestore.instance.collection('customers').doc(docId).update({'points': newPoints});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Points $action Successfully! 🌟'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error updating points: $e'), backgroundColor: Colors.redAccent));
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
            // 🔴 Header Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Loyalty & Customers 🌟', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    Text('Manage customer points and rewards.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black87, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)),
                  onPressed: () => _showCustomerDialog(isDark, primaryGold),
                  icon: const Icon(Icons.person_add_rounded),
                  label: const Text('Add Customer', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 🔴 Search Bar
            TextField(
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: 'Search by phone number or name...',
                hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
                prefixIcon: Icon(Icons.search, color: primaryGold),
                filled: true,
                fillColor: isDark ? const Color(0xFF141414) : Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 24),

            // 🔴 Customer List
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: isDark ? const Color(0xFF141414) : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('customers').orderBy('joinedAt', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No customers found.', style: TextStyle(color: Colors.grey)));

                    final customers = snapshot.data!.docs;

                    // Search Filter
                    final displayCustomers = customers.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final name = (data['name'] ?? '').toString().toLowerCase();
                      final phone = (data['phone'] ?? '').toString().toLowerCase();
                      return name.contains(_searchQuery) || phone.contains(_searchQuery);
                    }).toList();

                    if (displayCustomers.isEmpty) {
                      return const Center(child: Text('No matching customers found.', style: TextStyle(color: Colors.grey)));
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: displayCustomers.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final doc = displayCustomers[index];
                        final data = doc.data() as Map<String, dynamic>;

                        final String name = data['name'] ?? 'Unknown';
                        final String phone = data['phone'] ?? 'No Phone';
                        final int points = data['points'] ?? 0;

                        // Points අනුව Tier එකක් දෙනවා (උදා: Gold, Silver)
                        String tier = 'Member';
                        Color tierColor = Colors.grey;
                        if (points >= 1000) { tier = 'Gold VIP'; tierColor = const Color(0xFFD4AF37); }
                        else if (points >= 500) { tier = 'Silver'; tierColor = Colors.blueGrey; }

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: tierColor.withAlpha(30),
                            radius: 25,
                            child: Icon(Icons.stars_rounded, color: tierColor, size: 30),
                          ),
                          title: Row(
                            children: [
                              Text(name, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 16)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: tierColor.withAlpha(20), borderRadius: BorderRadius.circular(10), border: Border.all(color: tierColor.withAlpha(50))),
                                child: Text(tier, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: tierColor)),
                              )
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(phone, style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 🔴 Quick Add Points (+100)
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                tooltip: 'Add 100 Points',
                                onPressed: () => _quickUpdatePoints(doc.id, points, 100, 'Added'),
                              ),
                              // 🔴 Points ගාණ ලොකුවට පෙන්වයි
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(color: primaryGold.withAlpha(20), borderRadius: BorderRadius.circular(8)),
                                child: Text('$points Pts', style: TextStyle(fontWeight: FontWeight.w900, color: primaryGold, fontSize: 16)),
                              ),
                              // 🔴 Quick Redeem Points (-100)
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                                tooltip: 'Redeem 100 Points',
                                onPressed: () => _quickUpdatePoints(doc.id, points, -100, 'Redeemed'),
                              ),
                              const SizedBox(width: 8),
                              // 🔴 Edit Full Details
                              IconButton(
                                icon: const Icon(Icons.edit_rounded, color: Colors.blueAccent),
                                tooltip: 'Edit Details',
                                onPressed: () => _showCustomerDialog(isDark, primaryGold, doc: doc),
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