import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../core/utils/result.dart';
import '../models/category_model.dart';
import '../models/order_item_model.dart';
import '../models/product_model.dart';
import '../models/store_model.dart';
import '../models/vendor_model.dart';
import '../models/vendor_sales_stats_model.dart';
import '../models/vendor_stats_model.dart';

class VendorService {
  static final _dio = DioClient.dio;
  static Options get _auth => Options(extra: {'requiresAuth': true});

  static Future<Result<String>> getStoreId() async {
    try {
      final response = await _dio.get('/vendor/store-id', options: _auth);

      if (response.data['success']) {
        final String storeId = response.data['result']['id'];
        return Result.ok(storeId);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<VendorModel>> getVendorProfile() async {
    try {
      final response = await _dio.get('/vendor/profile', options: _auth);

      if (response.data['success']) {
        final VendorModel vendor = VendorModel.fromJson(
          response.data['result'],
        );

        return Result.ok(vendor);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<VendorModel>> updateVendorProfile(Object data) async {
    try {
      final response = await _dio.patch(
        '/vendor/profile',
        data: data,
        options: _auth,
      );

      if (response.data['success']) {
        final VendorModel vendor = VendorModel.fromJson(
          response.data['result'],
        );

        return Result.ok(vendor);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<StoreModel>> getStoreProfile() async {
    try {
      final response = await _dio.get('/vendor/store', options: _auth);

      if (response.data['success']) {
        final StoreModel store = StoreModel.fromJson(response.data['result']);

        return Result.ok(store);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<StoreModel>> updateStoreProfile(Object data) async {
    try {
      final response = await _dio.patch(
        '/store/my/update',
        data: data,
        options: _auth,
      );

      if (response.data['success']) {
        final StoreModel store = StoreModel.fromJson(response.data['result']);

        return Result.ok(store);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<VendorStatsModel>> getVendorStats(String storeId) async {
    try {
      final response = await _dio.get('/vendor/$storeId', options: _auth);

      if (response.data['success']) {
        final VendorStatsModel vendorStats = VendorStatsModel.fromJson(
          response.data['result'],
        );

        return Result.ok(vendorStats);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<List<ProductModel>>> getProducts(String storeId) async {
    try {
      final response = await _dio.get(
        '/vendor/products/$storeId',
        options: _auth,
      );

      if (response.data['success']) {
        final List<dynamic> responseList = response.data['result'];

        final List<ProductModel> products = responseList
            .map((i) => ProductModel.fromJson(Map<String, dynamic>.from(i)))
            .toList();

        return Result.ok(products);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<ProductModel>> getProductDetail(String id) async {
    try {
      final response = await _dio.get('/vendor/product/$id', options: _auth);

      if (response.data['success']) {
        final ProductModel product = ProductModel.fromJson(
          response.data['result'],
        );

        return Result.ok(product);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<List<CategoryModel>>> getCategoriesWithSub() async {
    try {
      final response = await _dio.get('/vendor/categories', options: _auth);

      if (response.data['success']) {
        final List<dynamic> responseList = response.data['categories'];

        final List<CategoryModel> categories = responseList
            .map((i) => CategoryModel.fromJson(Map<String, dynamic>.from(i)))
            .toList();

        return Result.ok(categories);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<ProductModel>> createProduct({
    required Object data,
  }) async {
    try {
      final response = await _dio.post('/product', data: data, options: _auth);

      if (response.data['success']) {
        final ProductModel product = ProductModel.fromJson(
          response.data['result'],
        );

        return Result.ok(product);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(Exception('Body: ${e.response?.data}'));
    }
  }

  static Future<Result<ProductImageModel>> addProductImage({
    required String productId,
    required Object data,
  }) async {
    try {
      final response = await _dio.post(
        '/product/image/$productId',
        data: data,
        options: _auth,
      );

      if (response.data['success']) {
        final ProductImageModel image = ProductImageModel.fromJson(
          response.data['result'],
        );

        return Result.ok(image);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(Exception('Body: ${e.response?.data}'));
    }
  }

  static Future<Result<List<ProductImageModel>>> updateProductImage({
    required String productId,
    required Object data,
  }) async {
    try {
      final response = await _dio.put(
        '/product/image/$productId',
        data: data,
        options: _auth,
      );

      if (response.data['success']) {
        final List<dynamic> responseList = response.data['result'];

        final List<ProductImageModel> images = responseList
            .map(
              (i) => ProductImageModel.fromJson(Map<String, dynamic>.from(i)),
            )
            .toList();

        return Result.ok(images);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(Exception('Body: ${e.response?.data}'));
    }
  }

  static Future<Result<ProductModel>> updateProductInfo({
    required String id,
    required Object data,
  }) async {
    try {
      final response = await _dio.patch(
        '/product/detail/$id',
        data: data,
        options: _auth,
      );

      if (response.data['success']) {
        final ProductModel product = ProductModel.fromJson(
          response.data['result'],
        );

        return Result.ok(product);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<ProductModel>> updateProductCategory({
    required String id,
    required Object data,
  }) async {
    try {
      final response = await _dio.patch(
        '/product/category/$id',
        data: data,
        options: _auth,
      );

      if (response.data['success']) {
        final ProductModel product = ProductModel.fromJson(
          response.data['result'],
        );

        return Result.ok(product);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<ProductModel>> updateProductStock({
    required String id,
    required Object data,
  }) async {
    try {
      final response = await _dio.patch(
        '/product/stock/$id',
        data: data,
        options: _auth,
      );

      if (response.data['success']) {
        final ProductModel product = ProductModel.fromJson(
          response.data['result'],
        );

        return Result.ok(product);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<ProductModel>> updateProductPrice({
    required String id,
    required Object data,
  }) async {
    try {
      final response = await _dio.patch(
        '/product/price/$id',
        data: data,
        options: _auth,
      );

      if (response.data['success']) {
        final ProductModel product = ProductModel.fromJson(
          response.data['result'],
        );

        return Result.ok(product);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<List<Map<String, dynamic>>>> getOrders({
    required String id,
  }) async {
    try {
      final response = await _dio.get('/vendor/orders/$id', options: _auth);

      if (response.data['success']) {
        final List<dynamic> responseList = response.data['result'];

        final List<Map<String, dynamic>> orders = responseList
            .map((i) => Map<String, dynamic>.from(i))
            .toList();

        return Result.ok(orders);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<List<OrderItemModel>>> getOrderItems({
    required String orderId,
    required Object data,
  }) async {
    try {
      final response = await _dio.get(
        '/vendor/order/$orderId',
        data: data,
        options: _auth,
      );

      if (response.data['success']) {
        final List<dynamic> responseList = response.data['result'];

        final List<OrderItemModel> orders = responseList
            .map((i) => OrderItemModel.fromJson(Map<String, dynamic>.from(i)))
            .toList();

        return Result.ok(orders);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<List<OrderItemModel>>> updateOrderItems({
    required Object data,
  }) async {
    try {
      final response = await _dio.patch(
        '/order-item',
        data: data,
        options: _auth,
      );

      if (response.data['success']) {
        final List<dynamic> responseList = response.data['result'];

        final List<OrderItemModel> orders = responseList
            .map((i) => OrderItemModel.fromJson(Map<String, dynamic>.from(i)))
            .toList();

        return Result.ok(orders);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }

  static Future<Result<VendorSalesStatsModel>> getSalesStats({
    required String storeId,
    required Object data,
  }) async {
    try {
      final response = await _dio.get(
        '/stats/stores/$storeId/sales',
        data: data,
        options: _auth,
      );

      if (response.data['success']) {
        final VendorSalesStatsModel product = VendorSalesStatsModel.fromJson(
          response.data['result'],
        );

        return Result.ok(product);
      } else {
        return Result.error(Exception('Hatalı sonuç'));
      }
    } on DioException catch (e) {
      return Result.error(e);
    }
  }
}
