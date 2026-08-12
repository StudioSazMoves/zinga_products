// lib/features/procurement/presentation/screens/procurement_management_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ProcurementManagementScreen extends StatefulWidget {
  const ProcurementManagementScreen({super.key});

  @override
  State<ProcurementManagementScreen> createState() => _ProcurementManagementScreenState();
}

class _ProcurementManagementScreenState extends State<ProcurementManagementScreen> {
  final _formKey = GlobalKey<FormState>();

  String _sourceType = 'Local'; // 'Local' or 'Import'
  bool _isSaving = false;

  // 🔴 වම් පැත්තේ Form Controllers
  final TextEditingController _itemNameCtrl = TextEditingController();
  final TextEditingController _supplierCtrl = TextEditingController();
  final TextEditingController _qtyCtrl = TextEditingController();
  final TextEditingController _unitPriceCtrl = TextEditingController();
  final TextEditingController _shippingCtrl = TextEditingController();
  final TextEditingController _customsCtrl = TextEditingController();
  final TextEditingController _localTransportCtrl = TextEditingController();

  // 🔴 Live Calculation Variables
  double _rawMaterialCost = 0.0;
  double _totalOverheads = 0.0;
  double _grandTotal = 0.0;
  double _landedCostPerUnit = 0.0;

  @override
  void initState() {
    super.initState();
    _qtyCtrl.addListener(_calculateCosts);
    _unitPriceCtrl.addListener(_calculateCosts);
    _shippingCtrl.addListener(_calculateCosts);
    _customsCtrl.addListener(_calculateCosts);
    _localTransportCtrl.addListener(_calculateCosts);
  }

  @override
  void dispose() {
    _itemNameCtrl.dispose();
    _supplierCtrl.dispose();
    _qtyCtrl.dispose();
    _unitPriceCtrl.dispose();
    _shippingCtrl.dispose();
    _customsCtrl.dispose();
    _localTransportCtrl.dispose();
    super.dispose();
  }

  // 🔴 මිල ගණනය කරන Function එක
  void _calculateCosts() {
    double qty = double.tryParse(_qtyCtrl.text) ?? 0.0;
    double unitPrice = double.tryParse(_unitPriceCtrl.text) ?? 0.0;
    double shipping = double.tryParse(_shippingCtrl.text) ?? 0.0;
    double customs = double.tryParse(_customsCtrl.text) ?? 0.0;
    double localTransport = double.tryParse(_localTransportCtrl.text) ?? 0.0;

    setState(() {
      _rawMaterialCost = qty * unitPrice;
      _totalOverheads = shipping + customs + localTransport;
      _grandTotal = _rawMaterialCost + _totalOverheads;
      _landedCostPerUnit = qty > 0 ? (_grandTotal / qty) : 0.0;
    });
  }

  // 🔴 අලුත් PO එකක් Save කරන Function එක
  Future<void> _saveProcurement() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      String generatedPoNumber = 'PO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

      await FirebaseFirestore.instance.collection('procurements').add({
        'poNumber': generatedPoNumber,
        'itemName': _itemNameCtrl.text.trim(),
        'supplier': _supplierCtrl.text.trim(),
        'sourceType': _sourceType,
        'qty': double.tryParse(_qtyCtrl.text) ?? 0,
        'unitPrice': double.tryParse(_unitPriceCtrl.text) ?? 0,
        'shippingCost': double.tryParse(_shippingCtrl.text) ?? 0,
        'customsTax': double.tryParse(_customsCtrl.text) ?? 0,
        'localTransport': double.tryParse(_localTransportCtrl.text) ?? 0,
        'rawMaterialCost': _rawMaterialCost,
        'totalOverheads': _totalOverheads,
        'grandTotal': _grandTotal,
        'landedCostPerUnit': _landedCostPerUnit,
        'status': 'Ordered', // 🔴 අලුතින් දාන ඒවා 'Ordered' විදිහට සේව් වෙනවා
        'purchaseDate': FieldValue.serverTimestamp(),
      });

      _itemNameCtrl.clear();
      _supplierCtrl.clear();
      _qtyCtrl.clear();
      _unitPriceCtrl.clear();
      _shippingCtrl.clear();
      _customsCtrl.clear();
      _localTransportCtrl.clear();
      _calculateCosts();

      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Purchase Order Created Successfully! ✅'), backgroundColor: Colors.green));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // 🔴 ඕඩර් එකක් මකන Function එක
  Future<void> _deletePurchaseOrder(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Purchase Order? ⚠️', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to permanently delete this Purchase Order? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete PO')
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      try {
        await FirebaseFirestore.instance.collection('procurements').doc(docId).delete();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Purchase Order Deleted Successfully! 🗑️'), backgroundColor: Colors.redAccent));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error deleting order: $e'), backgroundColor: Colors.red));
      }
    }
  }

  // 🔴 ඕඩර් එකේ Status එක වෙනස් කරන Function එක
  Future<void> _updateStatus(String docId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('procurements').doc(docId).update({'status': newStatus});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status updated to $newStatus ✅'), backgroundColor: Colors.green));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error updating status: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryGold = const Color(0xFFD4AF37);
    final darkGreen = const Color(0xFF0F3E21);
    final isMobile = MediaQuery.of(context).size.width < 900;
    final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 2);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Procurement & Sourcing 🚢', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
            Text('Create Purchase Orders (POs) and track landed costs.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
            const SizedBox(height: 24),

            Expanded(
              child: Flex(
                direction: isMobile ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔴 LEFT SIDE: New Procurement Form & Landed Cost Calculator
                  Expanded(
                    flex: isMobile ? 0 : 3,
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF141414) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
                      ),
                      child: Form(
                        key: _formKey,
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Create New Purchase Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryGold)),
                              const SizedBox(height: 20),

                              // Source Type Toggle
                              Row(
                                children: [
                                  _buildSourceTypeChip('Local', Icons.local_shipping_rounded, isDark, primaryGold),
                                  const SizedBox(width: 12),
                                  _buildSourceTypeChip('Import', Icons.flight_takeoff_rounded, isDark, primaryGold),
                                ],
                              ),
                              const SizedBox(height: 24),

                              _buildTextField(_itemNameCtrl, 'Item / Material Name', Icons.inventory_2_outlined, isDark),
                              const SizedBox(height: 16),
                              _buildTextField(_supplierCtrl, 'Supplier Name (e.g. Alibaba)', Icons.storefront_outlined, isDark),
                              const SizedBox(height: 16),

                              Row(
                                children: [
                                  Expanded(child: _buildTextField(_qtyCtrl, 'Quantity', Icons.numbers, isDark, isNumber: true)),
                                  const SizedBox(width: 16),
                                  Expanded(child: _buildTextField(_unitPriceCtrl, 'Unit Price (Rs)', Icons.attach_money_rounded, isDark, isNumber: true)),
                                ],
                              ),
                              const Divider(height: 40),
                              Text('Overhead Costs (Transport, Taxes)', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black54)),
                              const SizedBox(height: 16),

                              _buildTextField(_shippingCtrl, 'Shipping / Freight Cost', Icons.directions_boat_outlined, isDark, isNumber: true),
                              if (_sourceType == 'Import') ...[
                                const SizedBox(height: 16),
                                _buildTextField(_customsCtrl, 'Customs Duty & Taxes', Icons.account_balance_rounded, isDark, isNumber: true),
                              ],
                              const SizedBox(height: 16),
                              _buildTextField(_localTransportCtrl, 'Local Transport (Courier)', Icons.local_shipping_outlined, isDark, isNumber: true),

                              const SizedBox(height: 32),

                              // Live Calculation Preview Card
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: darkGreen.withAlpha(20),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: darkGreen.withAlpha(50)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Raw Cost:'), Text(currencyFormat.format(_rawMaterialCost), style: const TextStyle(fontWeight: FontWeight.bold))]),
                                    const SizedBox(height: 8),
                                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total Overheads:'), Text('+ ${currencyFormat.format(_totalOverheads)}', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))]),
                                    const Divider(height: 24),
                                    Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('GRAND TOTAL', style: TextStyle(fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black87)),
                                          Text(currencyFormat.format(_grandTotal), style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: darkGreen))
                                        ]
                                    ),
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(color: primaryGold, borderRadius: BorderRadius.circular(8)),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text('Landed Cost / Unit:', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                                          Text(currencyFormat.format(_landedCostPerUnit), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 16)),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),

                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                                  onPressed: _isSaving ? null : _saveProcurement,
                                  icon: _isSaving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2)) : const Icon(Icons.shopping_cart_checkout_rounded),
                                  label: Text(_isSaving ? 'Processing...' : 'Create Purchase Order', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  if (isMobile) const SizedBox(height: 24) else const SizedBox(width: 24),

                  // 🔴 RIGHT SIDE: PO Tracking List & Status Updater
                  Expanded(
                    flex: isMobile ? 0 : 4,
                    child: Container(
                      decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF141414) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isDark ? Colors.white10 : Colors.black12)
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Text('Active Purchase Orders 📋', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                          ),
                          Expanded(
                            child: StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance.collection('procurements').orderBy('purchaseDate', descending: true).snapshots(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
                                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No active purchase orders.', style: TextStyle(color: Colors.grey)));

                                final records = snapshot.data!.docs;

                                return ListView.separated(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  itemCount: records.length,
                                  separatorBuilder: (context, index) => Divider(color: isDark ? Colors.white10 : Colors.black12),
                                  itemBuilder: (context, index) {
                                    final doc = records[index];
                                    final data = doc.data() as Map<String, dynamic>;

                                    final String poNumber = data['poNumber'] ?? 'PO-Unknown';
                                    final String itemName = data['itemName'] ?? 'Unknown Item';
                                    final String supplier = data['supplier'] ?? 'Unknown Supplier';
                                    final double qty = (data['qty'] ?? 0.0).toDouble();
                                    final double cost = (data['grandTotal'] ?? 0.0).toDouble();
                                    final String status = data['status'] ?? 'Ordered';
                                    final double landedCost = (data['landedCostPerUnit'] ?? 0.0).toDouble();

                                    String expectedDateStr = 'TBD';
                                    if (data['purchaseDate'] != null) {
                                      DateTime pDate = (data['purchaseDate'] as Timestamp).toDate();
                                      expectedDateStr = DateFormat('yyyy-MM-dd').format(pDate.add(const Duration(days: 7)));
                                    }

                                    Color statusColor = Colors.orangeAccent;
                                    IconData statusIcon = Icons.local_shipping_rounded;
                                    if (status == 'Received') { statusColor = Colors.green; statusIcon = Icons.check_circle_rounded; }
                                    else if (status == 'Cancelled') { statusColor = Colors.redAccent; statusIcon = Icons.cancel_rounded; }

                                    return ListTile(
                                      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                                      leading: CircleAvatar(
                                        radius: 25,
                                        backgroundColor: statusColor.withAlpha(20),
                                        child: Icon(statusIcon, color: statusColor),
                                      ),
                                      title: Row(
                                        children: [
                                          Text('$poNumber • $itemName', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 15)),
                                          const SizedBox(width: 8),
                                          if (status == 'Received')
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(color: primaryGold.withAlpha(40), borderRadius: BorderRadius.circular(4)),
                                              child: Text('Landed: ${currencyFormat.format(landedCost)}/unit', style: TextStyle(color: primaryGold, fontSize: 10, fontWeight: FontWeight.bold)),
                                            )
                                        ],
                                      ),
                                      subtitle: Padding(
                                        padding: const EdgeInsets.only(top: 6.0),
                                        child: Text('Supplier: $supplier  |  Qty: $qty  |  Total: ${currencyFormat.format(cost)}\nExpected: $expectedDateStr', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontWeight: FontWeight.w500, height: 1.4)),
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                            decoration: BoxDecoration(color: statusColor.withAlpha(20), borderRadius: BorderRadius.circular(20), border: Border.all(color: statusColor.withAlpha(50))),
                                            child: DropdownButtonHideUnderline(
                                              child: DropdownButton<String>(
                                                value: status,
                                                dropdownColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                                                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 13),
                                                icon: Icon(Icons.arrow_drop_down, color: statusColor),
                                                items: ['Ordered', 'Received', 'Cancelled'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                                                onChanged: (newStatus) {
                                                  if (newStatus != null && newStatus != status) {
                                                    _updateStatus(doc.id, newStatus);
                                                  }
                                                },
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                                            tooltip: 'Delete Purchase Order',
                                            onPressed: () => _deletePurchaseOrder(doc.id),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceTypeChip(String label, IconData icon, bool isDark, Color gold) {
    bool isSelected = _sourceType == label;
    return InkWell(
      onTap: () => setState(() {
        _sourceType = label;
        _calculateCosts();
      }),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? gold : Colors.transparent,
          border: Border.all(color: isSelected ? gold : (isDark ? Colors.white24 : Colors.black26)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.black : (isDark ? Colors.white70 : Colors.black54)),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.black : (isDark ? Colors.white70 : Colors.black54))),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, bool isDark, {bool isNumber = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 14),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 12),
        prefixIcon: Icon(icon, color: isDark ? Colors.white54 : Colors.black54, size: 20),
        filled: true,
        fillColor: isDark ? const Color(0xFF1A1A1A) : Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFD4AF37))),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
      validator: (val) {
        if (val == null || val.isEmpty) return 'Required field';
        return null;
      },
    );
  }
}