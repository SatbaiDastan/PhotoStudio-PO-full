import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../config/app_localizations.dart';

class PhotographerOrderDetailsScreen extends StatelessWidget {
  final Order order;

  const PhotographerOrderDetailsScreen({super.key, required this.order});

  Future<void> _updateStatus(BuildContext context, String status) async {
    try {
      await context.read<OrderProvider>().updateOrder(order.id, {'status': status});
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: const Color(0xFF1C1917)),
        );
      }
    }
  }

  Future<void> _completeOrder(BuildContext context) async {
    final resultController = TextEditingController();
    final l10n = AppLocalizations.of(context);

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        title: Text(l10n.translate('complete_session').toUpperCase(), style: const TextStyle(letterSpacing: 2, fontSize: 14)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.translate('result_link_hint'), style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 24),
            TextField(
              controller: resultController,
              decoration: const InputDecoration(hintText: 'https://drive.google.com/...'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.translate('cancel'), style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, resultController.text.trim()),
            child: Text(l10n.translate('upload'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && context.mounted) {
      try {
        await context.read<OrderProvider>().updateOrder(order.id, {'status': 'completed', 'result': result});
        if (context.mounted) Navigator.pop(context);
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: const Color(0xFF1C1917)),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Color(0xFF1C1917)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.translate('session_details'),
          style: theme.textTheme.titleSmall?.copyWith(letterSpacing: 2, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                order.status.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 3,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                order.service,
                textAlign: TextAlign.center,
                style: theme.textTheme.displayMedium,
              ),
            ),
            const SizedBox(height: 48),

            Text(
              l10n.translate('client_info').toUpperCase(),
              style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    _buildInfoRow(Icons.person_outline, l10n.translate('client'), order.client?.name ?? 'Client'),
                    if (order.client?.phone != null) ...[
                      const SizedBox(height: 32),
                      _buildInfoRow(Icons.phone_outlined, l10n.translate('phone'), order.client!.phone!),
                    ],
                    if (order.client?.email != null) ...[
                      const SizedBox(height: 32),
                      _buildInfoRow(Icons.email_outlined, l10n.translate('email'), order.client!.email!),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 48),
            Text(
              l10n.translate('session_details').toUpperCase(),
              style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    _buildInfoRow(Icons.calendar_today_outlined, l10n.translate('date_time'), DateFormat('dd MMMM yyyy, HH:mm').format(order.date)),
                    const SizedBox(height: 32),
                    _buildInfoRow(Icons.location_on_outlined, l10n.translate('location'), order.location),
                    const SizedBox(height: 32),
                    _buildInfoRow(Icons.payments_outlined, l10n.translate('price'), '${order.price.toStringAsFixed(0)} ₸'),
                    if (order.comment != null && order.comment!.isNotEmpty) ...[
                      const SizedBox(height: 32),
                      _buildInfoRow(Icons.notes_rounded, l10n.translate('comment'), order.comment!),
                    ],
                  ],
                ),
              ),
            ),

            if (order.result != null && order.result!.isNotEmpty) ...[
              const SizedBox(height: 48),
              Text(
                l10n.translate('result').toUpperCase(),
                style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Card(
                color: theme.colorScheme.primary,
                child: ListTile(
                  leading: const Icon(Icons.cloud_done_outlined, color: Colors.white),
                  title: Text(l10n.translate('delivered'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text(order.result!, style: TextStyle(color: Colors.white.withOpacity(0.7)), maxLines: 1),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 14, color: Colors.white),
                  onTap: () {},
                ),
              ),
            ],

            const SizedBox(height: 64),
            _buildActionButtons(context),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF78716C)),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 9, letterSpacing: 1, color: Color(0xFF78716C), fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1C1917))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (order.status == 'assigned' || order.status == 'pending' || order.status == 'confirmed') {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => _updateStatus(context, 'in_progress'),
          child: Text(l10n.translate('start_work')),
        ),
      );
    }
    if (order.status == 'in_progress') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => _completeOrder(context),
          child: Text(l10n.translate('upload')),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
