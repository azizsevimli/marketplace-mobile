import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_products_provider.dart';
import '../../widgets/admin/error_screen.dart';
import '../../widgets/admin/loading_screen.dart';

class VendorProductsScreen extends StatefulWidget {
  final String storeId;
  const VendorProductsScreen({super.key, required this.storeId});

  @override
  State<VendorProductsScreen> createState() => _VendorProductsScreenState();
}

class _VendorProductsScreenState extends State<VendorProductsScreen> {
  String get storeId => widget.storeId;

  @override
  void initState() {
    super.initState();
    debugPrint(storeId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VendorProductProvider>().fetchProducts(storeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ürünler')),
      body: _buildBody(),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildBody() {
    return Consumer<VendorProductProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const LoadingScreen();
        }

        if (provider.errorMessage != null) {
          return ErrorScreen(
            errorMessage: provider.errorMessage!,
            onPressed: () => provider.fetchProducts(storeId),
          );
        } else {
          if (provider.products.isEmpty) {
            return const Center(child: Text('Ürün bulunmuyor.'));
          } else {
            return ListView.builder(
              itemCount: provider.products.length,
              itemBuilder: (context, index) {
                final product = provider.products[index];
                final date = DateFormat(
                  'dd MMMM yyyy - HH.mm (UTC)',
                  'tr_TR',
                ).format(product.createdAt);

                return ListTile(
                  title: Text(product.title),
                  subtitle: Text('Kayıt Tarihi: $date'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => context.push(
                    '/vendor/product/${product.id}',
                    extra: {'storeId': storeId},
                  ),
                );
              },
            );
          }
        }
      },
    );
  }

  FloatingActionButton _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () =>
          context.push('/vendor/product/new', extra: {'storeId': storeId}),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Yeni Ürün'),
    );
  }
}
