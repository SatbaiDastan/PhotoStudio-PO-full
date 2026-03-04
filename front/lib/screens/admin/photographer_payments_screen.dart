import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/report_provider.dart';
import '../../config/app_localizations.dart';

class PhotographerPaymentsScreen extends StatefulWidget {
  const PhotographerPaymentsScreen({super.key});

  @override
  State<PhotographerPaymentsScreen> createState() =>
      _PhotographerPaymentsScreenState();
}

class _PhotographerPaymentsScreenState
    extends State<PhotographerPaymentsScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  double _percentage = 70.0;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    _endDate = now.isBefore(lastDayOfMonth) ? now : lastDayOfMonth;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPayments();
    });
  }

  Future<void> _loadPayments() async {
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<ReportProvider>().fetchPhotographerPayments(
            startDate: _startDate?.toIso8601String(),
            endDate: _endDate?.toIso8601String(),
            percentage: _percentage,
          );
      setState(() => _isLoaded = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.translate('loading_error')}: $e')),
        );
      }
    }
  }

  Future<void> _selectDateRange() async {
    final now = DateTime.now();
    DateTimeRange? initialRange;
    if (_startDate != null && _endDate != null) {
      final safeEndDate = _endDate!.isAfter(now)
          ? DateTime(now.year, now.month, now.day)
          : _endDate!;
      initialRange = DateTimeRange(start: _startDate!, end: safeEndDate);
    }

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: initialRange,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadPayments();
    }
  }

  Future<void> _selectPercentage() async {
    final l10n = AppLocalizations.of(context);
    final controller =
        TextEditingController(text: _percentage.toStringAsFixed(0));
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('payment_percentage_dialog')),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: '${l10n.translate('payment_percentage')} (%)',
            hintText: '70',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              if (value != null && value > 0 && value <= 100) {
                Navigator.pop(context, value);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(l10n.translate('enter_percentage_hint'))),
                );
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (result != null) {
      setState(() => _percentage = result);
      _loadPayments();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    
    final numberFormat = NumberFormat.currency(
      locale: locale,
      symbol: '₸',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('payments_title')),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: _selectDateRange,
            tooltip: l10n.translate('select_period'),
          ),
          IconButton(
            icon: const Icon(Icons.percent),
            onPressed: _selectPercentage,
            tooltip: l10n.translate('change_percentage'),
          ),
        ],
      ),
      body: Consumer<ReportProvider>(
        builder: (context, reportProvider, child) {
          if (reportProvider.isLoadingPayments) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!_isLoaded) {
            return Center(child: Text(l10n.translate('loading_data')));
          }

          final data = reportProvider.photographerPayments;
          final summary = data['summary'] ?? {};
          final payments = (data['payments'] ?? []) as List;

          if (payments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.payment, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(l10n.translate('no_data_period')),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.calendar_month),
                    label: Text(l10n.translate('change_period')),
                    onPressed: _selectDateRange,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadPayments,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: Colors.blue.shade50,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${l10n.translate('period')}:',
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                          Text(
                            '${DateFormat('dd.MM.yyyy').format(_startDate!)} - ${DateFormat('dd.MM.yyyy').format(_endDate!)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${l10n.translate('payment_percentage')}:',
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                          Text(
                            '${_percentage.toStringAsFixed(0)}%',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.translate('photographers_count'),
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600]),
                              ),
                              Text(
                                '${summary['totalPhotographers'] ?? 0}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                l10n.translate('total_revenue_short'),
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600]),
                              ),
                              Text(
                                numberFormat
                                    .format(summary['totalRevenue'] ?? 0),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${l10n.translate('total_to_pay')}:',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              numberFormat
                                  .format(summary['totalPayments'] ?? 0),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: payments.length,
                    itemBuilder: (context, index) {
                      final payment = payments[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: Text(
                              (payment['name'] ?? '?')
                                  .substring(0, 1)
                                  .toUpperCase(),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(
                            payment['name'] ?? l10n.translate('unknown'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(payment['email'] ?? ''),
                              if (payment['phone'] != null &&
                                  payment['phone'].toString().isNotEmpty)
                                Text(
                                  payment['phone'],
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              const SizedBox(height: 4),
                              Text(
                                '${l10n.translate('orders_count')}: ${payment['totalOrders']} • ${l10n.translate('revenue')}: ${numberFormat.format(payment['totalRevenue'])}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.green.shade200),
                            ),
                            child: Text(
                              numberFormat.format(payment['payment']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
