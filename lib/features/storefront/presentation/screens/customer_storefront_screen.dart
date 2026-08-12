// lib/features/storefront/presentation/screens/customer_storefront_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:ui';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import '../../../../core/widgets/app_logo.dart';

class CustomerStorefrontScreen extends StatefulWidget {
  const CustomerStorefrontScreen({super.key});

  @override
  State<CustomerStorefrontScreen> createState() =>
      _CustomerStorefrontScreenState();
}

class _CustomerStorefrontScreenState extends State<CustomerStorefrontScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey _productsKey = GlobalKey();

  final List<Map<String, dynamic>> _cart = [];
  final List<String> _favorites = []; // 🔴 අලුත්: Favorites (Wishlist) එක සේව් කරන තැන

  bool _isProcessing = false;
  String _selectedCategory = 'All';
  String _searchQuery = '';

  String _lang = 'EN';

  final double _freeDeliveryThreshold = 10000.0;
  String _selectedDistrict = 'Colombo';
  final Map<String, double> _deliveryRates = {
    'Colombo': 300.0,
    'Gampaha / Kalutara': 350.0,
    'Kandy / Galle': 400.0,
    'Other Districts': 450.0,
  };

  bool _isAiChatOpen = false;
  final TextEditingController _aiChatCtrl = TextEditingController();
  final ScrollController _chatScrollCtrl = ScrollController();
  bool _isAiTyping = false;

  final List<Map<String, String>> _chatMessages = [
    {
      'sender': 'ai',
      'text':
      'ආයුබෝවන්! මම Zinga AI Assistant ✨. ඔබට අවශ්‍ය කුමන ස්වභාවික නිෂ්පාදනයද? (Hello! What natural wellness product are you looking for?)'
    }
  ];

  void _toggleLanguage() {
    setState(() {
      if (_lang == 'EN') {
        _lang = 'SI';
      } else if (_lang == 'SI') {
        _lang = 'TA';
      } else {
        _lang = 'EN';
      }
    });
  }

  String _t(String en, String si, String ta) {
    if (_lang == 'SI') return si;
    if (_lang == 'TA') return ta;
    return en;
  }

  void _sendAiMessage() {
    if (_aiChatCtrl.text.trim().isEmpty) return;

    String userText = _aiChatCtrl.text.trim();
    setState(() {
      _chatMessages.add({'sender': 'user', 'text': userText});
      _aiChatCtrl.clear();
      _isAiTyping = true;
    });

    _scrollToBottom();

    Future.delayed(const Duration(milliseconds: 1500), () {
      String aiResponse = _getSmartAiResponse(userText.toLowerCase());
      setState(() {
        _chatMessages.add({'sender': 'ai', 'text': aiResponse});
        _isAiTyping = false;
      });
      _scrollToBottom();
    });
  }

  String _getSmartAiResponse(String text) {
    if (text.contains('ginger') || text.contains('ඉඟුරු')) {
      return 'Zinga Natural Ginger Powder එකෙන් ඔබට පට්ටම රස Herbal Tea එකක් හදාගන්න පුළුවන්! ☕ මේකට අපේ "Zinga Premium Cinnamon Powder" (කුරුඳු කුඩු) ටිකකුත් දැම්මොත් තවත් ගුණයි, රසයි. මම ඒ දෙකම කරත්තයට දාන්නද? 🌿';
    } else if (text.contains('tea') || text.contains('තේ')) {
      return 'අපේ "Zinga Premium Herbal Tea" එක දවසේ මහන්සිය නිවාගන්න කියාපු පානයක්. මේකත් එක්ක කන්න අපේ "Zinga Healthy Seeds Mix" එකත් මාරම ගැළපෙනවා! පරීක්ෂා කරලා බලන්න. ✨';
    } else if (text.contains('price') || text.contains('මිල')) {
      return 'අපේ නිෂ්පාදන වල මිල ගණන් රු. 500 සිට ආරම්භ වෙනවා. ඔබට අවශ්‍ය නිෂ්පාදනයේ නම කිව්වොත් මම මිල කියන්නම්! 🛒';
    } else {
      return 'Zinga හි අප සතුව 100% ස්වභාවික කුළුබඩු, තේ, සහ සුවතා නිෂ්පාදන තියෙනවා. ඔබට විශේෂයෙන් අවශ්‍ය මොන වගේ දේකටද? 🌿';
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_chatScrollCtrl.hasClients) {
        _chatScrollCtrl.animateTo(
          _chatScrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // 🔴 අලුත්: Favorite එක Toggle කරන Function එක
  void _toggleFavorite(String productId) {
    setState(() {
      if (_favorites.contains(productId)) {
        _favorites.remove(productId);
      } else {
        _favorites.add(productId);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _favorites.contains(productId)
              ? _t('Added to Favorites ❤️', 'කැමතිම ලැයිස්තුවට එක් කළා ❤️', 'விருப்பங்களில் சேர்க்கப்பட்டது ❤️')
              : _t('Removed from Favorites', 'ලැයිස්තුවෙන් ඉවත් කළා', 'அகற்றப்பட்டது'),
        ),
        backgroundColor: Colors.pinkAccent,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _addToCart(Map<String, dynamic> product, {bool showPopup = true}) {
    setState(() {
      int index = _cart.indexWhere((item) => item['id'] == product['id']);
      if (index != -1) {
        _cart[index]['qty']++;
      } else {
        _cart.add({...product, 'qty': 1});
      }
    });

    if (showPopup) {
      _showCrossSellPopup(product);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t('Item added to cart!', 'කරත්තයට එකතු කළා!', 'பொருள் கூடையில் சேர்க்கப்பட்டது!'),
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _removeFromCart(int index) {
    setState(() {
      if (_cart[index]['qty'] > 1) {
        _cart[index]['qty']--;
      } else {
        _cart.removeAt(index);
      }
    });
  }

  Future<void> _openWhatsApp() async {
    final Uri url = Uri.parse(
        'https://wa.me/94716047714?text=Hello%20Zinga%20Products!%20I%20would%20like%20to%20know%20more.');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _t('Could not open WhatsApp', 'WhatsApp විවෘත කළ නොහැක', 'WhatsApp ஐ திறக்க முடியவில்லை'),
            ),
          ),
        );
      }
    }
  }

  void _scrollToProducts() {
    Scrollable.ensureVisible(
      _productsKey.currentContext!,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    );
  }

  // 🔴 අලුත්: සම්පූර්ණ Checkout Form එක (Name, Address, Payment Method එක්ක)
  Future<void> _processCheckout(double finalAmount, double deliveryFee) async {
    if (_cart.isEmpty) return;

    Map<String, dynamic>? checkoutData = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        String inputName = '';
        String inputPhone = '';
        String inputAddress = '';
        String paymentMethod = 'COD'; // Default Payment Method

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                _t('Checkout Details 🛒', 'මිලදී ගැනීමේ විස්තර 🛒', 'புதுப்பிப்பு விவரங்கள் 🛒'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        decoration: InputDecoration(
                          labelText: _t('Full Name', 'සම්පූර්ණ නම', 'முழு பெயர்'),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                          prefixIcon: const Icon(Icons.person),
                        ),
                        onChanged: (val) => inputName = val,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: _t('Phone Number', 'දුරකථන අංකය', 'தொலைபேசி எண்'),
                          hintText: '07X XXX XXXX',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                          prefixIcon: const Icon(Icons.phone),
                        ),
                        onChanged: (val) => inputPhone = val,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: _t('Delivery Address', 'බෙදාහරින ලිපිනය', 'விநியோக முகவரி'),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10)),
                          prefixIcon: const Icon(Icons.location_on),
                        ),
                        onChanged: (val) => inputAddress = val,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _t('Payment Method 💳', 'ගෙවීම් ක්‍රමය 💳', 'கட்டண முறை 💳'),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),

                      // Payment Methods Radio Buttons
                      RadioListTile<String>(
                        title: Text(
                          _t('Cash on Delivery (COD)', 'භාණ්ඩ ලැබුණු පසු ගෙවීම (COD)', 'கேஷ் ஆன் டெலிவரி'),
                        ),
                        value: 'COD',
                        groupValue: paymentMethod,
                        activeColor: const Color(0xFF0F3E21),
                        onChanged: (val) =>
                            setDialogState(() => paymentMethod = val!),
                      ),
                      RadioListTile<String>(
                        title: Text(
                          _t('Bank Transfer', 'බැංකු තැන්පතු', 'வங்கி பரிமாற்றம்'),
                        ),
                        value: 'Bank Transfer',
                        groupValue: paymentMethod,
                        activeColor: const Color(0xFF0F3E21),
                        onChanged: (val) =>
                            setDialogState(() => paymentMethod = val!),
                      ),

                      // Bank Transfer Details Display
                      if (paymentMethod == 'Bank Transfer')
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withAlpha(20),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: Colors.blue.withAlpha(50)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _t('Bank Details:', 'බැංකු විස්තර:', 'வங்கி விவரங்கள்:'),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Bank: Commercial Bank (BOC)\nAcc No: 1234 5678 9012\nName: Zinga Products',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _t(
                                    'Please transfer the amount and send the slip to our WhatsApp (071 604 7714) with your Name.',
                                    'කරුණාකර මුදල් තැන්පත් කර රිසිට්පත ඔබේ නමත් සමග අපගේ WhatsApp අංකයට (071 604 7714) එවන්න.',
                                    'தயவுசெய்து பணத்தை மாற்றி ரசீதை எங்கள் WhatsApp க்கு அனுப்பவும்.'),
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.black54),
                              ),
                            ],
                          ),
                        )
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, null),
                  child: Text(
                    _t('Cancel', 'අවලංගු කරන්න', 'ரத்து செய்'),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F3E21),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                  onPressed: () {
                    if (inputName.isEmpty ||
                        inputPhone.isEmpty ||
                        inputAddress.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please fill all details! ⚠️'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }
                    Navigator.pop(context, {
                      'name': inputName,
                      'phone': inputPhone,
                      'address': inputAddress,
                      'paymentMethod': paymentMethod
                    });
                  },
                  child: Text(
                    _t('Confirm Order', 'තහවුරු කරන්න', 'உறுதிப்படுத்து'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (checkoutData == null) return;

    setState(() => _isProcessing = true);
    double subTotal = _cart.fold(
        0, (sum, item) => sum + ((item['price'] as double) * (item['qty'] as int)));

    try {
      await FirebaseFirestore.instance.collection('orders').add({
        'customerName': checkoutData['name'],
        'phone': checkoutData['phone'],
        'address': '${checkoutData['address']} (District: $_selectedDistrict)',
        'paymentMethod': checkoutData['paymentMethod'], // 🔴 Payment Method එක සේව් වෙනවා
        'items': _cart,
        'subTotal': subTotal,
        'deliveryFee': deliveryFee,
        'totalAmount': finalAmount,
        'status': 'Pending',
        'orderType': 'Web',
        'orderDate': FieldValue.serverTimestamp(),
      });

      setState(() {
        _cart.clear();
        _isProcessing = false;
      });
      if (mounted) {
        Navigator.pop(context); // Close Drawer
        _showSuccessDialog(checkoutData['paymentMethod']);
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error placing order: $e'),
            backgroundColor: Colors.red),
      );
    }
  }

  void _showSuccessDialog(String paymentMethod) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24)),
        title: const Icon(Icons.verified_rounded,
            color: Colors.green, size: 80),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _t('Order Successful! 🎉', 'ඇණවුම සාර්ථකයි! 🎉', 'ஆர்டர் வெற்றிகரமாக முடிந்தது! 🎉'),
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              _t(
                  'Thank you for choosing Zinga Products. Our sales team will contact you shortly.',
                  'Zinga නිෂ්පාදන තෝරාගත්තාට ස්තූතියි. අපගේ විකුණුම් කණ්ඩායම ඔබව ඉක්මනින් අමතනු ඇත.',
                  'Zinga தயாரிப்புகளைத் தேர்ந்தெடுத்ததற்கு நன்றி. எங்கள் விற்பனைக் குழு விரைவில் உங்களைத் தொடர்பு கொள்ளும்.'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, height: 1.5),
            ),

            // 🔴 Bank Transfer කළ අයට Slip එක යවන්න බොත්තමක් දෙනවා
            if (paymentMethod == 'Bank Transfer') ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      _t(
                          'Please send your bank slip via WhatsApp to confirm the order.',
                          'කරුණාකර ඇණවුම තහවුරු කිරීමට බැංකු රිසිට්පත WhatsApp කරන්න.',
                          'கணக்கு ரசீதை WhatsApp மூலம் அனுப்பவும்.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.deepOrange,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366),
                          foregroundColor: Colors.white),
                      onPressed: _openWhatsApp,
                      icon: const Icon(Icons.upload_file_rounded),
                      label: Text(_t('Send Slip (WhatsApp)', 'රිසිට්පත යවන්න', 'ரசீதை அனுப்பவும்')),
                    )
                  ],
                ),
              )
            ]
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F3E21),
                padding: const EdgeInsets.symmetric(
                    horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              onPressed: () => Navigator.pop(context),
              child: Text(
                _t('Continue Shopping', 'තවදුරටත් මිලදී ගන්න', 'தொடர்ந்து வாங்கவும்'),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
    );
  }

  void _showTrackingModal() {
    String searchPhone = '';
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              backgroundColor: Colors.white,
              child: Container(
                width: 500,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _t('Track Your Order 📦', 'ඔබේ ඇණවුම ලුහුබඳින්න 📦', 'உங்கள் ஆர்டரைக் கண்காணிக்கவும் 📦'),
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F3E21)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _t(
                          'Enter your mobile number to view points & orders.',
                          'ඔබේ ජංගම දුරකථන අංකය ඇතුළත් කරන්න.',
                          'உங்கள் மொபைல் எண்ணை உள்ளிடவும்.'),
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      keyboardType: TextInputType.phone,
                      onChanged: (val) =>
                          setModalState(() => searchPhone = val.trim()),
                      decoration: InputDecoration(
                        hintText: '07X XXX XXXX',
                        prefixIcon: const Icon(Icons.phone_android_rounded,
                            color: Color(0xFFD4AF37)),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (searchPhone.length >= 9) ...[
                      FutureBuilder<QuerySnapshot>(
                        future: FirebaseFirestore.instance
                            .collection('customers')
                            .where('phone', isEqualTo: searchPhone)
                            .get(),
                        builder: (context, custSnapshot) {
                          if (custSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const LinearProgressIndicator(
                                color: Color(0xFFD4AF37));
                          }
                          int points = 0;
                          if (custSnapshot.hasData &&
                              custSnapshot.data!.docs.isNotEmpty) {
                            points =
                                custSnapshot.data!.docs.first['points'] ?? 0;
                          }
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD4AF37).withAlpha(30),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: const Color(0xFFD4AF37)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _t('🌟 Loyalty Points:', '🌟 ඔබේ ලකුණු:', '🌟 உங்கள் புள்ளிகள்:'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                Text(
                                  '$points Pts',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18,
                                      color: Color(0xFF0F3E21)),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 200,
                        child: StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('orders')
                              .where('phone', isEqualTo: searchPhone)
                              .orderBy('orderDate', descending: true)
                              .limit(5)
                              .snapshots(),
                          builder: (context, orderSnapshot) {
                            if (orderSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }
                            if (!orderSnapshot.hasData ||
                                orderSnapshot.data!.docs.isEmpty) {
                              return Center(
                                child: Text('No recent orders found.',
                                    style: const TextStyle(
                                        color: Colors.grey)),
                              );
                            }

                            return ListView.builder(
                              itemCount: orderSnapshot.data!.docs.length,
                              itemBuilder: (context, index) {
                                final order = orderSnapshot.data!.docs[index]
                                    .data() as Map<String, dynamic>;
                                String status = order['status'] ?? 'Pending';
                                Timestamp? ts = order['orderDate'];
                                String date = ts != null
                                    ? DateFormat('MMM dd, yyyy')
                                    .format(ts.toDate())
                                    : 'N/A';
                                Color statusColor = status == 'Delivered'
                                    ? Colors.green
                                    : (status == 'Processing'
                                    ? Colors.orange
                                    : Colors.blueAccent);

                                return Card(
                                  elevation: 0,
                                  color: Colors.grey.shade50,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                          color: Colors.grey.shade200)),
                                  child: ListTile(
                                    leading: Icon(
                                        Icons.local_shipping_rounded,
                                        color: statusColor),
                                    title: Text(
                                        'Order: Rs. ${order['totalAmount']}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    subtitle: Text(date,
                                        style: const TextStyle(fontSize: 12)),
                                    trailing: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                          color: statusColor.withAlpha(30),
                                          borderRadius:
                                          BorderRadius.circular(20)),
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                            color: statusColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade200,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        _t('Close', 'වසන්න', 'மூடு'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showCrossSellPopup(Map<String, dynamic> addedProduct) {
    final isMobile = MediaQuery.of(context).size.width < 900;
    final primaryGold = const Color(0xFFD4AF37);
    final darkGreen = const Color(0xFF0F3E21);

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.7),
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(isMobile ? 16 : 60),
          child: Container(
            width: isMobile ? double.infinity : 600,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: Colors.green, size: 60),
                const SizedBox(height: 12),
                Text(
                  _t('Successfully added to cart!', 'සාර්ථකව කරත්තයට එකතු කළා!', 'வெற்றிகரமாக கூடையில் சேர்க்கப்பட்டது!'),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  _t('Thank you for trusting Zinga Products! 🌿', 'Zinga කෙරෙහි තැබූ විශ්වාසයට ස්තූතියි! 🌿', 'Zinga மீது நம்பிக்கை வைத்ததற்கு நன்றி! 🌿'),
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _t('You might also like...', 'ඔබ මේවාටත් කැමති විය හැක...', 'நீங்கள் இவற்றையும் விரும்பலாம்...'),
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.black87),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 160,
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('products')
                        .limit(5)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return Center(
                            child: CircularProgressIndicator(
                                color: primaryGold));
                      }
                      if (!snapshot.hasData) return const SizedBox();

                      final crossSellProducts = snapshot.data!.docs
                          .where((doc) => doc.id != addedProduct['id'])
                          .toList();

                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: crossSellProducts.length,
                        itemBuilder: (context, index) {
                          final doc = crossSellProducts[index];
                          final prod =
                          doc.data() as Map<String, dynamic>;
                          double pPrice =
                              double.tryParse(prod['price'].toString()) ??
                                  0.0;

                          return Container(
                            width: 120,
                            margin: const EdgeInsets.only(right: 16),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: Colors.grey.shade200)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Image.network(
                                      prod['image'] ?? '',
                                      fit: BoxFit.contain),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  prod['name'] ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Rs. ${pPrice.toStringAsFixed(0)}',
                                  style: TextStyle(
                                      color: primaryGold,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: double.infinity,
                                  height: 28,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: darkGreen,
                                        padding: EdgeInsets.zero,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(8))),
                                    onPressed: () {
                                      _addToCart({
                                        'id': doc.id,
                                        'name': prod['name'],
                                        'price': pPrice,
                                        'image': prod['image']
                                      }, showPopup: false);
                                    },
                                    child: Text(
                                      _t('Add', 'එකතු කරන්න', 'சேர்க்க'),
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(color: darkGreen),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16))),
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          _t('Continue', 'දිගටම රැඳෙන්න', 'தொடரவும்'),
                          style: TextStyle(
                              color: darkGreen,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGold,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16))),
                        onPressed: () {
                          Navigator.pop(context);
                          _scaffoldKey.currentState?.openEndDrawer();
                        },
                        child: Text(
                          _t('View Cart', 'කරත්තය බලන්න', 'கூடையைக் காண்க'),
                          style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }

  void _showProductDetailsPopup(String docId, Map<String, dynamic> prod,
      double price, String displayPrice) {
    final isMobile = MediaQuery.of(context).size.width < 900;
    final primaryGold = const Color(0xFFD4AF37);
    final darkGreen = const Color(0xFF0F3E21);

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.6),
      transitionDuration: const Duration(milliseconds: 500),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(isMobile ? 16 : 60),
          child: Container(
            width: isMobile ? double.infinity : 800,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withAlpha(50),
                      blurRadius: 20,
                      spreadRadius: 5)
                ]),
            child: isMobile
                ? SingleChildScrollView(
                child: _buildPopupContent(docId, prod, price,
                    displayPrice, isMobile, primaryGold, darkGreen))
                : _buildPopupContent(docId, prod, price, displayPrice,
                isMobile, primaryGold, darkGreen),
          ),
        );
      },
    );
  }

  Widget _buildPopupContent(String docId, Map<String, dynamic> prod,
      double price, String displayPrice, bool isMobile, Color gold, Color green) {
    String finalDesc =
    (prod['description'] ?? '').toString().trim().isNotEmpty
        ? prod['description']
        : _t('Experience the pure, natural goodness of Sri Lanka with Zinga.', 'Zinga සමඟ ශ්‍රී ලංකාවේ පිරිසිදු, ස්වභාවික ගුණය අත්විඳින්න.', 'Zinga உடன் இலங்கையின் தூய்மையான, இயற்கையான நன்மைகளை அனுபவியுங்கள்.');

    final imageWidget = Container(
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Image.network(
        prod['image'] ?? '',
        fit: BoxFit.contain,
        width: double.infinity,
        height: isMobile ? 300 : double.infinity,
        errorBuilder: (c, e, s) => Container(
            color: Colors.grey.shade50,
            child: const Icon(Icons.spa_rounded,
                color: Colors.grey, size: 80)),
      ),
    );

    final detailsWidget = Padding(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                    color: gold.withAlpha(30),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: gold.withAlpha(100))),
                child: Text(
                    prod['category'] ??
                        _t('Premium Product', 'උසස් නිෂ්පාදනයක්', 'உயர்தர தயாரிப்பு'),
                    style: TextStyle(
                        color: green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              Row(
                  children: List.generate(
                      5,
                          (index) => const Icon(Icons.star_rounded,
                          color: Colors.amber, size: 20)))
            ],
          ),
          const SizedBox(height: 20),
          Text(
            prod['name'] ?? 'Zinga Product',
            style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
                height: 1.1),
          ),
          const SizedBox(height: 12),
          Text(
            displayPrice,
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.w900, color: gold),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          Text(
            _t('Description', 'විස්තරය', 'விளக்கம்'),
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87),
          ),
          const SizedBox(height: 8),
          Text(
            finalDesc,
            style: TextStyle(
                fontSize: 15, color: Colors.grey.shade700, height: 1.6),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 5),
              onPressed: () {
                Navigator.pop(context);
                _addToCart({
                  'id': docId,
                  'name': prod['name'],
                  'price': price,
                  'image': prod['image']
                }, showPopup: true);
              },
              icon: const Icon(Icons.shopping_cart_rounded),
              label: Text(
                _t('Add to Cart', 'කරත්තයට දාන්න', 'கூடையில் சேர்'),
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2),
              ),
            ),
          )
        ],
      ),
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(children: [
            imageWidget,
            Positioned(
              top: 16,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close_rounded,
                    color: Colors.black54, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            )
          ]),
          detailsWidget,
        ],
      );
    } else {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 4, child: imageWidget),
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                detailsWidget,
                Positioned(
                  top: 16,
                  right: 16,
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: Colors.black54, size: 30),
                    onPressed: () => Navigator.pop(context),
                  ),
                )
              ],
            ),
          ),
        ],
      );
    }
  }

  Widget _buildShimmerLoading(bool isMobile) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isMobile ? 2 : 4,
          crossAxisSpacing: 24,
          mainAxisSpacing: 32,
          childAspectRatio: isMobile ? 0.55 : 0.60),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20))),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(width: 80, height: 12, color: Colors.white),
                      const SizedBox(height: 12),
                      Container(
                          width: double.infinity,
                          height: 18,
                          color: Colors.white),
                      const SizedBox(height: 16),
                      Container(width: 120, height: 24, color: Colors.white)
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryGold = const Color(0xFFD4AF37);
    final Color darkGreen = const Color(0xFF0F3E21);
    final isMobile = MediaQuery.of(context).size.width < 900;

    double subTotal = _cart.fold(
        0, (sum, item) => sum + ((item['price'] as double) * (item['qty'] as int)));
    int cartItemsCount =
    _cart.fold(0, (sum, item) => sum + (item['qty'] as int));

    bool isFreeDelivery = subTotal >= _freeDeliveryThreshold;
    double deliveryFee =
    isFreeDelivery ? 0.0 : _deliveryRates[_selectedDistrict]!;
    double grandTotal = subTotal + deliveryFee;
    double amountToFreeDelivery = _freeDeliveryThreshold - subTotal;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF4F6F8),

      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!_isAiChatOpen)
            FloatingActionButton.extended(
              heroTag: 'ai_chat',
              onPressed: () => setState(() => _isAiChatOpen = true),
              backgroundColor: primaryGold,
              elevation: 8,
              icon: const Icon(Icons.auto_awesome, color: Colors.black),
              label: const Text(
                'Ask Zinga AI ✨',
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ),
          const SizedBox(height: 16),
          FloatingActionButton.extended(
            heroTag: 'whatsapp_chat',
            onPressed: _openWhatsApp,
            backgroundColor: const Color(0xFF25D366),
            icon: const Icon(Icons.chat_rounded, color: Colors.white),
            label: Text(
              _t('Chat with us', 'අපට කතා කරන්න', 'எங்களுடன் பேசுங்கள்'),
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),

      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 10,
        toolbarHeight: 90,
        title: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: primaryGold.withAlpha(50), blurRadius: 15)
                  ]),
              child: const AppLogo(height: 55),
            ),
            const SizedBox(width: 16),
            if (!isMobile)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'ZINGA PRODUCTS',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 24,
                        letterSpacing: 2.0),
                  ),
                  Text(
                    'BY CNS HEALTHY EXPERTS',
                    style: TextStyle(
                        color: primaryGold,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3.0),
                  ),
                ],
              ),
          ],
        ),
        actions: [
          Center(
            child: InkWell(
              onTap: _toggleLanguage,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                    color: primaryGold.withAlpha(40),
                    border: Border.all(color: primaryGold),
                    borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    Icon(Icons.language_rounded,
                        color: primaryGold, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      _lang == 'EN'
                          ? 'English'
                          : _lang == 'SI'
                          ? 'සිංහල'
                          : 'தமிழ்',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14),
                    )
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Center(
            child: InkWell(
              onTap: _showTrackingModal,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                    color: Colors.white.withAlpha(20),
                    border: Border.all(color: Colors.white54),
                    borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    const Icon(Icons.local_shipping_outlined,
                        color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      _t('Track Order', 'ලුහුබඳින්න', 'கண்காணிக்கவும்'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14),
                    )
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined,
                    color: Colors.white, size: 30),
                onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
              ),
              if (cartItemsCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: primaryGold,
                        shape: BoxShape.circle,
                        border: Border.all(color: darkGreen, width: 2)),
                    child: Text(
                      '$cartItemsCount',
                      style: const TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                )
            ],
          ),
          const SizedBox(width: 24),
        ],
      ),

      endDrawer: Drawer(
        child: Container(
          color: Colors.white,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: darkGreen),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _t('Your Cart 🛍️', 'ඔබේ කරත්තය 🛍️', 'உங்கள் கூடை 🛍️'),
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    )
                  ],
                ),
              ),
              if (_cart.isNotEmpty)
                Container(
                  color: isFreeDelivery
                      ? Colors.green.withAlpha(20)
                      : primaryGold.withAlpha(20),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                              isFreeDelivery
                                  ? Icons.celebration_rounded
                                  : Icons.local_shipping_rounded,
                              color: isFreeDelivery
                                  ? Colors.green
                                  : darkGreen,
                              size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isFreeDelivery
                                  ? _t('You unlocked FREE Delivery! 🎉', 'ඔබට නොමිලේ ප්‍රවාහන පහසුකම හිමිවුණා! 🎉', 'நீங்கள் இலவச விநியோகத்தை பெற்றுள்ளீர்கள்! 🎉')
                                  : _t('Add Rs. ${amountToFreeDelivery.toStringAsFixed(0)} more for FREE Delivery!', 'නොමිලේ ප්‍රවාහනය සඳහා තව රු. ${amountToFreeDelivery.toStringAsFixed(0)} එකතු කරන්න!', 'இலவச விநியோகத்திற்கு மேலும் ரூ. ${amountToFreeDelivery.toStringAsFixed(0)} சேர்க்கவும்!'),
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: isFreeDelivery
                                      ? Colors.green
                                      : darkGreen),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: isFreeDelivery
                              ? 1.0
                              : (subTotal / _freeDeliveryThreshold),
                          backgroundColor: Colors.grey.shade300,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              isFreeDelivery ? Colors.green : primaryGold),
                          minHeight: 6,
                        ),
                      )
                    ],
                  ),
                ),
              Expanded(
                child: _cart.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_bag_outlined,
                          size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text(
                        _t('Your cart is empty!', 'ඔබේ කරත්තය හිස්!', 'உங்கள் கூடை காலியாக உள்ளது!'),
                        style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 16),
                      )
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  itemCount: _cart.length,
                  itemBuilder: (context, index) {
                    final item = _cart[index];
                    return ListTile(
                      leading: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.grey.shade200)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(item['image'] ?? '',
                              fit: BoxFit.contain),
                        ),
                      ),
                      title: Text(
                        item['name'],
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                      ),
                      subtitle: Text(
                        'Rs. ${item['price']} x ${item['qty']}',
                        style: TextStyle(
                            color: primaryGold,
                            fontWeight: FontWeight.bold),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.redAccent),
                        onPressed: () => _removeFromCart(index),
                      ),
                    );
                  },
                ),
              ),
              if (_cart.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 20,
                          offset: const Offset(0, -10))
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            _t('Deliver to: ', 'බෙදාහරින ප්‍රදේශය: ', 'விநியோக இடம்: '),
                            style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _selectedDistrict,
                              style: TextStyle(
                                  color: darkGreen,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12),
                              items: _deliveryRates.keys
                                  .map((String value) {
                                return DropdownMenuItem<String>(
                                    value: value, child: Text(value));
                              }).toList(),
                              onChanged: (newValue) =>
                                  setState(() => _selectedDistrict = newValue!),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _t('Sub Total', 'එකතුව', 'உப மொத்தம்'),
                            style: const TextStyle(
                                fontSize: 14, color: Colors.black54),
                          ),
                          Text(
                            'Rs. ${subTotal.toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold),
                          )
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _t('Delivery Fee', 'ප්‍රවාහන ගාස්තුව', 'விநியோக கட்டணம்'),
                            style: const TextStyle(
                                fontSize: 14, color: Colors.black54),
                          ),
                          Text(
                            isFreeDelivery
                                ? _t('FREE', 'නොමිලේ', 'இலவசம்')
                                : 'Rs. ${deliveryFee.toStringAsFixed(0)}',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isFreeDelivery
                                    ? Colors.green
                                    : Colors.black87),
                          )
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _t('Grand Total:', 'මුළු එකතුව:', 'மொத்தம்:'),
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87),
                          ),
                          Text(
                            'Rs. ${grandTotal.toStringAsFixed(0)}',
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: darkGreen),
                          )
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGold,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                          onPressed: _isProcessing
                              ? null
                              : () => _processCheckout(grandTotal, deliveryFee),
                          child: _isProcessing
                              ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.black),
                          )
                              : Text(
                            _t('Checkout Now', 'මිලදී ගන්න', 'இப்போதே செக்அவுட் செய்'),
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
            ],
          ),
        ),
      ),

      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // Hero Banner
                Container(
                  width: double.infinity,
                  height: isMobile ? 450 : 550,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(
                          'https://res.cloudinary.com/dbusjlwse/image/upload/v1786209593/un6igzhmoydrvnn1lsyt.png'),
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black.withAlpha(180), Colors.transparent],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 24, horizontal: 40),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(20),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                    color: Colors.white.withAlpha(40)),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    _t('100% NATURAL SRI LANKAN GOODNESS',
                                        '100% ක්ම ස්වභාවික දේශීය නිෂ්පාදන',
                                        '100% இயற்கையான இலங்கை தயாரிப்புகள்'),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 2),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryGold,
                                      foregroundColor: Colors.black,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 40, vertical: 20),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(30)),
                                      elevation: 5,
                                    ),
                                    onPressed: _scrollToProducts,
                                    child: Text(
                                      _t('EXPLORE COLLECTION',
                                          'නිෂ්පාදන පෙළ බලන්න',
                                          'தயாரிப்புகளைக் காண்க'),
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.5),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),

                // Trust Banner
                Container(
                  width: double.infinity,
                  color: primaryGold.withAlpha(30),
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Wrap(
                    alignment: WrapAlignment.spaceEvenly,
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      _buildTrustItem(Icons.energy_savings_leaf_rounded,
                          _t('100% Natural', '100% ස්වභාවිකයි', '100% இயற்கையானது'),
                          darkGreen),
                      _buildTrustItem(Icons.verified_rounded,
                          _t('Premium Quality', 'උසස්ම තත්ත්වය', 'உயர்தர தரம்'),
                          darkGreen),
                      _buildTrustItem(Icons.local_shipping_rounded,
                          _t('Islandwide Delivery', 'දිවයින පුරා බෙදාහැරීම', 'நாடு முழுவதும் விநியோகம்'),
                          darkGreen),
                      _buildTrustItem(Icons.spa_rounded,
                          _t('Made in Sri Lanka', 'දේශීය නිෂ්පාදනයකි', 'இலங்கையில் தயாரிக்கப்பட்டது'),
                          darkGreen)
                    ],
                  ),
                ),

                // Categories & Product Grid
                Container(
                  key: _productsKey,
                  padding: EdgeInsets.symmetric(
                      vertical: 40, horizontal: isMobile ? 16 : 60),
                  child: Column(
                    children: [
                      Text(
                        _t('DISCOVER OUR RANGE', 'අපගේ නිෂ්පාදන පෙළ',
                            'எங்கள் தயாரிப்புகள்'),
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                            letterSpacing: 1.5),
                      ),
                      Container(
                        width: 60,
                        height: 4,
                        margin: const EdgeInsets.only(top: 12, bottom: 40),
                        decoration: BoxDecoration(
                            color: primaryGold,
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      Container(
                        width: isMobile ? double.infinity : 600,
                        margin: const EdgeInsets.only(bottom: 30),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withAlpha(10),
                                blurRadius: 10)
                          ],
                        ),
                        child: TextField(
                          onChanged: (value) => setState(
                                  () => _searchQuery = value.toLowerCase()),
                          decoration: InputDecoration(
                            hintText: _t(
                                'Search natural products...',
                                'ස්වභාවික නිෂ්පාදන සොයන්න...',
                                'இயற்கை தயாரிப்புகளை தேடுங்கள்...'),
                            prefixIcon: const Icon(Icons.search,
                                color: Colors.grey),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 16),
                          ),
                        ),
                      ),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildCategoryChip(
                              _t('🌟 All', '🌟 සියලුම', '🌟 அனைத்தும்'),
                              'All',
                              darkGreen),
                          _buildCategoryChip(
                              _t('🌿 Herbal & Wellness', '🌿 ඖෂධ සහ සුවතා', '🌿 மூலிகை & ஆரோக்கியம்'),
                              'Herbal & Wellness',
                              darkGreen),
                          _buildCategoryChip(
                              _t('☕ Premium Tea', '☕ ප්‍රිමියම් තේ', '☕ பிரீமியம் தேநீர்'),
                              'Premium Tea Collection',
                              darkGreen),
                          _buildCategoryChip(
                              _t('🥭 Powders', '🥭 ස්වභාවික කුඩු', '🥭 பொடிகள்'),
                              'Natural Foods & Powders',
                              darkGreen),
                          _buildCategoryChip(
                              _t('🌰 Healthy Seeds', '🌰 පෝෂ්‍යදායී ඇට', '🌰 விதைகள் & ஆரோக்கிய உணவுகள்'),
                              'Seeds & Healthy Foods',
                              darkGreen),
                          _buildCategoryChip(
                              _t('✨ Beauty & Wellness', '✨ රූපලාවණ්‍ය', '✨ அழகு & ஆரோக்கியம்'),
                              'Beauty & Wellness',
                              darkGreen)
                        ],
                      ),
                      const SizedBox(height: 40),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('products')
                            .orderBy('addedAt', descending: true)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return _buildShimmerLoading(isMobile);
                          }
                          if (!snapshot.hasData ||
                              snapshot.data!.docs.isEmpty) {
                            return Center(
                              child: Text(
                                _t('Products coming soon! 🌱', 'නිෂ්පාදන ළඟදීම! 🌱', 'தயாரிப்புகள் விரைவில்! 🌱'),
                                style: const TextStyle(
                                    fontSize: 18, color: Colors.grey),
                              ),
                            );
                          }

                          final displayProducts =
                          snapshot.data!.docs.where((doc) {
                            final prod = doc.data() as Map<String, dynamic>;
                            final cat = prod['category'] ?? '';
                            final name =
                            (prod['name'] ?? '').toString().toLowerCase();
                            return (_selectedCategory == 'All' ||
                                cat == _selectedCategory) &&
                                (_searchQuery.isEmpty ||
                                    name.contains(_searchQuery));
                          }).toList();

                          if (displayProducts.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(60.0),
                                child: Column(
                                  children: [
                                    Icon(Icons.search_off_rounded,
                                        size: 80,
                                        color: Colors.grey.shade300),
                                    const SizedBox(height: 16),
                                    Text(
                                      _t(
                                          'No products found matching "$_searchQuery"',
                                          '"$_searchQuery" සඳහා නිෂ්පාදන කිසිවක් හමුවුණේ නැත',
                                          'பொருத்தமான தயாரிப்புகள் எதுவும் காணப்படவில்லை'),
                                      style: const TextStyle(
                                          fontSize: 18,
                                          color: Colors.grey),
                                    )
                                  ],
                                ),
                              ),
                            );
                          }

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isMobile ? 2 : 4,
                              crossAxisSpacing: 24,
                              mainAxisSpacing: 32,
                              childAspectRatio: isMobile ? 0.55 : 0.60,
                            ),
                            itemCount: displayProducts.length,
                            itemBuilder: (context, index) {
                              final doc = displayProducts[index];
                              final prod = doc.data() as Map<String, dynamic>;
                              double productPrice =
                                  double.tryParse(prod['price'].toString()) ??
                                      0.0;
                              String displayPrice = productPrice > 0
                                  ? 'Rs. ${productPrice.toStringAsFixed(0)}'
                                  : _t('Contact for Price', 'මිල දැනගැනීමට අමතන්න', 'விலைக்கு தொடர்பு கொள்ளவும்');
                              bool isFav = _favorites.contains(doc.id); // 🔴 Check if Favorite

                              return HoverProductCard(
                                productData: prod,
                                displayPrice: displayPrice,
                                primaryGold: primaryGold,
                                darkGreen: darkGreen,
                                isBestSeller: index < 3,
                                currentLang: _lang,
                                isFavorite: isFav, // 🔴 Pass Favorite State
                                onFavoriteToggle: () => _toggleFavorite(doc.id), // 🔴 Pass Favorite Toggle
                                onTap: () => _showProductDetailsPopup(
                                    doc.id, prod, productPrice, displayPrice),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // LIVE Zinga Media Section
                Container(
                  width: double.infinity,
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Column(
                    children: [
                      Text(
                        _t('ZINGA MEDIA & COMMUNITY 🎬', 'ZINGA මාධ්‍ය සහ ප්‍රජාව 🎬', 'ZINGA மீடியா & சமூகம் 🎬'),
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                            letterSpacing: 1.5),
                      ),
                      Container(
                        width: 60,
                        height: 4,
                        margin: const EdgeInsets.only(top: 12, bottom: 40),
                        decoration: BoxDecoration(
                            color: primaryGold,
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      SizedBox(
                        height: 250,
                        child: StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('media_assets')
                              .orderBy('uploadedAt', descending: true)
                              .limit(8)
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Center(
                                  child: CircularProgressIndicator(
                                      color: primaryGold));
                            }
                            if (!snapshot.hasData ||
                                snapshot.data!.docs.isEmpty) {
                              return Center(
                                child: Text(
                                  _t('New media & updates coming soon! 🎬', 'නව මාධ්‍ය සහ යාවත්කාලීන ළඟදීම! 🎬', 'புதிய மீடியா மற்றும் புதுப்பிப்புகள் விரைவில்! 🎬'),
                                  style: const TextStyle(
                                      color: Colors.grey),
                                ),
                              );
                            }

                            final mediaDocs = snapshot.data!.docs;

                            return ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.symmetric(
                                  horizontal: isMobile ? 16 : 60),
                              itemCount: mediaDocs.length,
                              itemBuilder: (context, index) {
                                final media = mediaDocs[index].data()
                                as Map<String, dynamic>;
                                String originalUrl = media['url'] ?? '';
                                String format = (media['format'] ?? '')
                                    .toString()
                                    .toLowerCase();
                                String name = media['name'] ?? 'Zinga Media';

                                String thumbnailUrl = originalUrl;
                                if (format == 'mp4' ||
                                    format == 'mov' ||
                                    format == 'avi') {
                                  thumbnailUrl = originalUrl.replaceAll(
                                      RegExp(r'\.[^.]+$'), '.jpg');
                                } else if (format == 'mp3' ||
                                    format == 'wav') {
                                  thumbnailUrl =
                                  'https://images.unsplash.com/photo-1614145121029-83a9f7b68bf4?auto=format&fit=crop&q=80&w=800';
                                } else if (format == 'link') {
                                  thumbnailUrl =
                                  'https://images.unsplash.com/photo-1611162617474-5b21e879e113?auto=format&fit=crop&q=80&w=800';
                                }

                                return _buildLiveVideoCard(
                                    name,
                                    thumbnailUrl,
                                    originalUrl,
                                    format,
                                    primaryGold);
                              },
                            );
                          },
                        ),
                      )
                    ],
                  ),
                ),

                // Official Footer Section
                Container(
                  width: double.infinity,
                  color: darkGreen,
                  padding: const EdgeInsets.symmetric(
                      vertical: 60, horizontal: 24),
                  child: Column(
                    children: [
                      const AppLogo(height: 60),
                      const SizedBox(height: 24),
                      Text(
                        _t(
                            'ZINGA is a Sri Lankan natural wellness brand offering premium products crafted from carefully selected herbs, spices, fruits, seeds and natural ingredients.',
                            'ZINGA යනු ප්‍රවේශමෙන් තෝරාගත් ඖෂධ පැළෑටි, කුළුබඩු, පලතුරු සහ ස්වභාවික අමුද්‍රව්‍ය වලින් සකස් කරන ලද උසස් තත්ත්වයේ නිෂ්පාදන ලබා දෙන දේශීය සුවතා සන්නාමයකි.',
                            'ZINGA என்பது இலங்கையின் இயற்கை ஆரோக்கிய பிராண்டாகும். கவனமாக தேர்ந்தெடுக்கப்பட்ட மூலிகைகள், மசாலாப் பொருட்கள், பழங்கள் மற்றும் இயற்கை மூலப்பொருட்களால் தயாரிக்கப்பட்ட உயர்தர தயாரிப்புகளை வழங்குகிறது.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            height: 1.5),
                      ),
                      const SizedBox(height: 40),
                      const Divider(color: Colors.white24),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 40,
                        runSpacing: 24,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildFooterInfo(
                              Icons.business_rounded,
                              'CNS Healthy Experts (Pvt.) Ltd.',
                              _t('Company Name', 'සමාගම', 'நிறுவனத்தின் பெயர்'),
                              primaryGold),
                          _buildFooterInfo(
                              Icons.phone_rounded,
                              '071 604 7714\n074 131 7714',
                              _t('Call or WhatsApp', 'අමතන්න / WhatsApp', 'அழைக்க / WhatsApp'),
                              primaryGold),
                          _buildFooterInfo(
                              Icons.email_rounded,
                              'info@zingaproducts.com',
                              _t('Email Us', 'විද්‍යුත් තැපෑල', 'மின்னஞ்சல்'),
                              primaryGold)
                        ],
                      ),
                      const SizedBox(height: 40),
                      Text(
                        '© ${DateTime.now().year} Zinga Products. All Rights Reserved.',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),

          // 🔴 ZINGA AI Chat Window (Close කරන්න පුළුවන් විදිහට Responsive කරලා තියෙන්නේ)
          if (_isAiChatOpen)
            Positioned(
              bottom: 90,
              right: 20,
              child: Material(
                elevation: 20,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: isMobile
                      ? MediaQuery.of(context).size.width * 0.9
                      : 350,
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.6,
                    minHeight: 300,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: primaryGold, width: 2),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: darkGreen,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(22)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome,
                                color: Color(0xFFD4AF37), size: 20),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'ZINGA AI ✨',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  color: Colors.white),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () =>
                                  setState(() => _isAiChatOpen = false),
                            )
                          ],
                        ),
                      ),
                      Expanded(
                        child: Container(
                          color: Colors.grey.shade50,
                          child: ListView.builder(
                            controller: _chatScrollCtrl,
                            padding: const EdgeInsets.all(16),
                            itemCount: _chatMessages.length,
                            itemBuilder: (context, index) {
                              bool isAi =
                                  _chatMessages[index]['sender'] == 'ai';
                              return Align(
                                alignment: isAi
                                    ? Alignment.centerLeft
                                    : Alignment.centerRight,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                  constraints: BoxConstraints(
                                      maxWidth: isMobile ? 250 : 260),
                                  decoration: BoxDecoration(
                                    color: isAi
                                        ? Colors.white
                                        : primaryGold.withAlpha(40),
                                    borderRadius: BorderRadius.circular(16)
                                        .copyWith(
                                      bottomLeft: Radius.circular(
                                          isAi ? 0 : 16),
                                      bottomRight: Radius.circular(
                                          isAi ? 16 : 0),
                                    ),
                                    border: Border.all(
                                        color: isAi
                                            ? Colors.grey.shade200
                                            : primaryGold.withAlpha(50)),
                                  ),
                                  child: Text(
                                    _chatMessages[index]['text']!,
                                    style: const TextStyle(
                                        fontSize: 13, height: 1.4),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      if (_isAiTyping)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          alignment: Alignment.centerLeft,
                          child: const Text(
                            'Zinga AI is typing... 💬',
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                                fontStyle: FontStyle.italic),
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(22)),
                          border: Border(
                              top: BorderSide(color: Colors.grey.shade200)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _aiChatCtrl,
                                onSubmitted: (_) => _sendAiMessage(),
                                decoration: InputDecoration(
                                  hintText: 'Type "Ginger" or "Tea"...',
                                  hintStyle: const TextStyle(fontSize: 12),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      borderSide: BorderSide.none),
                                  filled: true,
                                  fillColor: Colors.grey.shade100,
                                  contentPadding:
                                  const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 0),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: _sendAiMessage,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: darkGreen,
                                    shape: BoxShape.circle),
                                child: const Icon(Icons.send_rounded,
                                    color: Colors.white, size: 18),
                              ),
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTrustItem(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 8),
        Text(text,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 14))
      ],
    );
  }

  Widget _buildLiveVideoCard(String title, String thumbnailUrl,
      String originalUrl, String format, Color gold) {
    bool isVideo = format == 'mp4' || format == 'mov';
    bool isAudio = format == 'mp3' || format == 'wav';
    bool isLink = format == 'link';

    return InkWell(
      onTap: () async {
        final Uri url = Uri.parse(originalUrl);
        if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Could not open media link')));
          }
        }
      },
      child: Container(
        width: 300,
        margin: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
              image: NetworkImage(thumbnailUrl), fit: BoxFit.cover),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 10,
                offset: const Offset(0, 5))
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
                colors: [Colors.black.withAlpha(200), Colors.transparent],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Icon(
                    isVideo
                        ? Icons.play_circle_fill_rounded
                        : isAudio
                        ? Icons.music_note_rounded
                        : isLink
                        ? Icons.link_rounded
                        : Icons.image_rounded,
                    color: gold.withAlpha(200),
                    size: 50),
              ),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(
      String label, String dbCategoryName, Color darkGreen) {
    bool isSelected = _selectedCategory == dbCategoryName;

    return InkWell(
      onTap: () => setState(() {
        _selectedCategory = dbCategoryName;
        _searchQuery = '';
      }),
      borderRadius: BorderRadius.circular(30),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? darkGreen : Colors.white,
          border: Border.all(
              color: isSelected ? darkGreen : Colors.grey.shade300),
          borderRadius: BorderRadius.circular(30),
          boxShadow: isSelected
              ? [
            BoxShadow(
                color: darkGreen.withAlpha(50),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildFooterInfo(
      IconData icon, String text, String label, Color gold) {
    return Column(
      children: [
        Icon(icon, color: gold, size: 28),
        const SizedBox(height: 8),
        Text(label,
            style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontSize: 14, height: 1.4))
      ],
    );
  }
}

class HoverProductCard extends StatefulWidget {
  final Map<String, dynamic> productData;
  final String displayPrice;
  final Color primaryGold;
  final Color darkGreen;
  final bool isBestSeller;
  final String currentLang;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onTap;

  const HoverProductCard({
    super.key,
    required this.productData,
    required this.displayPrice,
    required this.primaryGold,
    required this.darkGreen,
    required this.isBestSeller,
    required this.currentLang,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onTap,
  });

  @override
  State<HoverProductCard> createState() => _HoverProductCardState();
}

class _HoverProductCardState extends State<HoverProductCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          transform: Matrix4.identity()..translate(0.0, _isHovered ? -8.0 : 0.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: _isHovered
                ? [
              BoxShadow(
                  color: Colors.black.withAlpha(30),
                  blurRadius: 20,
                  offset: const Offset(0, 10))
            ]
                : [
              BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 10,
                  offset: const Offset(0, 5))
            ],
          ),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20))),
                      child: Image.network(
                        widget.productData['image'] ?? '',
                        fit: BoxFit.contain,
                        errorBuilder: (c, e, s) => const Icon(Icons.image,
                            color: Colors.grey, size: 50),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(20))),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: List.generate(
                              5,
                                  (i) => const Icon(Icons.star_rounded,
                                  color: Colors.amber, size: 14)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.productData['name'] ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black87,
                              height: 1.2),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.displayPrice,
                              style: TextStyle(
                                  color: widget.darkGreen,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: widget.primaryGold.withAlpha(40),
                                  shape: BoxShape.circle),
                              child: Icon(Icons.add_shopping_cart_rounded,
                                  size: 18, color: widget.darkGreen),
                            )
                          ],
                        )
                      ],
                    ),
                  )
                ],
              ),
              if (widget.isBestSeller)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [widget.primaryGold, Colors.orangeAccent]),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            color: widget.primaryGold.withAlpha(100),
                            blurRadius: 8)
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_fire_department_rounded,
                            color: Colors.white, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          widget.currentLang == 'EN'
                              ? 'Best Seller'
                              : widget.currentLang == 'SI'
                              ? 'හොඳම අලෙවිය'
                              : 'சிறந்த விற்பனை',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        )
                      ],
                    ),
                  ),
                ),
              // 🔴 Favorite Heart Icon එක!
              Positioned(
                top: 12,
                right: 12,
                child: InkWell(
                  onTap: widget.onFavoriteToggle,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withAlpha(20),
                              blurRadius: 4)
                        ]),
                    child: Icon(
                      widget.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_outline_rounded,
                      color: widget.isFavorite ? Colors.pinkAccent : Colors.grey,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}