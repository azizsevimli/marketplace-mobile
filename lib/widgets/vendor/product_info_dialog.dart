import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_products_provider.dart';
import '../../core/utils/validations.dart';
import '../../models/product_model.dart';
import '../../models/product_status.dart';
import '../admin/status_dropdown.dart';

class ProductInfoDialog extends StatefulWidget {
  final ProductModel product;
  final ValueChanged<Object> onSave;
  const ProductInfoDialog({
    super.key,
    required this.product,
    required this.onSave,
  });

  static Future<void> show({
    required BuildContext context,
    required ProductModel product,
    required ValueChanged<Object> onSave,
  }) async {
    return showDialog(
      context: context,
      builder: (_) => ProductInfoDialog(product: product, onSave: onSave),
    );
  }

  @override
  State<ProductInfoDialog> createState() => _ProductInfoDialogState();
}

class _ProductInfoDialogState extends State<ProductInfoDialog> {
  ProductModel get _product => widget.product;
  ValueChanged<Object> get _onSave => widget.onSave;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController skuController = TextEditingController();

  String? selectedStatus;

  Future<void> handleSaveInfo() async {
    if (_formKey.currentState!.validate()) {
      final String title = titleController.text.trim();
      final String description = descriptionController.text.trim();
      final String sku = skuController.text.trim();
      final String status = selectedStatus ?? _product.status.value;

      final Object data = {
        'title': title,
        'description': description,
        'sku': sku,
        'status': status,
      };

      _onSave(data);
    }
  }

  @override
  void initState() {
    super.initState();
    titleController.text = _product.title;
    descriptionController.text = _product.description;
    skuController.text = _product.sku;
    selectedStatus = _product.status.value;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    skuController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Consumer<VendorProductProvider>(
      builder: (context, provider, child) => AlertDialog(
        contentPadding: const EdgeInsets.all(16.0),
        title: const Text('Bilgileri Düzenle'),
        content: SizedBox(
          width: size.width * 0.9,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16.0,
              children: [
                TextFormField(
                  controller: titleController,
                  validator: (value) => Validations.validateName(value),
                  keyboardType: TextInputType.name,
                  decoration: const InputDecoration(label: Text('Başlık')),
                ),
                TextFormField(
                  minLines: 1,
                  maxLines: 8,
                  maxLength: 255,
                  controller: descriptionController,
                  validator: (value) => Validations.validateName(value),
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(label: Text('Açıklama')),
                ),
                TextFormField(
                  controller: skuController,
                  validator: (value) => Validations.validateName(value),
                  keyboardType: TextInputType.name,
                  decoration: const InputDecoration(label: Text('SKU')),
                ),
                if (_product.status == ProductStatus.approved ||
                    _product.status == ProductStatus.passive)
                  StatusDropdown<ProductStatus>(
                    onSelected: (status) {
                      setState(() {
                        selectedStatus = status?.value;
                      });
                    },
                    selectedStatus: _product.status,
                    statusList: [
                      DropdownMenuEntry<ProductStatus>(
                        value: ProductStatus.passive,
                        label: ProductStatus.passive.label,
                      ),
                      DropdownMenuEntry<ProductStatus>(
                        value: ProductStatus.approved,
                        label: ProductStatus.approved.label,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: provider.isUpdatingInfo
                ? null
                : () async {
                    await handleSaveInfo();
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  }, // Kaydetme fonksiyonu
            child: provider.isUpdatingInfo
                ? const CircularProgressIndicator()
                : const Text('Kaydet'),
          ),
        ],
      ),
    );
  }
}
