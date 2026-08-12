// lib/features/settings/presentation/screens/company_information_screen.dart

import 'package:flutter/material.dart';
import '../../domain/models/company_profile_model.dart';
import '../../domain/models/currency_model.dart';
import '../../domain/models/language_model.dart';
import '../../data/services/company_settings_service.dart';

/// Master Enterprise Company Settings & Profile Configuration Screen.
class CompanyInformationScreen extends StatefulWidget {
  const CompanyInformationScreen({super.key});

  @override
  State<CompanyInformationScreen> createState() => _CompanyInformationScreenState();
}

class _CompanyInformationScreenState extends State<CompanyInformationScreen> {
  final _formKey = GlobalKey<FormState>();
  final CompanySettingsService _settingsService = CompanySettingsService();

  final TextEditingController _companyNameController = TextEditingController(text: 'CNS Healthy Expert (Pvt) Ltd');
  final TextEditingController _brandNameController = TextEditingController(text: 'ZINGA PRODUCTS');
  final TextEditingController _regController = TextEditingController(text: 'PV-0012845');
  final TextEditingController _taxController = TextEditingController(text: 'TAX-998234-7');
  final TextEditingController _emailController = TextEditingController(text: 'info@zingaproducts.com');
  final TextEditingController _phoneController = TextEditingController(text: '+94 11 234 5678');
  final TextEditingController _addressController = TextEditingController(text: 'Colombo, Western Province, Sri Lanka');
  final TextEditingController _businessHoursController = TextEditingController(text: '08:00 AM - 06:00 PM');
  final TextEditingController _taxRateController = TextEditingController(text: '0.0');
  final TextEditingController _invoicePrefixController = TextEditingController(text: 'INV-');
  final TextEditingController _footerController = TextEditingController(text: 'Thank you for shopping with ZINGA PRODUCTS!');

  String _selectedTimeZone = 'Asia/Colombo';
  String _selectedCurrency = 'LKR';
  String _selectedLanguage = 'en';

  bool _isSaving = false;

  Future<void> _saveSettings() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isSaving = true);
      try {
        final profile = CompanyProfileModel(
          companyId: 'COMP_001',
          companyName: _companyNameController.text.trim(),
          brandName: _brandNameController.text.trim(),
          registrationNumber: _regController.text.trim(),
          taxIdentificationNumber: _taxController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          timeZone: _selectedTimeZone,
          defaultCurrency: CurrencyModel(
            currencyCode: _selectedCurrency,
            currencySymbol: _selectedCurrency == 'LKR' ? 'Rs' : '\$',
            currencyName: _selectedCurrency == 'LKR' ? 'Sri Lankan Rupee' : 'US Dollar',
            exchangeRateToBase: 1.0,
          ),
          defaultLanguage: LanguageModel(
            languageCode: _selectedLanguage,
            languageName: _selectedLanguage == 'en' ? 'English' : (_selectedLanguage == 'si' ? 'Sinhala' : 'Tamil'),
            countryCode: 'LK',
          ),
          businessHours: _businessHoursController.text.trim(),
          defaultTaxRate: double.tryParse(_taxRateController.text) ?? 0.0,
          invoicePrefix: _invoicePrefixController.text.trim(),
          receiptFooterNote: _footerController.text.trim(),
          updatedDate: DateTime.now(),
        );

        await _settingsService.updateCompanyProfile(profile);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Company profile & enterprise settings saved successfully!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to save settings: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _brandNameController.dispose();
    _regController.dispose();
    _taxController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _businessHoursController.dispose();
    _taxRateController.dispose();
    _invoicePrefixController.dispose();
    _footerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ZINGA PRODUCTS - Company & System Settings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isSaving ? null : _saveSettings,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Company Legal & Branding Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _companyNameController,
                      decoration: const InputDecoration(labelText: 'Company Legal Name', border: OutlineInputBorder()),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _brandNameController,
                      decoration: const InputDecoration(labelText: 'Brand Name', border: OutlineInputBorder()),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _regController,
                      decoration: const InputDecoration(labelText: 'Registration Number', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _taxController,
                      decoration: const InputDecoration(labelText: 'Tax Identification Number (TIN)', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(labelText: 'Corporate Email', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Corporate Address', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              const Text('Localization, Financial & POS Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedCurrency,
                      decoration: const InputDecoration(labelText: 'Default Currency', border: OutlineInputBorder()),
                      items: ['LKR', 'USD', 'EUR', 'GBP']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedCurrency = val ?? 'LKR'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedTimeZone,
                      decoration: const InputDecoration(labelText: 'Time Zone', border: OutlineInputBorder()),
                      items: ['Asia/Colombo', 'UTC', 'America/New_York', 'Europe/London']
                          .map((tz) => DropdownMenuItem(value: tz, child: Text(tz)))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedTimeZone = val ?? 'Asia/Colombo'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedLanguage,
                      decoration: const InputDecoration(labelText: 'System Language', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'si', child: Text('Sinhala')),
                        DropdownMenuItem(value: 'ta', child: Text('Tamil')),
                      ],
                      onChanged: (val) => setState(() => _selectedLanguage = val ?? 'en'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _businessHoursController,
                      decoration: const InputDecoration(labelText: 'Business Hours', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _taxRateController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Default Tax Rate (%)', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _invoicePrefixController,
                      decoration: const InputDecoration(labelText: 'Invoice Prefix', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _footerController,
                decoration: const InputDecoration(labelText: 'Receipt Footer Note', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _isSaving ? null : _saveSettings,
                  child: _isSaving
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Save Company Settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}