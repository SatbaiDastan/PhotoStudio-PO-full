import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import 'my_reviews_screen.dart';
import 'order_details_screen.dart';
import 'photographer_profile_screen.dart';
import 'photographer_galleries_screen.dart';
import '../../config/app_localizations.dart';

class PhotographerOrdersScreen extends StatefulWidget {
  const PhotographerOrdersScreen({super.key});

  @override
  _PhotographerOrdersScreenState createState() => _PhotographerOrdersScreenState();
}

class _PhotographerOrdersScreenState extends State<PhotographerOrdersScreen> {
  late Future<void> _loadDataFuture;
  String _currentStatusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadDataFuture = _loadData();
  }

  Future<void> _loadData() async {
    try {
      if (!mounted) return;
      await context.read<OrderProvider>().fetchOrders();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFF1C1917),
          ),
        );
      }
    }
  }

  Future<void> _updateStatus(String orderId, String status) async {
    final orderProvider = context.read<OrderProvider>();
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      await orderProvider.updateOrder(orderId, {'status': status});
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Status updated'), backgroundColor: Color(0xFF1C1917)),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: const Color(0xFF1C1917)),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: theme.colorScheme.background,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.translate('photographer').toUpperCase(),
                      style: theme.textTheme.labelLarge?.copyWith(
                        letterSpacing: 4,
                        fontSize: 10,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.translate('my_sessions'),
                      style: theme.textTheme.displayMedium,
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.cloud_outlined, size: 24),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const PhotographerGalleriesScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.rate_review_outlined, size: 22),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const PhotographerReviewsScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.blur_on_rounded, size: 28),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const PhotographerProfileScreen())),
              ),
              const SizedBox(width: 16),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            sliver: SliverToBoxAdapter(child: _buildFilterChips(context)),
          ),
          FutureBuilder(
            future: _loadDataFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
              }
              return Consumer<OrderProvider>(
                builder: (context, provider, child) {
                  final filteredOrders = provider.orders.where((order) {
                    if (_currentStatusFilter == 'all') return true;
                    if (_currentStatusFilter == 'new') return order.status == 'assigned' || order.status == 'pending' || order.status == 'confirmed';
                    return order.status == _currentStatusFilter;
                  }).toList();

                  if (filteredOrders.isEmpty) {
                    return SliverFillRemaining(
                      child: Center(child: Text(l10n.translate('no_sessions'), style: theme.textTheme.bodyMedium)),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _buildOrderCard(context, filteredOrders[index]),
                        childCount: filteredOrders.length,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final filters = {
      'all': l10n.translate('all'),
      'new': l10n.translate('active'),
      'completed': l10n.translate('done'),
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.entries.map((entry) {
          final isSelected = _currentStatusFilter == entry.key;
          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ChoiceChip(
              label: Text(entry.value.toUpperCase()),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _currentStatusFilter = entry.key);
              },
              labelStyle: TextStyle(
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.primary,
              ),
              selectedColor: theme.colorScheme.primary,
              backgroundColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2),
                side: BorderSide(color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outline, width: 0.5),
              ),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    return Card(
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => PhotographerOrderDetailsScreen(order: order))),
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      order.service.toUpperCase(),
                      style: theme.textTheme.titleLarge?.copyWith(letterSpacing: 1, fontSize: 16),
                    ),
                  ),
                  Text(
                    order.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildInfoRow(Icons.person_outline, order.client?.name ?? 'Client'),
              _buildInfoRow(Icons.calendar_today_outlined, DateFormat('dd MMM, yyyy').format(order.date)),
              _buildInfoRow(Icons.location_on_outlined, order.location),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              _buildActionButtons(context, order),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF78716C)),
          const SizedBox(width: 16),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: Color(0xFF1C1917)))),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, Order order) {
    final l10n = AppLocalizations.of(context);
    
    if (order.status == 'assigned' || order.status == 'pending' || order.status == 'confirmed') {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => _updateStatus(order.id, 'in_progress'),
          child: Text(l10n.translate('start_work')),
        ),
      );
    }
    
    if (order.status == 'in_progress') {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => _completeOrder(context, order.id),
          child: Text(l10n.translate('upload')),
        ),
      );
    }
    
    return const SizedBox.shrink();
  }

  Future<void> _completeOrder(BuildContext context, String orderId) async {
    final resultController = TextEditingController();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    showDialog(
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
            onPressed: () async {
              final nav = Navigator.of(context);
              if (resultController.text.isNotEmpty) {
                await context.read<OrderProvider>().updateOrder(orderId, {
                  'status': 'completed',
                  'result': resultController.text,
                });
                nav.pop();
              }
            },
            child: Text(l10n.translate('upload'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }
}
