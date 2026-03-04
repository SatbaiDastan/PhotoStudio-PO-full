import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import '../../config/api_config.dart';
import '../../providers/auth_provider.dart';
import '../../config/app_localizations.dart';

class CreatePhotographerScreen extends StatefulWidget {
  const CreatePhotographerScreen({super.key});

  @override
  State<CreatePhotographerScreen> createState() =>
      _CreatePhotographerScreenState();
}

class _CreatePhotographerScreenState extends State<CreatePhotographerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isLoading = false;

  Future<void> _createPhotographer() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    try {
      final token = context.read<AuthProvider>().token;
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/users'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'name': _nameController.text,
          'email': _emailController.text,
          'password': _passwordController.text,
          'phone': _phoneController.text,
          'role': 'photographer',
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.translate('photographer_created_success')),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        throw Exception('${l10n.translate('error_label')}: ${response.body}');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${l10n.translate('error_label')}: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              l10n.translate('create_photographer_title'),
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
            Text(
              l10n.translate('administrator'),
              style: const TextStyle(fontSize: 9, color: Colors.grey, letterSpacing: 1),
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.02),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.black.withOpacity(0.05)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.info_outline_rounded, color: Colors.blue, size: 18),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        l10n.translate('photographer_info_desc'),
                        style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              _buildLabel(l10n.translate('photographer_name')),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _nameController,
                hint: 'John Doe',
                icon: Icons.person_outline_rounded,
                validator: (v) => v!.isEmpty ? l10n.translate('enter_name') : null,
              ),
              const SizedBox(height: 24),

              _buildLabel(l10n.translate('email')),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _emailController,
                hint: 'photographer@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || !v.contains('@')) ? l10n.translate('enter_email') : null,
              ),
              const SizedBox(height: 24),

              _buildLabel(l10n.translate('phone')),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _phoneController,
                hint: '+7 7XX XXX XXXX',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.isEmpty) ? l10n.translate('enter_phone') : null,
              ),
              const SizedBox(height: 24),

              _buildLabel(l10n.translate('password')),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _passwordController,
                hint: l10n.translate('password_hint'),
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                validator: (v) => (v == null || v.length < 6) ? l10n.translate('enter_password') : null,
              ),
              const SizedBox(height: 64),

              SizedBox(
                width: double.infinity,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                    : ElevatedButton(
                        onPressed: _createPhotographer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        child: Text(
                          l10n.translate('create_photographer').toUpperCase(),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2),
                        ),
                      ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.bold, color: Colors.grey),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.withOpacity(0.5), fontSize: 13),
        prefixIcon: Icon(icon, size: 18, color: Colors.black87),
        contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        filled: true,
        fillColor: Colors.black.withOpacity(0.03),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.black12)),
        errorStyle: const TextStyle(fontSize: 10),
      ),
    );
  }
}