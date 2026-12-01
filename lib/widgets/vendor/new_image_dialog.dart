import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_products_provider.dart';
import '../../core/utils/images_upload.dart';

class NewImageDialog extends StatefulWidget {
  final File selectedImage;
  final String storeId, productId;
  final int sortOrder;

  const NewImageDialog({
    super.key,
    required this.selectedImage,
    required this.storeId,
    required this.productId,
    required this.sortOrder,
  });

  static Future<void> show({
    required BuildContext context,
    required File selectedImage,
    required String storeId,
    required String productId,
    required int sortOrder,
  }) async {
    return showDialog(
      context: context,
      builder: (context) => NewImageDialog(
        selectedImage: selectedImage,
        storeId: storeId,
        productId: productId,
        sortOrder: sortOrder,
      ),
    );
  }

  @override
  State<NewImageDialog> createState() => _NewImageDialogState();
}

class _NewImageDialogState extends State<NewImageDialog> {
  File get selectedImage => widget.selectedImage;
  String get storeId => widget.storeId;
  String get productId => widget.productId;
  int get sortOrder => widget.sortOrder;

  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,
      child: AlertDialog(
        title: const Text('Resim Ekleme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16.0,
          children: [
            Image.file(selectedImage),
            Text(
              'Seçilen resmi eklemek istediğinize emin misiniz?',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: _isLoading
                ? null
                : () async {
                    setState(() => _isLoading = true);

                    final Object data = await ImagesUploadService.uploadImage(
                      image: selectedImage,
                      bucket: '/images/product-images',
                      sortOrder: sortOrder,
                      storeId: storeId,
                    );

                    if (!context.mounted) return;
                    context.read<VendorProductProvider>().addProductImage(
                      productId,
                      data,
                    );

                    setState(() => _isLoading = false);

                    Navigator.pop(context);
                  },
            child: _isLoading
                ? const CircularProgressIndicator()
                : const Text('Kaydet'),
          ),
        ],
      ),
    );
  }
}
