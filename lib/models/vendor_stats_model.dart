class VendorStatsModel {
  OrderStats orderStats;
  SalesStats salesStats;
  ProductStats productStats;
  List<StockStats> stockStats;

  VendorStatsModel({
    required this.orderStats,
    required this.salesStats,
    required this.productStats,
    required this.stockStats,
  });

  factory VendorStatsModel.fromJson(Map<String, dynamic> json) {
    return VendorStatsModel(
      orderStats: OrderStats.fromJson(json['orderStats']),
      salesStats: SalesStats.fromJson(json['salesStats']),
      productStats: ProductStats.fromJson(json['productStats']),
      stockStats: (json['stockStats'] as List<dynamic>)
          .map((j) => StockStats.fromJson(j))
          .toList(),
    );
  }
}

class OrderStats {
  String total;
  String pending;
  String preparing;
  String delivered;
  String cancelled;

  OrderStats({
    required this.total,
    required this.pending,
    required this.preparing,
    required this.delivered,
    required this.cancelled,
  });

  factory OrderStats.fromJson(Map<String, dynamic> json) {
    return OrderStats(
      total: json['total'],
      pending: json['pending'],
      preparing: json['preparing'],
      delivered: json['delivered'],
      cancelled: json['cancelled'],
    );
  }
}

class SalesStats {
  double total;
  double currentMonth;
  double month1;
  double month2;

  SalesStats({
    required this.total,
    required this.currentMonth,
    required this.month1,
    required this.month2,
  });

  factory SalesStats.fromJson(Map<String, dynamic> json) {
    return SalesStats(
      total: double.parse(json['total_sales']),
      currentMonth: double.parse(json['current_month']),
      month1: double.parse(json['month_1']),
      month2: double.parse(json['month_2']),
    );
  }
}

class ProductStats {
  String total;
  String pending;
  String active;
  String passive;
  String rejected;

  ProductStats({
    required this.total,
    required this.pending,
    required this.active,
    required this.passive,
    required this.rejected,
  });

  factory ProductStats.fromJson(Map<String, dynamic> json) {
    return ProductStats(
      total: json['total'],
      pending: json['pending'],
      active: json['active'],
      passive: json['passive'],
      rejected: json['rejected'],
    );
  }
}

class StockStats {
  String id;
  String title;
  int stockQuantity;

  StockStats({
    required this.id,
    required this.title,
    required this.stockQuantity,
  });

  factory StockStats.fromJson(Map<String, dynamic> json) {
    return StockStats(
      id: json['id'],
      title: json['title'],
      stockQuantity: json['stock_quantity'],
    );
  }
}
