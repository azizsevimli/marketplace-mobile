import 'package:flutter/foundation.dart';

import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../services/vendor_service.dart';
import '../utils/result.dart';

class VendorProductProvider extends ChangeNotifier {
  ProductModel? _product;
  List<ProductModel> _products = [];
  List<ProductImageModel> _images = [];
  List<CategoryModel> _categories = [];
  CategoryModel? _category;
  SubcategoryModel? _subcategory;
  String? _errorMessage;
  bool _isLoading = false;
  bool _isCreating = false;
  bool _isAdding = false;
  bool _isUpdatingInfo = false;

  ProductModel? get product => _product;
  List<ProductModel> get products => _products;
  List<ProductImageModel> get images => _images;
  List<CategoryModel> get categories => _categories;
  CategoryModel? get category => _category;
  SubcategoryModel? get subcategory => _subcategory;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;

  bool get isAdding => _isAdding;
  bool get isUpdatingInfo => _isUpdatingInfo;

  Future<void> _findCategories(
    String? categoryId,
    String? subcategoryId,
  ) async {
    if (categoryId != null && subcategoryId != null) {
      _category = _categories.where((c) => c.id == categoryId).firstOrNull;
      _subcategory = _category!.subcategories
          .where((s) => s.id == subcategoryId)
          .firstOrNull;
    } else if (categoryId != null && subcategoryId == null) {
      _category = _categories.where((c) => c.id == categoryId).firstOrNull;
      _subcategory = null;
    } else {
      _category = null;
      _subcategory = null;
    }
  }

  Future<void> fetchProducts(String storeId) async {
    _isLoading = true;
    _errorMessage = null;
    _products = [];
    notifyListeners();

    final Result<List<ProductModel>> result = await VendorService.getProducts(
      storeId,
    );

    switch (result) {
      case Ok<List<ProductModel>>():
        _products = result.value;
        await fetchCategories();
      case Error<List<ProductModel>>():
        _errorMessage = result.error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchProduct(String id) async {
    _isLoading = true;
    _product = null;
    _images = [];
    notifyListeners();

    final Result<ProductModel> result = await VendorService.getProductDetail(
      id,
    );

    switch (result) {
      case Ok<ProductModel>():
        _product = result.value;
        _images = product!.productImages;
        await _findCategories(_product!.categoryId, _product!.subcategoryId);
      case Error<ProductModel>():
        _errorMessage = result.error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchCategories() async {
    _categories = [];
    notifyListeners();

    final Result<List<CategoryModel>> result =
        await VendorService.getCategoriesWithSub();

    switch (result) {
      case Ok<List<CategoryModel>>():
        _categories = result.value;
      case Error<List<CategoryModel>>():
        debugPrint(result.error.toString());
    }

    notifyListeners();
  }

  Future<void> createProduct(String storeId, Object data) async {
    _isCreating = true;
    _errorMessage = null;
    notifyListeners();

    final Result<ProductModel> result = await VendorService.createProduct(
      data: data,
    );

    switch (result) {
      case Ok<ProductModel>():
        fetchProducts(storeId);
      case Error<ProductModel>():
        _errorMessage = result.error.toString();
    }

    _isCreating = false;
    notifyListeners();
  }

  Future<void> addProductImage(String productId, Object data) async {
    _isAdding = true;
    _errorMessage = null;
    notifyListeners();

    final Result<ProductImageModel> result =
        await VendorService.addProductImage(productId: productId, data: data);

    switch (result) {
      case Ok<ProductImageModel>():
        fetchProduct(productId);
      case Error<ProductImageModel>():
        _errorMessage = result.error.toString();
    }

    _isAdding = false;
    notifyListeners();
  }

  Future<void> updateProductImages(String productId, Object data) async {
    _isAdding = true;
    _errorMessage = null;
    notifyListeners();

    final Result<List<ProductImageModel>> result =
        await VendorService.updateProductImage(
          productId: productId,
          data: data,
        );

    switch (result) {
      case Ok<List<ProductImageModel>>():
        fetchProduct(productId);
      case Error<List<ProductImageModel>>():
        _errorMessage = result.error.toString();
    }

    _isAdding = false;
    notifyListeners();
  }

  Future<void> updateProductInfo(String id, Object data) async {
    _isUpdatingInfo = true;
    _errorMessage = null;
    notifyListeners();

    final Result<ProductModel> result = await VendorService.updateProductInfo(
      id: id,
      data: data,
    );

    _isUpdatingInfo = false;
    _isLoading = true;
    notifyListeners();

    switch (result) {
      case Ok<ProductModel>():
        _product = result.value;
      case Error<ProductModel>():
        _errorMessage = result.error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateCategory(String id, Object data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final Result<ProductModel> result =
        await VendorService.updateProductCategory(id: id, data: data);

    switch (result) {
      case Ok<ProductModel>():
        _product = result.value;
        _findCategories(_product!.categoryId, _product!.subcategoryId);
      case Error<ProductModel>():
        _errorMessage = result.error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateStock(String id, Object data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final Result<ProductModel> result = await VendorService.updateProductStock(
      id: id,
      data: data,
    );

    switch (result) {
      case Ok<ProductModel>():
        _product = result.value;
      case Error<ProductModel>():
        _errorMessage = result.error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updatePrice(String id, Object data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final Result<ProductModel> result = await VendorService.updateProductPrice(
      id: id,
      data: data,
    );

    switch (result) {
      case Ok<ProductModel>():
        _product = result.value;
      case Error<ProductModel>():
        _errorMessage = result.error.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}
