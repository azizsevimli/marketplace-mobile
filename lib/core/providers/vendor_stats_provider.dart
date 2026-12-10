import 'package:flutter/foundation.dart';

import '../../models/stats_period.dart';
import '../../models/vendor_sales_stats_model.dart';
import '../../services/vendor_service.dart';
import '../utils/result.dart';

class VendorStatsProvider extends ChangeNotifier {
  VendorSalesStatsModel? _stats;
  StatsPeriod _period = StatsPeriod.month;
  String? _storeId;

  bool _isLoading = true;
  String? _errorMessage;

  int _requestId = 0;

  VendorSalesStatsModel? get stats => _stats;
  StatsPeriod get period => _period;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasData => _stats != null;

  Future<void> fetchStats(String storeId, {StatsPeriod? period}) async {
    if (_storeId != storeId) _stats = null;
    _storeId = storeId;
    if (period != null) _period = period;

    final requestId = ++_requestId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Result<VendorSalesStatsModel> result =
          await VendorService.getSalesStats(
            storeId: storeId,
            data: {'period': _period.value},
          );

      switch (result) {
        case Ok<VendorSalesStatsModel>():
          if (requestId == _requestId) _stats = result.value;
        case Error<VendorSalesStatsModel>():
          if (requestId == _requestId) {
            _errorMessage = result.error.toString();
          }
      }
    } catch (e) {
      if (requestId == _requestId) _errorMessage = e.toString();
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }
}
