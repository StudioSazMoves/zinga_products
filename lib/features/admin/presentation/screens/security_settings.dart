// lib/features/admin/presentation/screens/security_settings.dart

import 'package:flutter/material.dart';

/// Enterprise Security, Session, and Administration Control Screen.
class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  bool _twoFactorAuth = true;
  bool _enforceStrongPasswords = true;
  double _sessionTimeoutMinutes = 30.0;
  bool _isSaving = false;

  void _saveSecuritySettings() {
    setState(() => _isSaving = true);
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Security & Session configurations updated successfully!')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ZINGA PRODUCTS - Security & Administration'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isSaving ? null : _saveSecuritySettings,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Access Control & Security Policies', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Require Two-Factor Authentication (2FA)'),
              subtitle: const Text('Mandatory for Cashier, Warehouse, and Admin roles'),
              value: _twoFactorAuth,
              onChanged: (val) => setState(() => _twoFactorAuth = val),
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Enforce Strong Password Policy'),
              subtitle: const Text('Requires min 8 chars, uppercase, numbers, and symbols'),
              value: _enforceStrongPasswords,
              onChanged: (val) => setState(() => _enforceStrongPasswords = val),
            ),
            const Divider(),
            const SizedBox(height: 16),
            const Text('Session Timeout (Minutes)', style: TextStyle(fontWeight: FontWeight.bold)),
            Slider(
              value: _sessionTimeoutMinutes,
              min: 5.0,
              max: 120.0,
              divisions: 23,
              label: '${_sessionTimeoutMinutes.toInt()} minutes',
              onChanged: (val) => setState(() => _sessionTimeoutMinutes = val),
            ),
            const SizedBox(height: 24),
            const Text('System Maintenance & Backups', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Cloud backup snapshot generated successfully!')),
                    );
                  },
                  icon: const Icon(Icons.cloud_upload_rounded),
                  label: const Text('Generate Cloud Backup'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('System restored from latest backup snapshot!')),
                    );
                  },
                  icon: const Icon(Icons.settings_backup_restore_rounded),
                  label: const Text('Restore Database'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Text('Recent Security & Audit Logs', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                ListTile(
                  leading: Icon(Icons.security, color: Colors.green),
                  title: Text('Role Permission Updated'),
                  subtitle: Text('Performed by: admin@zingaproducts.com • 10 mins ago'),
                ),
                ListTile(
                  leading: Icon(Icons.backup, color: Colors.blue),
                  title: Text('Cloud Backup Created'),
                  subtitle: Text('Performed by: system_auto • 2 hours ago'),
                ),
                ListTile(
                  leading: Icon(Icons.login, color: Colors.orange),
                  title: Text('Cashier Terminal Login'),
                  subtitle: Text('Performed by: cashier_colombo • 5 hours ago'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}