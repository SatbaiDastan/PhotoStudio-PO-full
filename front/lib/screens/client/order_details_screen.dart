import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../widgets/rating_widget.dart';
import 'create_review_screen.dart';
import '../../config/app_localizations.dart';

class OrderDetailsScreen extends StatelessWidget {
  final Order order;

  const OrderDetailsScreen({super.key, required this.order});

  Future<void> _cancelOrder(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    if (order.status == 'in_progress' || order.status == 'completed' || order.status == 'cancelled') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot cancel in current status'), backgroundColor: Color(0xFF1C1917)),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        title: Text(l10n.translate('cancel_session'), style: const TextStyle(letterSpacing: 1)),
        content: const Text('Are you sure you want to cancel this request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('NO', style: TextStyle(fontSize: 10, color: Colors.grey, letterSpacing: 1)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('YES, CANCEL', style: TextStyle(fontSize: 10, color: Color(0xFFEF4444), fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        await context.read<OrderProvider>().updateOrder(order.id, {'status': 'cancelled'});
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

    final canCancel = order.status != 'in_progress' && order.status != 'completed' && order.status != 'cancelled';
    final canReview = order.status == 'completed';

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

            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    _buildInfoRow(Icons.calendar_today_outlined, l10n.translate('date_time'), DateFormat('dd MMMM yyyy, HH:mm').format(order.date)),
                    const SizedBox(height: 32),
                    _buildInfoRow(Icons.location_on_outlined, l10n.translate('location'), order.location),
                    const SizedBox(height: 32),
                    _buildInfoRow(Icons.payments_outlined, 'PRICE', '${order.price.toStringAsFixed(0)} ₸'),
                    if (order.comment != null && order.comment!.isNotEmpty) ...[
                      const SizedBox(height: 32),
                      _buildInfoRow(Icons.notes_rounded, l10n.translate('comment'), order.comment!),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 48),
            Text(
              l10n.translate('photographer').toUpperCase(),
              style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (order.photographer != null)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                    child: Text(order.photographer!.name!.substring(0, 1), style: TextStyle(color: theme.colorScheme.primary)),
                  ),
                  title: Text(order.photographer!.name!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: order.photographer!.rating != null
                      ? RatingWidget(rating: order.photographer!.rating!.round())
                      : null,
                ),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Icon(Icons.hourglass_empty_rounded, size: 18, color: theme.colorScheme.secondary),
                      const SizedBox(width: 16),
                      Text(l10n.translate('not_assigned'), style: const TextStyle(fontSize: 13)),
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
                  leading: const Icon(Icons.cloud_download_outlined, color: Colors.white),
                  title: const Text('Files Ready', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text(order.result!, style: TextStyle(color: Colors.white.withOpacity(0.7)), maxLines: 1),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white),
                  onTap: () {},
                ),
              ),
            ],

            const SizedBox(height: 64),
            if (canReview)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => CreateReviewScreen(order: order))),
                  child: Text(l10n.translate('leave_review')),
                ),
              ),
            if (canCancel)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _cancelOrder(context),
                  child: Text(l10n.translate('cancel_session')),
                ),
              ),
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
}
