import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../models/user_model.dart';
import '../../providers/order_provider.dart';
import '../../providers/user_provider.dart';
import '../../config/app_localizations.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  late Future<void> _loadDataFuture;
  String _currentStatusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadDataFuture = _loadData();
  }

  Future<void> _loadData() async {
    try {
      await context.read<OrderProvider>().fetchOrders();
      await context.read<UserProvider>().fetchUsers();
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.translate('error_label')}: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _showOrderDetails(Order order) {
    final clientName = order.client?.name ?? 'Unknown';
    final photographerName = order.photographer?.name ?? 'Not assigned';
    final l10n = AppLocalizations.of(context);

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.05),
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 500,
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Expanded(
                    child: Text(
                      order.service,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildStatusChip(context, order.status),
              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildDetailRow(Icons.person_outline, l10n.translate('client_label'), clientName),
                      _buildDetailRow(Icons.camera_alt_outlined, l10n.translate('photographer_label'), photographerName),
                      _buildDetailRow(Icons.calendar_today_outlined, l10n.translate('date_time'), DateFormat('yyyy-MM-dd HH:mm').format(order.date)),
                      _buildDetailRow(Icons.location_on_outlined, l10n.translate('location'), order.location),
                      _buildDetailRow(Icons.credit_card_outlined, l10n.translate('price'), '${order.price.toStringAsFixed(0)} ₸'),
                      if (order.comment?.isNotEmpty ?? false)
                        _buildDetailRow(Icons.comment_outlined, l10n.translate('comment'), order.comment!),
                      
                      if (order.status == 'new' || order.status == 'pending') ...[
                        const SizedBox(height: 24),
                        const Divider(height: 1),
                        const SizedBox(height: 24),
                        _AssignPhotographerSection(order: order),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: Colors.grey.shade700),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, letterSpacing: 1, color: Colors.grey, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, String status) {
    final l10n = AppLocalizations.of(context);
    Color color;
    String text;

    switch (status.toLowerCase()) {
      case 'new':
      case 'pending':
        color = const Color(0xFFF59E0B);
        text = l10n.translate('new_status');
        break;
      case 'assigned':
        color = const Color(0xFF3B82F6);
        text = l10n.translate('assigned_status');
        break;
      case 'in_progress':
        color = const Color(0xFF8B5CF6);
        text = l10n.translate('progress_status');
        break;
      case 'completed':
        color = const Color(0xFF10B981);
        text = l10n.translate('completed_status');
        break;
      case 'cancelled':
        color = const Color(0xFFEF4444);
        text = l10n.translate('cancelled_status');
        break;
      default:
        color = Colors.grey;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
    );
  }

  Widget _buildFilterChips() {
    final l10n = AppLocalizations.of(context);
    final filters = {
      'all': l10n.translate('all'),
      'new': l10n.translate('new_status'),
      'assigned': l10n.translate('assigned_status'),
      'in_progress': l10n.translate('progress_status'),
      'completed': l10n.translate('completed_status'),
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        children: filters.entries.map((entry) {
          final isSelected = _currentStatusFilter == entry.key;
          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ChoiceChip(
              label: Text(entry.value),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _currentStatusFilter = entry.key);
              },
              backgroundColor: Colors.transparent,
              selectedColor: Colors.black.withOpacity(0.05),
              side: BorderSide(color: isSelected ? Colors.black : Colors.grey.withOpacity(0.2)),
              labelStyle: TextStyle(
                color: isSelected ? Colors.black : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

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
              l10n.translate('order_management'),
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
            Text(
              l10n.translate('administrator'),
              style: const TextStyle(fontSize: 9, color: Colors.grey, letterSpacing: 1),
            ),
          ],
        ),
      ),
      body: FutureBuilder(
        future: _loadDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final l10n = AppLocalizations.of(context);
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(l10n.translate('error_label')),
                  const SizedBox(height: 8),
                  Text(snapshot.error.toString(),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  TextButton(onPressed: _loadData, child: Text(l10n.translate('retry'))),
                ],
              ),
            );
          }

          return Consumer<OrderProvider>(
            builder: (context, provider, child) {
              final filteredOrders = provider.orders.where((order) {
                if (_currentStatusFilter == 'all') return true;
                if (_currentStatusFilter == 'new') {
                  return order.status == 'new' || order.status == 'pending';
                }
                return order.status == _currentStatusFilter;
              }).toList();

              return Column(
                children: [
                  _buildFilterChips(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${l10n.translate('found_orders')}: ${filteredOrders.length}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey),
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: Text(l10n.translate('refresh'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          onPressed: _loadData,
                          style: TextButton.styleFrom(foregroundColor: Colors.black),
                        ),
                      ],
                    ),
                  ),
                  if (filteredOrders.isEmpty)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                             Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.withOpacity(0.3)),
                            const SizedBox(height: 16),
                            Text(l10n.translate('no_orders_found'), style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          itemCount: filteredOrders.length,
                          itemBuilder: (context, index) {
                            return _buildOrderCard(filteredOrders[index]);
                          },
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    final clientName = order.client?.name ?? 'Unknown';
    final photographerName = order.photographer?.name ?? 'Not assigned';
    final l10n = AppLocalizations.of(context);

    return InkWell(
      onTap: () => _showOrderDetails(order),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black12, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order.service,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusChip(context, order.status),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoItem(Icons.person_outline, '${l10n.translate('client_label')}: $clientName'),
            const SizedBox(height: 8),
            _buildInfoItem(Icons.camera_alt_outlined, '${l10n.translate('photographer_label')}: $photographerName'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildInfoItem(Icons.calendar_today_outlined, DateFormat('yyyy-MM-dd').format(order.date))),
                const SizedBox(width: 16),
                Expanded(child: _buildInfoItem(Icons.location_on_outlined, order.location)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// Секция назначения фотографа
class _AssignPhotographerSection extends StatefulWidget {
  final Order order;

  const _AssignPhotographerSection({required this.order});

  @override
  State<_AssignPhotographerSection> createState() =>
      _AssignPhotographerSectionState();
}

class _AssignPhotographerSectionState
    extends State<_AssignPhotographerSection> {
  String? _selectedPhotographerId;
  bool _isAssigning = false;

  Future<void> _assignPhotographer() async {
    final l10n = AppLocalizations.of(context);
    if (_selectedPhotographerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.translate('select_photographer'))),
      );
      return;
    }

    setState(() => _isAssigning = true);

    try {
      await context.read<OrderProvider>().updateOrder(
        widget.order.id,
        {
          'photographerId': _selectedPhotographerId,
          'status': 'assigned',
        },
      );

      if (!mounted) return;
      Navigator.pop(context); // Закрыть диалог
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.translate('photographer_assigned')),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAssigning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final photographers = userProvider.users
            .where((user) => user.role == 'photographer')
            .toList();

        if (photographers.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFF59E0B)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.translate('no_photographers_available'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: l10n.translate('select_photographer'),
                prefixIcon: const Icon(Icons.camera_alt_outlined, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              value: _selectedPhotographerId,
              items: photographers.map((photographer) {
                return DropdownMenuItem(
                  value: photographer.id,
                  child: Text(photographer.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedPhotographerId = value);
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: _isAssigning
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _assignPhotographer,
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: Text(l10n.translate('assign_photographer').toUpperCase(), style: const TextStyle(letterSpacing: 1, fontSize: 12, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
