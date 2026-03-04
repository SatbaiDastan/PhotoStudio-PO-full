import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/order_model.dart';
import 'package:google_fonts/google_fonts.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final String? clientName;
  final String? photographerName;
  final String userRole;

  const OrderCard({
    super.key,
    required this.order,
    required this.userRole,
    this.clientName,
    this.photographerName,
  });

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed': return const Color(0xFF10B981);
      case 'cancelled': return const Color(0xFFEF4444);
      case 'pending': return const Color(0xFFF59E0B);
      default: return const Color(0xFF3B82F6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () => _showOrderDetails(context),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.status.toUpperCase(),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: _getStatusColor(order.status),
                        fontSize: 10,
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      '#${order.id.substring(order.id.length - 4)}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.secondary.withOpacity(0.5),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  order.service,
                  style: theme.textTheme.headlineLarge?.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                _buildCompactInfo(
                  context,
                  Icons.calendar_today_outlined,
                  DateFormat('d MMMM y, HH:mm', 'ru_RU').format(order.date),
                ),
                const SizedBox(height: 12),
                _buildCompactInfo(
                  context,
                  Icons.location_on_outlined,
                  order.location,
                ),
                if (photographerName != null) ...[
                  const SizedBox(height: 12),
                  _buildCompactInfo(
                    context,
                    Icons.camera_alt_outlined,
                    photographerName!,
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Стоимость',
                      style: theme.textTheme.bodyMedium,
                    ),
                    Text(
                      '${order.price} ₸',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactInfo(BuildContext context, IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showOrderDetails(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: theme.colorScheme.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              order.service,
              style: theme.textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Детали заказа',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            _buildDetailRow(context, 'Статус', order.status.toUpperCase(), color: _getStatusColor(order.status)),
            _buildDetailRow(context, 'Дата', DateFormat('d MMMM y, HH:mm', 'ru_RU').format(order.date)),
            _buildDetailRow(context, 'Локация', order.location),
            if (clientName != null) _buildDetailRow(context, 'Клиент', clientName!),
            if (photographerName != null) _buildDetailRow(context, 'Фотограф', photographerName!),
            _buildDetailRow(context, 'Цена', '${order.price} ₸'),
            if (order.comment != null && order.comment!.isNotEmpty)
              _buildDetailRow(context, 'Комментарий', order.comment!),
            if (order.result != null && order.result!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 20, top: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: () async {
                      final uri = Uri.parse(order.result!);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Не удалось открыть ссылку')),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.photo_library),
                    label: const Text('СМОТРЕТЬ РЕЗУЛЬТАТ', style: TextStyle(letterSpacing: 1, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('ЗАКРЫТЬ'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value, {Color? color}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontSize: 10,
              color: theme.colorScheme.secondary.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: color ?? theme.colorScheme.primary,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
        ],
      ),
    );
  }
}
