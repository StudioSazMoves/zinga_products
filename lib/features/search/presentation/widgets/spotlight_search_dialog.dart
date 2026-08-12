// lib/features/search/presentation/widgets/spotlight_search_dialog.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/spotlight_controller.dart';
import '../../../../core/widgets/glass_card.dart'; // කලින් හදපු GlassCard එක

class SpotlightSearchDialog extends ConsumerWidget {
  const SpotlightSearchDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      alignment: Alignment.topCenter, // උඩින් පේන්න
      child: GlassCard(
        width: 600,
        padding: const EdgeInsets.all(0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 🔴 Search Text Field එක
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: TextField(
                autofocus: true, // ආපු ගමන් ටයිප් කරන්න පුළුවන්
                style: TextStyle(fontSize: 22, color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  hintText: 'Search products, customers, invoices...',
                  hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.black38),
                  border: InputBorder.none,
                  icon: Icon(Icons.search_rounded, size: 30, color: isDark ? Colors.tealAccent : Colors.teal),
                ),
                onChanged: (value) {
                  ref.read(searchQueryProvider.notifier).updateQuery(value);
                },
              ),
            ),

            // 🔴 රිසල්ට්ස් ලැයිස්තුව (Results List)
            if (results.isNotEmpty) ...[
              Divider(height: 1, color: isDark ? Colors.white24 : Colors.black12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 350),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final item = results[index];
                    return ListTile(
                      leading: Text(item['icon'], style: const TextStyle(fontSize: 24)),
                      title: Text(item['title'], style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.w600)),
                      subtitle: Text(item['type'], style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                      trailing: const Icon(Icons.keyboard_arrow_right_rounded, color: Colors.grey),
                      // onHover ලයින් එක මෙතනින් සම්පූර්ණයෙන්ම ඉවත් කර ඇත
                      onTap: () {
                        // 🔴 රිසල්ට් එක ක්ලික් කළාම වෙන දේ
                        Navigator.pop(context); // Dialog එක වහනවා
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Opening ${item['title']}...')),
                        );
                        // මෙතනින් ඔයාට අදාළ Page එකට Navigate කරන්න පුළුවන්
                      },
                    );
                  },
                ),
              ),
            ],

            // 🔴 කිසිවක් සොයාගැනීමට නොමැති නම්
            if (ref.watch(searchQueryProvider).isNotEmpty && results.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'No results found',
                  style: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
                ),
              ),
          ],
        ),
      ),
    );
  }
}