import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_products_provider.dart';
import '../../widgets/admin/error_screen.dart';
import '../../widgets/admin/loading_screen.dart';
import '../../widgets/product_image_area.dart';
import '../../widgets/vendor/change_category_dialog.dart';
import '../../widgets/vendor/product_info_dialog.dart';
import '../../widgets/vendor/product_price_dialog.dart';
import '../../widgets/vendor/stock_dialog.dart';

class VendorProductDetailScreen extends StatefulWidget {
  final String id;
  const VendorProductDetailScreen({super.key, required this.id});

  @override
  State<VendorProductDetailScreen> createState() =>
      _VendorProductDetailScreenState();
}

class _VendorProductDetailScreenState extends State<VendorProductDetailScreen> {
  String get id => widget.id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VendorProductProvider>().fetchProduct(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(id),
        titleTextStyle: const TextStyle(fontSize: 16.0, color: Colors.black),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Consumer<VendorProductProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const LoadingScreen();
        } else {
          if (provider.errorMessage != null) {
            return ErrorScreen(
              errorMessage: provider.errorMessage!,
              onPressed: () => provider.fetchProduct(id),
            );
          } else {
            if (provider.product == null) {
              return ErrorScreen(
                errorMessage: 'Ürün bulunamadı',
                onPressed: () => provider.fetchProduct(id),
              );
            } else {
              return _buildContent(context, provider);
            }
          }
        }
      },
    );
  }

  Widget _buildContent(BuildContext context, VendorProductProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 16.0),
      child: Column(
        children: [
          ProductImageArea(imageList: provider.images),
          TextButton.icon(
            onPressed: () {}, // TODO: resim güncelleme işlemi
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Resimleri düzenle'),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8.0, 2.0, 8.0, 16.0),
              child: Column(
                spacing: 8.0,
                children: [
                  _buildTitleRow(
                    'Ürün Bilgileri',
                    () => ProductInfoDialog.show(
                      context: context,
                      product: provider.product!,
                      onSave: (data) => provider.updateProductInfo(id, data),
                    ),
                  ),
                  _buildSubtitleRow('Başlık', provider.product!.title),
                  _buildSubtitleRow('Açıklama', provider.product!.description),
                  _buildSubtitleRow('ID', provider.product!.id),
                  _buildSubtitleRow('SKU', provider.product!.sku),
                  _buildSubtitleRow('Durum', provider.product!.status.label),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8.0, 2.0, 8.0, 16.0),
              child: Column(
                spacing: 8.0,
                children: [
                  _buildTitleRow(
                    'Stok Bilgileri',
                    () => StockDialog.show(context: context, id: id),
                  ),
                  _buildSubtitleRow(
                    'Stok (Adet)',
                    '${provider.product!.stockQuantity}',
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8.0, 2.0, 8.0, 16.0),
              child: Column(
                spacing: 8.0,
                children: [
                  _buildTitleRow(
                    'Kategori Bilgileri',
                    () => CategoryChangeDialog.show(context: context, id: id),
                  ),
                  _buildSubtitleRow(
                    'Kategori',
                    provider.category?.title ?? 'Seçilmedi',
                  ),
                  _buildSubtitleRow(
                    'Alt Kategori',
                    provider.subcategory?.title ?? 'Seçilmedi',
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8.0, 2.0, 8.0, 16.0),
              child: Column(
                spacing: 8.0,
                children: [
                  _buildTitleRow(
                    'Fiyat Bilgileri',
                    () => ProductPriceDialog.show(
                      context: context,
                      id: id,
                      price: provider.product!.price,
                      discountPrice: provider.product!.discountPrice,
                    ),
                  ),
                  _buildSubtitleRow(
                    'Etiket Fiyatı',
                    '${provider.product!.price.toString()} ₺',
                  ),
                  _buildSubtitleRow(
                    'İndirim',
                    '${provider.product!.discountPrice.toString()} ₺',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Row _buildTitleRow(String title, VoidCallback onPressed) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        IconButton(onPressed: onPressed, icon: const Icon(Icons.edit_outlined)),
      ],
    );
  }

  Row _buildSubtitleRow(String subtitle, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            subtitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(flex: 5, child: Text(value)),
      ],
    );
  }
}
