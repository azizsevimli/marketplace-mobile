double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

int _toInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}

class VendorSalesStatsModel {
  final String period;
  final String granularity;
  final SalesSummaryModel summary;
  final List<RevenuePointModel> revenueSeries;
  final Map<String, int> statusCounts;
  final List<TopProductModel> topProducts;

  const VendorSalesStatsModel({
    required this.period,
    required this.granularity,
    required this.summary,
    required this.revenueSeries,
    required this.statusCounts,
    required this.topProducts,
  });

  bool get hasSales => summary.orderCount > 0;

  factory VendorSalesStatsModel.fromJson(Map<String, dynamic> json) {
    final statusJson = (json['status_counts'] as Map<String, dynamic>?) ?? {};

    return VendorSalesStatsModel(
      period: json['period'] as String,
      granularity: json['granularity'] as String,
      summary: SalesSummaryModel.fromJson(
        json['summary'] as Map<String, dynamic>,
      ),
      revenueSeries: (json['revenue_series'] as List<dynamic>? ?? [])
          .map((e) => RevenuePointModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      statusCounts: statusJson.map(
        (status, count) => MapEntry(status, _toInt(count)),
      ),
      topProducts: (json['top_products'] as List<dynamic>? ?? [])
          .map((e) => TopProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SalesSummaryModel {
  final double totalRevenue;
  final int orderCount;
  final int itemsSold;
  final double averageOrderValue;

  const SalesSummaryModel({
    required this.totalRevenue,
    required this.orderCount,
    required this.itemsSold,
    required this.averageOrderValue,
  });

  factory SalesSummaryModel.fromJson(Map<String, dynamic> json) {
    return SalesSummaryModel(
      totalRevenue: _toDouble(json['total_revenue']),
      orderCount: _toInt(json['order_count']),
      itemsSold: _toInt(json['items_sold']),
      averageOrderValue: _toDouble(json['average_order_value']),
    );
  }
}

class RevenuePointModel {
  final DateTime bucket;
  final double revenue;
  final int orderCount;

  const RevenuePointModel({
    required this.bucket,
    required this.revenue,
    required this.orderCount,
  });

  factory RevenuePointModel.fromJson(Map<String, dynamic> json) {
    return RevenuePointModel(
      bucket: DateTime.parse(json['bucket'] as String),
      revenue: _toDouble(json['revenue']),
      orderCount: _toInt(json['order_count']),
    );
  }
}

class TopProductModel {
  final String productId;
  final String title;
  final int quantitySold;
  final double revenue;

  const TopProductModel({
    required this.productId,
    required this.title,
    required this.quantitySold,
    required this.revenue,
  });

  factory TopProductModel.fromJson(Map<String, dynamic> json) {
    return TopProductModel(
      productId: json['product_id'] as String,
      title: json['title'] as String,
      quantitySold: _toInt(json['quantity_sold']),
      revenue: _toDouble(json['revenue']),
    );
  }
}
