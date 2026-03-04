import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/report_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/report_service.dart';
import '../../config/app_localizations.dart';
import 'photographer_payments_screen.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  late Future<void> _fetchSummaryFuture;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _fetchSummaryFuture = _loadData();
  }

  Future<void> _loadData() async {
    await Provider.of<ReportProvider>(context, listen: false).fetchSummary();
  }

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    await _loadData();
    setState(() => _isRefreshing = false);
  }

  Future<void> _downloadReport(String format) async {
    final l10n = AppLocalizations.of(context);
    final token = context.read<AuthProvider>().token;
    final reportService = ReportService(token);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      await reportService.downloadReport(format);
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text(l10n.translate('downloading_report')),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('${l10n.translate('download_error')}: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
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
              l10n.translate('reports_statistics'),
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
            Text(
              l10n.translate('administrator'),
              style: const TextStyle(fontSize: 9, color: Colors.grey, letterSpacing: 1),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: _isRefreshing
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh_rounded, color: Colors.black),
            onPressed: _isRefreshing ? null : _refresh,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder(
        future: _fetchSummaryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded, size: 48, color: theme.colorScheme.error.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _refresh,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: Text(l10n.translate('retry').toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ),
                ],
              ),
            );
          }

          return Consumer<ReportProvider>(
            builder: (context, reportProvider, child) {
              final summary = reportProvider.summary;
              if (summary.isEmpty) {
                final errorText = reportProvider.summaryError;
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        errorText == null
                            ? Icons.analytics_outlined
                            : Icons.error_outline_rounded,
                        size: 48,
                        color: Colors.grey.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        errorText == null
                            ? l10n.translate('no_data')
                            : l10n.translate('loading_error'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        errorText ?? l10n.translate('create_orders_hint'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _refresh,
                        child: Text(l10n.translate('retry')),
                      ),
                    ],
                  ),
                );
              }

              final totalRevenue = _asNum(summary['totalRevenue']);
              final totalOrders = _asInt(summary['totalOrders']);
              final avgOrderPrice = _asNum(summary['avgOrderPrice']);
              final completionRate = _asDouble(summary['completionRate']);
              final userStats = summary['userStats'] ?? {};
              final ordersByStatus = summary['ordersByStatus'] ?? {};
              final topPhotographersByOrders = summary['topPhotographersByOrders'] ?? [];
              final topPhotographersByRating = summary['topPhotographersByRating'] ?? [];
              final ordersByMonth = summary['ordersByMonth'] ?? [];

              final numberFormat = NumberFormat.currency(locale: 'ru_RU', symbol: '₸', decimalDigits: 0);

              return RefreshIndicator(
                onRefresh: _refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader(l10n.translate('key_metrics')),
                      const SizedBox(height: 16),
                      _buildKeyMetricsGrid(context, totalOrders, totalRevenue, avgOrderPrice, completionRate, userStats, numberFormat),

                      const SizedBox(height: 48),
                      if (ordersByMonth.isNotEmpty) ...[
                        _buildSectionHeader(l10n.translate('order_dynamics')),
                        const SizedBox(height: 24),
                        _buildMonthlyChart(context, ordersByMonth),
                        const SizedBox(height: 48),
                      ],

                      if (ordersByStatus.isNotEmpty) ...[
                        _buildSectionHeader(l10n.translate('status_distribution')),
                        const SizedBox(height: 24),
                        _buildStatusDistribution(context, ordersByStatus),
                        const SizedBox(height: 48),
                      ],

                      if (topPhotographersByOrders.isNotEmpty) ...[
                        _buildSectionHeader(l10n.translate('top_photographers_orders')),
                        const SizedBox(height: 24),
                        _buildTopPhotographers(context, topPhotographersByOrders, true),
                        const SizedBox(height: 48),
                      ],

                      if (topPhotographersByRating.isNotEmpty) ...[
                        _buildSectionHeader(l10n.translate('top_photographers_rating')),
                        const SizedBox(height: 24),
                        _buildTopPhotographers(context, topPhotographersByRating, false),
                        const SizedBox(height: 48),
                      ],

                      _buildSectionHeader(l10n.translate('photographer_payments')),
                      const SizedBox(height: 24),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.grey.withOpacity(0.1)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), shape: BoxShape.circle),
                            child: const Icon(Icons.payments_outlined, color: Colors.green, size: 20),
                          ),
                          title: Text(l10n.translate('payments_calc'), style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(l10n.translate('payments_desc'), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => PhotographerPaymentsScreen()));
                          },
                        ),
                      ),

                      const SizedBox(height: 48),
                      _buildSectionHeader(l10n.translate('export_reports')),
                      const SizedBox(height: 24),
                      _buildExportButtons(context),
                      const SizedBox(height: 64),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold, color: Colors.grey),
    );
  }

  Widget _buildKeyMetricsGrid(
    BuildContext context,
    int totalOrders,
    num totalRevenue,
    num avgOrderPrice,
    double completionRate,
    Map<String, dynamic> userStats,
    NumberFormat numberFormat,
  ) {
    final l10n = AppLocalizations.of(context);
    return GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.4,
      children: [
        _buildMetricCard(l10n.translate('orders'), totalOrders.toString(), Icons.shopping_bag_outlined, const Color(0xFF3B82F6)),
        _buildMetricCard(l10n.translate('total_revenue_label'), numberFormat.format(totalRevenue), Icons.monetization_on_outlined, const Color(0xFF10B981)),
        _buildMetricCard(l10n.translate('avg_order_price'), numberFormat.format(avgOrderPrice), Icons.receipt_long_outlined, const Color(0xFFF59E0B)),
        _buildMetricCard(l10n.translate('completion_rate'), '${completionRate.toStringAsFixed(1)}%', Icons.check_circle_outline_rounded, const Color(0xFF06B6D4)),
        _buildMetricCard(l10n.translate('client_label'), (userStats['client'] ?? 0).toString(), Icons.person_outline_rounded, const Color(0xFF8B5CF6)),
        _buildMetricCard(l10n.translate('photographer_label'), (userStats['photographer'] ?? 0).toString(), Icons.camera_alt_outlined, const Color(0xFFEC4899)),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(title.toUpperCase(), style: TextStyle(fontSize: 8, letterSpacing: 0.5, fontWeight: FontWeight.bold, color: color.withOpacity(0.6)), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildMonthlyChart(BuildContext context, List<dynamic> ordersByMonth) {
    final theme = Theme.of(context);
    final spots = <FlSpot>[];
    for (int i = 0; i < ordersByMonth.length; i++) {
      spots.add(FlSpot(i.toDouble(), (ordersByMonth[i]['count'] ?? 0).toDouble()));
    }

    return Container(
      height: 240,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.grey.withOpacity(0.1))),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 1, getDrawingHorizontalLine: (v) => FlLine(color: Colors.grey.withOpacity(0.05), strokeWidth: 1)),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, getTitlesWidget: (v, m) => Text(v.toInt().toString(), style: const TextStyle(fontSize: 10, color: Colors.grey)))),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30, getTitlesWidget: (v, m) {
              if (v.toInt() >= 0 && v.toInt() < ordersByMonth.length) {
                final month = ordersByMonth[v.toInt()]['month'].toString().split('-')[1];
                return Padding(padding: const EdgeInsets.only(top: 8), child: Text(month, style: const TextStyle(fontSize: 10, color: Colors.grey)));
              }
              return const SizedBox.shrink();
            })),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.black,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: FlDotData(show: true, getDotPainter: (s, p, b, i) => FlDotCirclePainter(radius: 3, color: Colors.black, strokeWidth: 2, strokeColor: Colors.white)),
              belowBarData: BarAreaData(show: true, color: Colors.black.withOpacity(0.05)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusDistribution(BuildContext context, Map<String, dynamic> ordersByStatus) {
    final l10n = AppLocalizations.of(context);
    final statusTranslate = {
      'new': l10n.translate('new_status'),
      'assigned': l10n.translate('assigned_status'),
      'in_progress': l10n.translate('progress_status'),
      'completed': l10n.translate('completed_status'),
      'cancelled': l10n.translate('cancelled_status'),
      'archived': l10n.translate('archived_status'),
    };

    final statusColors = {
      'new': const Color(0xFF3B82F6),
      'assigned': const Color(0xFFF59E0B),
      'in_progress': const Color(0xFF8B5CF6),
      'completed': const Color(0xFF10B981),
      'cancelled': const Color(0xFFEF4444),
      'archived': Colors.grey,
    };

    final total = ordersByStatus.values.fold<num>(0, (sum, val) => sum + val);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.grey.withOpacity(0.1))),
      child: Column(
        children: ordersByStatus.entries.map((entry) {
          final count = entry.value as num;
          final percentage = total > 0 ? (count / total * 100) : 0.0;
          final color = statusColors[entry.key] ?? Colors.grey;

          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(statusTranslate[entry.key] ?? entry.key, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    Text('$count (${percentage.toStringAsFixed(1)}%)', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(value: total > 0 ? count / total : 0, backgroundColor: color.withOpacity(0.1), color: color, minHeight: 6),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTopPhotographers(BuildContext context, List<dynamic> photographers, bool byOrders) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.grey.withOpacity(0.1))),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: photographers.length,
        separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.withOpacity(0.1)),
        itemBuilder: (context, index) {
          final p = photographers[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            leading: CircleAvatar(
              radius: 18,
              backgroundColor: _getMedalColor(index).withOpacity(0.1),
              child: Text('${index + 1}', style: TextStyle(color: _getMedalColor(index), fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            title: Text(p['name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(p['email'] ?? '', style: const TextStyle(fontSize: 11, color: Colors.grey)),
            trailing: byOrders
                ? Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(100)), child: Text('${p['orderCount']} orders', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        _asDouble(p['rating']).toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  double _asDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  num _asNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '') ?? 0;
  }

  Color _getMedalColor(int index) {
    if (index == 0) return const Color(0xFFF59E0B);
    if (index == 1) return const Color(0xFF94A3B8);
    if (index == 2) return const Color(0xFFB45309);
    return Colors.grey;
  }

  Widget _buildExportButtons(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(child: _buildExportBtn(l10n.translate('download_pdf'), Icons.picture_as_pdf_outlined, () => _downloadReport('pdf'))),
        const SizedBox(width: 16),
        Expanded(child: _buildExportBtn(l10n.translate('download_csv'), Icons.table_chart_outlined, () => _downloadReport('csv'))),
      ],
    );
  }

  Widget _buildExportBtn(String label, IconData icon, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label.toUpperCase(), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1)),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 20), side: BorderSide(color: Colors.grey.withOpacity(0.2)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), foregroundColor: Colors.black),
    );
  }
}
