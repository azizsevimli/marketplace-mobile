import 'package:flutter/foundation.dart';

import '../../models/product_model.dart';
import '../../services/vendor_service.dart';
import '../utils/result.dart';

class VendorProductProvider extends ChangeNotifier {
  List<ProductModel> _products = [];
  String? _errorMessage;
  bool _isLoading = false;

  List<ProductModel> get products => _products;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  Future<void> fetchProducts(String storeId) async {
    _isLoading = true;
    _products = [];
    notifyListeners();

    final Result<List<ProductModel>> result = await VendorService.getProducts(
      storeId,
    );

    switch (result) {
      case Ok<List<ProductModel>>():
        _products = result.value;
      case Error<List<ProductModel>>():
        _errorMessage = result.error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}
