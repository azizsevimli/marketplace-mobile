import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_stats_provider.dart';
import '../../models/stats_period.dart';
import '../../models/vendor_sales_stats_model.dart';
import '../../widgets/admin/error_screen.dart';
import '../../widgets/admin/loading_screen.dart';

class VendorStatsScreen extends StatefulWidget {
  final String storeId;
  const VendorStatsScreen({super.key, required this.storeId});

  @override
  State<VendorStatsScreen> createState() => _VendorStatsScreenState();
}

class _VendorStatsScreenState extends State<VendorStatsScreen> {
  String get storeId => widget.storeId;

  static const _titleStyle = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.bold,
  );

  static const _statusLabels = <String, String>{
    'PENDING': 'Bekleyen',
    'CONFIRMED': 'Onaylanan',
    'PREPARING': 'Hazırlanan',
    'SHIPPED': 'Kargoda',
    'DELIVERED': 'Teslim Edilen',
    'CANCELLED': 'İptal Edilen',
  };

  final _currency = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');
  final _compact = NumberFormat.compact(locale: 'tr_TR');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VendorStatsProvider>().fetchStats(storeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Satış İstatistikleri')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Consumer<VendorStatsProvider>(
      builder: (context, provider, child) {
        // Dönem değişirken veri varsa ekran loading'e dönmez.
        if (provider.isLoading && !provider.hasData) {
          return const LoadingScreen();
        }

        if (provider.errorMessage != null) {
          return ErrorScreen(
            errorMessage: provider.errorMessage!,
            onPressed: () => provider.fetchStats(storeId),
          );
        }

        final stats = provider.stats;
        if (stats == null) {
          return const Center(child: Text('İstatistik bulunamıyor.'));
        }

        return Column(
          children: [
            if (provider.isLoading) const LinearProgressIndicator(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => provider.fetchStats(storeId),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(4.0),
                  children: [
                    _buildPeriodSelector(provider),
                    const SizedBox(height: 4.0),
                    _buildSummaryCards(stats.summary),
                    _buildRevenueCard(stats),
                    _buildStatusCard(stats.statusCounts),
                    _buildTopProductsCard(stats.topProducts),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPeriodSelector(VendorStatsProvider provider) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<StatsPeriod>(
        showSelectedIcon: false,
        segments: [
          for (final period in StatsPeriod.values)
            ButtonSegment(value: period, label: Text(period.label)),
        ],
        selected: {provider.period},
        onSelectionChanged: (selection) =>
            provider.fetchStats(storeId, period: selection.first),
      ),
    );
  }

  Widget _buildSummaryCards(SalesSummaryModel summary) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Column(
        spacing: 8.0,
        children: [
          Row(
            spacing: 8.0,
            children: [
              Expanded(
                child: _buildSummaryCard(
                  Icons.payments_outlined,
                  'Toplam Ciro',
                  _currency.format(summary.totalRevenue),
                ),
              ),
              Expanded(
                child: _buildSummaryCard(
                  Icons.receipt_long_outlined,
                  'Sipariş Sayısı',
                  '${summary.orderCount}',
                ),
              ),
            ],
          ),
          Row(
            spacing: 8.0,
            children: [
              Expanded(
                child: _buildSummaryCard(
                  Icons.inventory_2_outlined,
                  'Satılan Adet',
                  '${summary.itemsSold}',
                ),
              ),
              Expanded(
                child: _buildSummaryCard(
                  Icons.shopping_basket_outlined,
                  'Ort. Sipariş Tutarı',
                  _currency.format(summary.averageOrderValue),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Card _buildSummaryCard(IconData icon, String label, String value) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4.0,
          children: [
            Row(
              spacing: 8.0,
              children: [
                Icon(icon, size: 18.0),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Card _buildRevenueCard(VendorSalesStatsModel stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.0,
          children: [
            const Text('Ciro Grafiği', style: _titleStyle),
            const Divider(height: 1),
            if (!stats.hasSales)
              _buildEmptyText('Bu dönemde satış yok.')
            else
              SizedBox(height: 220.0, child: _buildRevenueChart(stats)),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChart(VendorSalesStatsModel stats) {
    final series = stats.revenueSeries;
    final colorScheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelSmall;

    final maxRevenue = series.fold<double>(
      0,
      (max, point) => point.revenue > max ? point.revenue : max,
    );
    final maxY = maxRevenue == 0 ? 1.0 : maxRevenue * 1.15;
    final labelStep = _labelStep(stats.granularity, series.length);

    return BarChart(
      BarChartData(
        maxY: maxY,
        gridData: const FlGridData(drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        barGroups: [
          for (var i = 0; i < series.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: series[i].revenue,
                  width: series.length > 20 ? 6.0 : 12.0,
                  color: colorScheme.primary,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(3.0),
                  ),
                ),
              ],
            ),
        ],
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44.0,
              getTitlesWidget: (value, meta) {
                // En üstteki etiket yuvarlak olmayan bir değer olur, gösterme.
                if (value == meta.max) return const SizedBox.shrink();
                return SideTitleWidget(
                  meta: meta,
                  child: Text(_compact.format(value), style: labelStyle),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28.0,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 ||
                    index >= series.length ||
                    index % labelStep != 0) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    _bucketLabel(series[index].bucket, stats.granularity),
                    style: labelStyle,
                  ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => colorScheme.inverseSurface,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final point = series[group.x];
              final label = _bucketLabel(point.bucket, stats.granularity);
              return BarTooltipItem(
                '$label\n${_currency.format(point.revenue)}',
                TextStyle(
                  color: colorScheme.onInverseSurface,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Card _buildStatusCard(Map<String, int> statusCounts) {
    final total = statusCounts.values.fold<int>(0, (sum, count) => sum + count);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.0,
          children: [
            const Text('Sipariş Durumları', style: _titleStyle),
            Text(
              'Ürün kalemi sayısına göre',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Divider(height: 1),
            if (total == 0)
              _buildEmptyText('Bu dönemde sipariş yok.')
            else
              for (final entry in _statusLabels.entries)
                _buildStatusRow(
                  entry.value,
                  statusCounts[entry.key] ?? 0,
                  total,
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, int count, int total) {
    return Row(
      spacing: 12.0,
      children: [
        SizedBox(width: 110.0, child: Text(label)),
        Expanded(
          child: LinearProgressIndicator(
            value: count / total,
            minHeight: 8.0,
            borderRadius: BorderRadius.circular(4.0),
          ),
        ),
        SizedBox(width: 32.0, child: Text('$count', textAlign: TextAlign.end)),
      ],
    );
  }

  Card _buildTopProductsCard(List<TopProductModel> products) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('En Çok Satan Ürünler', style: _titleStyle),
            const SizedBox(height: 12.0),
            const Divider(height: 1),
            if (products.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: _buildEmptyText('Bu dönemde satış yok.'),
              )
            else
              for (var i = 0; i < products.length; i++)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(radius: 14.0, child: Text('${i + 1}')),
                  title: Text(
                    products[i].title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text('${products[i].quantitySold} adet'),
                  trailing: Text(
                    _currency.format(products[i].revenue),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyText(String text) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Text(text),
      ),
    );
  }

  /// Grafikte kaç çubukta bir etiket gösterileceği.
  int _labelStep(String granularity, int length) {
    switch (granularity) {
      case 'hour':
        return 6;
      case 'day':
        return length <= 7 ? 1 : 5;
      default:
        return 1;
    }
  }

  String _bucketLabel(DateTime bucket, String granularity) {
    switch (granularity) {
      case 'hour':
        return DateFormat('HH:mm').format(bucket);
      case 'day':
        return DateFormat('d MMM', 'tr_TR').format(bucket);
      default:
        return DateFormat('MMM', 'tr_TR').format(bucket);
    }
  }
}
