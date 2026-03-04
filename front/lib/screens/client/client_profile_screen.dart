import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/locale_provider.dart';
import '../../services/auth_service.dart';
import '../../config/app_localizations.dart';

class ClientProfileScreen extends StatefulWidget {
  const ClientProfileScreen({super.key});

  @override
  State<ClientProfileScreen> createState() => _ClientProfileScreenState();
}

class _ClientProfileScreenState extends State<ClientProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchOrders();
    });
  }

  Future<void> _logout(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        title: Text(l10n.translate('logout'), style: const TextStyle(letterSpacing: 2, fontSize: 14)),
        content: const Text('Are you sure you want to exit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('NO', style: TextStyle(fontSize: 10, color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('YES, LOGOUT', style: TextStyle(fontSize: 10, color: Color(0xFFEF4444), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().logout();
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }
  }

  void _showChangePasswordDialog() {
    final l10n = AppLocalizations.of(context);
    final formKey = GlobalKey<FormState>();
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (dialogContext, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
          title: Text(l10n.translate('change_password').toUpperCase(), style: const TextStyle(letterSpacing: 2, fontSize: 12, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: currentPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(hintText: 'CURRENT PASSWORD'),
                    validator: (v) => v!.isEmpty ? l10n.translate('mandatory_field') : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: newPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(hintText: 'NEW PASSWORD'),
                    validator: (v) => v!.length < 6 ? 'Min 6 chars' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: confirmPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(hintText: 'CONFIRM PASSWORD'),
                    validator: (v) => v != newPasswordController.text ? 'Passwords match required' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL', style: TextStyle(fontSize: 10, color: Colors.grey)),
            ),
            TextButton(
              onPressed: isLoading ? null : () async {
                if (formKey.currentState!.validate()) {
                  setState(() => isLoading = true);
                  try {
                    await AuthService().changePassword(
                      context.read<AuthProvider>().token!,
                      currentPasswordController.text,
                      newPasswordController.text,
                    );
                    if (context.mounted) {
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Success'), backgroundColor: Color(0xFF1C1917)));
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: const Color(0xFF1C1917)));
                    }
                  }
                }
              },
              child: const Text('SAVE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final user = context.watch<AuthProvider>().user;
    final orders = context.watch<OrderProvider>().orders;

    final totalOrders = orders.length;
    final completedOrders = orders.where((o) => o.status == 'completed').length;
    final activeOrders = orders.where((o) => o.status != 'completed' && o.status != 'cancelled').length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Color(0xFF1C1917)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.translate('profile'),
          style: theme.textTheme.titleSmall?.copyWith(letterSpacing: 2, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: theme.colorScheme.primary.withOpacity(0.05),
              child: Text(user?.name?.substring(0, 1) ?? 'U', style: TextStyle(fontSize: 32, color: theme.colorScheme.primary, fontWeight: FontWeight.w300)),
            ),
            const SizedBox(height: 24),
            Text(user?.name ?? 'User', style: theme.textTheme.displaySmall),
            Text(user?.email ?? '', style: TextStyle(fontSize: 12, color: theme.colorScheme.secondary, letterSpacing: 1)),
            const SizedBox(height: 48),

            _buildSection(l10n.translate('personal_data'), [
              _buildInfoTile(Icons.email_outlined, 'EMAIL', user?.email ?? '-'),
              _buildInfoTile(Icons.phone_outlined, 'PHONE', user?.phone ?? '-'),
            ]),

            const SizedBox(height: 32),
            _buildSection(l10n.translate('settings'), [
              _buildLanguageCard(context),
            ]),

            const SizedBox(height: 32),
            _buildSection(l10n.translate('statistics'), [
              Row(
                children: [
                  Expanded(child: _buildStatItem(l10n.translate('total_sessions'), totalOrders.toString())),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatItem(l10n.translate('done'), completedOrders.toString())),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatItem(l10n.translate('active'), activeOrders.toString())),
                ],
              ),
            ]),

            const SizedBox(height: 48),
            _buildActionButton(l10n.translate('change_password'), Icons.lock_open_rounded, _showChangePasswordDialog),
            const SizedBox(height: 12),
            _buildActionButton(l10n.translate('logout'), Icons.logout_rounded, () => _logout(context), color: const Color(0xFFEF4444)),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF78716C)),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 8, letterSpacing: 1, color: Color(0xFF78716C), fontWeight: FontWeight.bold)),
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageCard(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.language_outlined, size: 20, color: Color(0xFF78716C)),
        title: Text(l10n.translate('language').toUpperCase(), style: const TextStyle(fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.bold)),
        trailing: DropdownButton<String>(
          value: localeProvider.locale.languageCode,
          underline: const SizedBox(),
          items: [
            DropdownMenuItem(value: 'ru', child: Text(l10n.translate('russian'), style: const TextStyle(fontSize: 12))),
            DropdownMenuItem(value: 'en', child: Text(l10n.translate('english'), style: const TextStyle(fontSize: 12))),
            DropdownMenuItem(value: 'kk', child: Text(l10n.translate('kazakh'), style: const TextStyle(fontSize: 12))),
          ],
          onChanged: (code) {
            if (code != null) localeProvider.setLocale(Locale(code));
          },
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label.toUpperCase(), style: const TextStyle(fontSize: 7, letterSpacing: 1, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String title, IconData icon, VoidCallback onTap, {Color? color}) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18, color: color),
        label: Text(title.toUpperCase(), style: TextStyle(color: color, letterSpacing: 1, fontSize: 10)),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: BorderSide(color: color?.withOpacity(0.5) ?? const Color(0xFFE7E5E4)),
        ),
      ),
    );
  }
}
