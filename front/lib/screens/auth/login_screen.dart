import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import 'forgot_password_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.login(
        _emailController.text,
        _passwordController.text,
      );

      if (!mounted) return;

      final role = authProvider.role;
      if (role == 'admin') {
        Navigator.of(context).pushReplacementNamed('/admin/dashboard');
      } else if (role == 'photographer') {
        Navigator.of(context).pushReplacementNamed('/photographer/home');
      } else if (role == 'client') {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceAll('Exception: ', '')),
          backgroundColor: const Color(0xFF1C1917),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      body: Stack(
        children: [
          Row(
            children: [
              // Left Side - Hero / Visual (Hidden on mobile)
              if (MediaQuery.of(context).size.width > 900)
                Expanded(
                  flex: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      image: const DecorationImage(
                        image: NetworkImage('https://images.unsplash.com/photo-1493863641943-9b68992a8d07?auto=format&fit=crop&q=80'),
                        fit: BoxFit.cover,
                        opacity: 0.6,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        l10n.translate('capture_moment'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.displayLarge?.copyWith(
                          color: Colors.white,
                          fontSize: 64,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                  ),
                ),
                
              // Right Side - Login Form
              Expanded(
                flex: 1,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 80),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MEMOIRE',
                              style: theme.textTheme.labelLarge?.copyWith(
                                letterSpacing: 4,
                                fontSize: 12,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                            const SizedBox(height: 48),
                            Text(
                              l10n.translate('signin'),
                              style: theme.textTheme.displayMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.translate('welcome'),
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 64),
                            
                            Text(l10n.translate('email'), style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(hintText: 'your@email.com'),
                              validator: (v) => (v == null || !v.contains('@')) ? 'Invalid email' : null,
                            ),
                            const SizedBox(height: 32),
                            
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(l10n.translate('password'), style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
                                TextButton(
                                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (c) => const ForgotPasswordScreen())),
                                  child: Text(l10n.translate('forgot_password'), style: const TextStyle(fontSize: 10, letterSpacing: 1)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                hintText: '••••••••',
                                suffixIcon: IconButton(
                                  icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18),
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                ),
                              ),
                              validator: (v) => (v == null || v.length < 6) ? 'Min 6 characters' : null,
                            ),
                            const SizedBox(height: 48),
                            
                            _isLoading
                                ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                                : SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: _login,
                                      child: Text(l10n.translate('continue')),
                                    ),
                                  ),
                            const SizedBox(height: 32),
                            
                            Center(
                              child: TextButton(
                                onPressed: () => Navigator.of(context).pushNamed('/register'),
                                child: RichText(
                                  text: TextSpan(
                                    style: theme.textTheme.bodyMedium,
                                    children: [
                                      TextSpan(text: l10n.translate('dont_have_account')),
                                      TextSpan(
                                        text: l10n.translate('signup'),
                                        style: TextStyle(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            top: 40,
            right: 40,
            child: _buildLanguageSwitcher(context),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSwitcher(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: const Color(0xFFE7E5E4), width: 0.5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: localeProvider.locale.languageCode,
          items: const [
            DropdownMenuItem(value: 'ru', child: Text('RU', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DropdownMenuItem(value: 'en', child: Text('EN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
            DropdownMenuItem(value: 'kk', child: Text('KZ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
          ],
          onChanged: (code) {
            if (code != null) localeProvider.setLocale(Locale(code));
          },
          icon: const Icon(Icons.language, size: 14),
          isDense: true,
        ),
      ),
    );
  }
}
