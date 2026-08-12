// lib/features/core/offline/presentation/screens/sync_screen.dart
import 'package:flutter/material.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _isOnline = true;
  bool _isSyncing = false;
  int _pendingTransactions = 0; // ටෙස්ට් කරන්න දාපු අගය

  // 🔴 ලොකු කොළ පාට බොත්තම එබුවම වෙන දේ
  Future<void> _startSync() async {
    if (!_isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot sync in Offline Mode! ⚠️ Turn on network.'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    if (_pendingTransactions == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Database is already up to date! ✅'), backgroundColor: Colors.green),
      );
      return;
    }

    setState(() => _isSyncing = true);

    // බොරුවට තත්පර 2ක පරක්කුවක් දානවා (ඇත්තටම සින්ක් වෙනවා වගේ පේන්න)
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _pendingTransactions = 0;
      _isSyncing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Synchronization Successful! 🎉 Cloud updated.'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                Row(
                  children: [
                    if (isMobile) const BackButton(color: Colors.white),
                    Text('Offline Sync & Queue Manager 🔄', style: TextStyle(fontSize: isMobile ? 20 : 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  color: isDark ? Colors.white70 : Colors.black87,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status Refreshed')));
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 🔴 Network Status Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Network & Local Database Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: _isOnline ? Colors.green.shade600 : Colors.red.shade600,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(_isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Text(_isOnline ? 'Online (Cloud Connected)' : 'Offline Mode (Local DB)', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 🔴 Info Cards (Pending Queue & Local DB Engine)
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 120,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Pending Offline Queue', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontWeight: FontWeight.bold)),
                            const Icon(Icons.layers_rounded, color: Colors.blueAccent),
                          ],
                        ),
                        const Spacer(),
                        Text('$_pendingTransactions Transactions', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _pendingTransactions > 0 ? Colors.orangeAccent : (isDark ? Colors.white : Colors.black87))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    height: 120,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Local DB Engine', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontWeight: FontWeight.bold)),
                            const Icon(Icons.storage_rounded, color: Colors.tealAccent),
                          ],
                        ),
                        const Spacer(),
                        Text('Isar / Hive Encrypted', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // 🔴 Network Simulator Toggle
            Text('Simulate Network Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Simulate Network Drop', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                      const SizedBox(height: 4),
                      Text('Toggle OFF to test offline mode and queue transactions', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 13)),
                    ],
                  ),
                  Switch(
                    value: _isOnline,
                    activeColor: Colors.tealAccent,
                    onChanged: (val) {
                      setState(() {
                        _isOnline = val;
                        // Offline ගියොත් බොරුවට Pending ගාණ වැඩි කරනවා ටෙස්ට් කරන්න ලේසි වෙන්න
                        if (!_isOnline) {
                          _pendingTransactions += 5;
                        }
                      });
                    },
                  )
                ],
              ),
            ),
            const Spacer(),

            // 🔴 The Big Sync Button
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BFA5), // Teal Color
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 5,
                ),
                onPressed: _isSyncing ? null : _startSync, // වැඩ කරන Function එක
                icon: _isSyncing
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                    : const Icon(Icons.cloud_sync_rounded, size: 28),
                label: Text(
                    _isSyncing ? 'Syncing to Cloud...' : 'Synchronize Pending Queue Now',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2)
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}