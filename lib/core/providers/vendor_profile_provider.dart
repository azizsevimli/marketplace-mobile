import 'package:flutter/foundation.dart';

import '../../models/store_model.dart';
import '../../models/vendor_model.dart';
import '../../services/vendor_service.dart';
import '../utils/result.dart';

/// Satıcı profili ve mağaza profili ekranlarının durumunu yönetir.
///
/// Kullanan ekranlar:
/// - VendorProfileScreen (satıcı + mağaza kartları)
/// - VendorInfoEditDialog (satıcı bilgilerini düzenleme)
/// - VendorStoreEditScreen (mağaza bilgilerini düzenleme)
class VendorProfileProvider extends ChangeNotifier {
  VendorModel? _vendor;
  StoreModel? _store;
  String? _storeId;

  // İlk açılışta fetchProfile çağrılana kadar "yükleniyor" kabul edilir.
  bool _isLoading = true;
  String? _errorMessage;

  bool _isSavingVendor = false;
  String? _vendorSaveError;

  bool _isSavingStore = false;
  String? _storeSaveError;

  VendorModel? get vendor => _vendor;
  StoreModel? get store => _store;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasData => _vendor != null || _store != null;

  bool get isSavingVendor => _isSavingVendor;
  String? get vendorSaveError => _vendorSaveError;

  bool get isSavingStore => _isSavingStore;
  String? get storeSaveError => _storeSaveError;

  Future<void> fetchProfile(String storeId) async {
    if (_storeId != storeId) {
      _vendor = null;
      _store = null;
    }
    _storeId = storeId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final (vendorResult, storeResult) = await (
        VendorService.getVendorProfile(),
        VendorService.getStoreProfile(),
      ).wait;

      switch (vendorResult) {
        case Ok<VendorModel>():
          _vendor = vendorResult.value;
        case Error<VendorModel>():
          _errorMessage = vendorResult.error.toString();
      }

      switch (storeResult) {
        case Ok<StoreModel>():
          _store = storeResult.value;
        case Error<StoreModel>():
          _errorMessage = storeResult.error.toString();
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateVendor({required Map<String, dynamic> data}) async {
    _isSavingVendor = true;
    _vendorSaveError = null;
    notifyListeners();

    try {
      final Result<VendorModel> result =
          await VendorService.updateVendorProfile(data);

      switch (result) {
        case Ok<VendorModel>():
          _vendor = result.value;
          return true;
        case Error<VendorModel>():
          _vendorSaveError = result.error.toString();
          return false;
      }
    } catch (e) {
      _vendorSaveError = e.toString();
      return false;
    } finally {
      _isSavingVendor = false;
      notifyListeners();
    }
  }

  Future<bool> updateStore({required Map<String, dynamic> data}) async {
    _isSavingStore = true;
    _storeSaveError = null;
    notifyListeners();

    try {
      final Result<StoreModel> result = await VendorService.updateStoreProfile(
        data,
      );

      switch (result) {
        case Ok<StoreModel>():
          _store = result.value;
          return true;
        case Error<StoreModel>():
          _storeSaveError = result.error.toString();
          return false;
      }
    } catch (e) {
      _storeSaveError = e.toString();
      return false;
    } finally {
      _isSavingStore = false;
      notifyListeners();
    }
  }
}
