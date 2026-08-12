// lib/features/media/presentation/screens/media_hub_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MediaHubScreen extends StatefulWidget {
  const MediaHubScreen({super.key});

  @override
  State<MediaHubScreen> createState() => _MediaHubScreenState();
}

class _MediaHubScreenState extends State<MediaHubScreen> {
  bool _isUploading = false;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentlyPlayingUrl;
  bool _isPlaying = false;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _toggleAudio(String url) async {
    if (_currentlyPlayingUrl == url && _isPlaying) {
      await _audioPlayer.pause();
      setState(() => _isPlaying = false);
    } else {
      await _audioPlayer.play(UrlSource(url));
      setState(() { _currentlyPlayingUrl = url; _isPlaying = true; });
      _audioPlayer.onPlayerComplete.listen((event) { if (mounted) setState(() => _isPlaying = false); });
    }
  }

  Future<void> _pickAndUploadFile() async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(type: FileType.any, withData: true);
      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes == null) throw Exception("File data not found.");
        setState(() => _isUploading = true);

        const String cloudName = 'dbusjlwse';
        const String uploadPreset = 'zinga_preset';
        final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/auto/upload');

        final request = http.MultipartRequest('POST', uri)
          ..fields['upload_preset'] = uploadPreset
          ..files.add(http.MultipartFile.fromBytes('file', file.bytes!, filename: file.name));

        final response = await request.send();
        final responseData = await response.stream.bytesToString();
        final jsonResponse = json.decode(responseData);

        if (response.statusCode == 200) {
          await FirebaseFirestore.instance.collection('media_assets').add({
            'url': jsonResponse['secure_url'],
            'format': jsonResponse['format'] ?? 'file',
            'name': file.name,
            'type': jsonResponse['resource_type'] ?? 'raw',
            'uploadedAt': FieldValue.serverTimestamp(),
          });
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${file.name} Uploaded Successfully! 🎉'), backgroundColor: Colors.green));
        } else {
          throw Exception(jsonResponse['error']?['message'] ?? 'Upload failed');
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload Failed: $e'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  // 🔴 අලුත්: Social Media (YouTube/FB) ලින්ක් දාන කෑල්ල
  void _showAddLinkDialog() {
    final titleController = TextEditingController();
    final urlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Add Web / Social Link 🔗', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title (e.g., FB Post, YouTube)')),
            const SizedBox(height: 16),
            TextField(controller: urlController, decoration: const InputDecoration(labelText: 'URL Link (https://...)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
            onPressed: () async {
              if (titleController.text.isNotEmpty && urlController.text.isNotEmpty) {
                await FirebaseFirestore.instance.collection('media_assets').add({
                  'url': urlController.text,
                  'format': 'link', // 🔴 format එක link විදිහට දෙනවා
                  'name': titleController.text,
                  'type': 'social',
                  'uploadedAt': FieldValue.serverTimestamp(),
                });
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link Added Successfully! 🎉'), backgroundColor: Colors.green));
                }
              }
            },
            child: const Text('Save Link', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAsset(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Asset? ⚠️'),
        content: const Text('Are you sure you want to delete this file?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white), onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await FirebaseFirestore.instance.collection('media_assets').doc(docId).delete();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Asset Deleted! 🗑️'), backgroundColor: Colors.redAccent));
    }
  }

  void _copyLink(String url) {
    Clipboard.setData(ClipboardData(text: url));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(children: [Icon(Icons.content_copy, color: Colors.white), SizedBox(width: 8), Text('Link Copied! Paste it in Inventory.')]),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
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
                    Text('Media Hub 🖼️', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    Text('Upload media & add social links for Zinga Web Store.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                  ],
                ),
                // 🔴 බොත්තම් 2ක් (Upload සහ Add Link)
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _showAddLinkDialog,
                      icon: const Icon(Icons.link_rounded, color: Colors.black87),
                      label: const Text('Add Link', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: primaryGold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _isUploading ? null : _pickAndUploadFile,
                      icon: _isUploading
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 2))
                          : const Icon(Icons.cloud_upload_rounded, color: Colors.black87),
                      label: Text(_isUploading ? 'Uploading...' : 'Upload Asset', style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGold,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        elevation: 5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),

            Expanded(
              child: Container(
                decoration: BoxDecoration(color: isDark ? const Color(0xFF141414) : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('media_assets').orderBy('uploadedAt', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No media assets found. Start uploading! 🚀', style: TextStyle(color: Colors.grey)));

                    final assets = snapshot.data!.docs;

                    return GridView.builder(
                      padding: const EdgeInsets.all(24),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isMobile ? 2 : 4,
                        crossAxisSpacing: 24,
                        mainAxisSpacing: 24,
                        childAspectRatio: 0.9,
                      ),
                      itemCount: assets.length,
                      itemBuilder: (context, index) {
                        final doc = assets[index];
                        final asset = doc.data() as Map<String, dynamic>;
                        final isAudio = asset['format'] == 'mp3' || asset['format'] == 'wav' || asset['format'] == 'ogg';
                        final isLink = asset['format'] == 'link'; // 🔴 Link එකක්ද බලනවා

                        return HoverMediaCard(
                          asset: asset,
                          isAudio: isAudio,
                          isLink: isLink,
                          isDark: isDark,
                          primaryGold: primaryGold,
                          currentlyPlayingUrl: _currentlyPlayingUrl,
                          isPlaying: _isPlaying,
                          onToggleAudio: () => _toggleAudio(asset['url']),
                          onCopyLink: () => _copyLink(asset['url']),
                          onDelete: () => _deleteAsset(doc.id),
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

class HoverMediaCard extends StatefulWidget {
  final Map<String, dynamic> asset;
  final bool isAudio;
  final bool isLink; // 🔴 අලුත්
  final bool isDark;
  final Color primaryGold;
  final String? currentlyPlayingUrl;
  final bool isPlaying;
  final VoidCallback onToggleAudio;
  final VoidCallback onCopyLink;
  final VoidCallback onDelete;

  const HoverMediaCard({
    super.key,
    required this.asset,
    required this.isAudio,
    required this.isLink,
    required this.isDark,
    required this.primaryGold,
    required this.currentlyPlayingUrl,
    required this.isPlaying,
    required this.onToggleAudio,
    required this.onCopyLink,
    required this.onDelete,
  });

  @override
  State<HoverMediaCard> createState() => _HoverMediaCardState();
}

class _HoverMediaCardState extends State<HoverMediaCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 900;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        transform: Matrix4.identity()..translate(0.0, _isHovered ? -8.0 : 0.0),
        decoration: BoxDecoration(
          color: widget.isDark ? const Color(0xFF1A1A1A) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: widget.isDark ? Colors.white10 : Colors.black12),
          boxShadow: _isHovered ? [BoxShadow(color: Colors.black.withAlpha(40), blurRadius: 15, offset: const Offset(0, 10))] : [],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: widget.isLink
                    ? Container(
                  color: widget.isDark ? Colors.black26 : Colors.blue.shade50,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.link_rounded, size: 50, color: Colors.blue.shade400),
                      const SizedBox(height: 8),
                      const Text('Web Link', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                    ],
                  ),
                )
                    : widget.isAudio
                    ? Container(
                  color: widget.isDark ? Colors.black26 : Colors.grey.shade100,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.music_note_rounded, size: 40, color: Colors.grey),
                      const SizedBox(height: 8),
                      IconButton(
                          icon: Icon(
                              widget.currentlyPlayingUrl == widget.asset['url'] && widget.isPlaying
                                  ? Icons.pause_circle_filled_rounded
                                  : Icons.play_circle_fill_rounded
                          ),
                          iconSize: 50,
                          color: widget.primaryGold,
                          onPressed: widget.onToggleAudio
                      ),
                    ],
                  ),
                )
                    : Image.network(
                  widget.asset['url'],
                  fit: BoxFit.cover,
                  errorBuilder: (c,e,s) => const Center(child: Icon(Icons.image, color: Colors.grey, size: 50)),
                ),
              ),
            ),

            Positioned(
              top: 8, left: 8,
              child: AnimatedOpacity(
                opacity: _isHovered || isMobile ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: InkWell(
                  onTap: widget.onCopyLink,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.black.withAlpha(180), shape: BoxShape.circle),
                    child: const Icon(Icons.copy_rounded, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ),

            Positioned(
              top: 8, right: 8,
              child: AnimatedOpacity(
                opacity: _isHovered || isMobile ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: InkWell(
                  onTap: widget.onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.redAccent.withAlpha(200), shape: BoxShape.circle),
                    child: const Icon(Icons.delete_outline_rounded, size: 16, color: Colors.white),
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                    gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withAlpha(220), Colors.transparent])
                ),
                child: Text(
                    widget.asset['name'] ?? 'Unnamed',
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}