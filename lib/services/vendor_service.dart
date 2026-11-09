import 'package:dio/dio.dart';

import '../core/network/dio_client.dart';
import '../core/utils/result.dart';
import '../models/product_model.dart';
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
}
