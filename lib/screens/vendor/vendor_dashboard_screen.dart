import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/utils/result.dart';
import '../../models/vendor_stats_model.dart';
import '../../services/auth_service.dart';
import '../../services/vendor_service.dart';
import '../../widgets/admin/error_screen.dart';
import '../../widgets/admin/loading_screen.dart';
import '../../widgets/vendor/dashboard_card.dart';
import '../../widgets/vendor/menu_drawer.dart';

class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen> {
  final DateTime currentMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );
  final DateTime month1 = DateTime(
    DateTime.now().year,
    DateTime.now().month - 1,
  );
  final DateTime month2 = DateTime(
    DateTime.now().year,
    DateTime.now().month - 2,
  );

  String? _storeId;
  VendorStatsModel? _stats;
  bool _isLoading = false;
  bool _isLogout = false;

  Future<void> _fetchStats() async {
    setState(() {
      _isLoading = true;
      _storeId = null;
      _stats = null;
    });

    final Result<String> storeIdResult = await VendorService.getStoreId();

    switch (storeIdResult) {
      case Ok<String>():
        setState(() => _storeId = storeIdResult.value);

        final Result<VendorStatsModel> result =
            await VendorService.getVendorStats(_storeId!);

        switch (result) {
          case Ok<VendorStatsModel>():
            setState(() {
              _stats = result.value;
              _isLoading = false;
            });
          case Error<VendorStatsModel>():
            setState(() => _isLoading = false);

            if (!mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(result.error.toString())));
        }
      case Error<String>():
        setState(() => _isLoading = false);

        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(storeIdResult.error.toString())));
    }
  }

  Future<void> _logout() async {
    setState(() => _isLogout = true);

    final Result<bool> result = await AuthService.logout();

    if (!mounted) return;

    switch (result) {
      case Ok<bool>():
        context.go('/');
        setState(() => _isLogout = false);
      case Error<bool>():
        setState(() => _isLogout = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(result.error.toString())));
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Marketplace'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: _isLogout ? null : _logout,
          ),
        ],
      ),
      drawer: _storeId != null ? VendorMenuDrawer(storeId: _storeId!) : null,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingScreen();
    } else {
      if (_storeId == null && _stats == null) {
        return ErrorScreen(
          errorMessage: 'Henüz mağazanız bulunmuyor. Lütfen önce mağaza oluşturun. !Lik koyulabilir!',
          onPressed: _fetchStats,
        );
      } else if (_storeId != null && _stats == null) {
        return ErrorScreen(
          errorMessage: 'Veriler getirilirken sorun oluştu',
          onPressed: _fetchStats,
        );
      } else {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 8.0,
              vertical: 16.0,
            ),
            child: Column(
              spacing: 8.0,
              children: [
                VendorDashboardCard(
                  title: 'Satışlar',
                  titleValue: '${_stats!.salesStats.total} ₺',
                  list: [
                    (
                      title: DateFormat('MMMM', 'tr_TR').format(currentMonth),
                      value: '${_stats!.salesStats.currentMonth} ₺',
                    ),
                    (
                      title: DateFormat('MMMM', 'tr_TR').format(month1),
                      value: '${_stats!.salesStats.month1} ₺',
                    ),
                    (
                      title: DateFormat('MMMM', 'tr_TR').format(month2),
                      value: '${_stats!.salesStats.month2} ₺',
                    ),
                  ],
                ),
                VendorDashboardCard(
                  title: 'Siparişler',
                  titleValue: _stats!.orderStats.total,
                  list: [
                    (title: 'Bekliyor', value: _stats!.orderStats.pending),
                    (
                      title: 'Hazırlanıyor',
                      value: _stats!.orderStats.preparing,
                    ),
                    (
                      title: 'Teslim Edildi',
                      value: _stats!.orderStats.delivered,
                    ),
                    (
                      title: 'İptal Edildi',
                      value: _stats!.orderStats.cancelled,
                    ),
                  ],
                  buttonTitle: 'Siparişler',
                  onPressed: () => context.push('/vendor/orders/$_storeId'),
                ),
                VendorDashboardCard(
                  title: 'Ürünler',
                  titleValue: _stats!.productStats.total,
                  list: [
                    (title: 'Bekliyor', value: _stats!.productStats.pending),
                    (title: 'Aktif', value: _stats!.productStats.active),
                    (title: 'Pasif', value: _stats!.productStats.passive),
                    (title: 'Reddedildi', value: _stats!.productStats.rejected),
                  ],
                  buttonTitle: 'Ürünler',
                  onPressed: () => context.push('/vendor/products/$_storeId'),
                ),
                Card(
                  child: ListTile(
                    title: const Text(
                      'Stoğu Düşenler',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8.0,
                      children: [
                        const Divider(),
                        ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            for (final product in _stats!.stockStats) ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    product.title,
                                    overflow: TextOverflow.clip,
                                  ),
                                  Text('${product.stockQuantity}'),
                                ],
                              ),
                              const SizedBox(height: 8.0),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
  }
}
