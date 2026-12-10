import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_products_provider.dart';

class ProductPriceDialog extends StatefulWidget {
  final String id;
  final double price;
  final double discountPrice;

  const ProductPriceDialog({
    super.key,
    required this.id,
    required this.price,
    required this.discountPrice,
  });

  static Future<void> show({
    required BuildContext context,
    required String id,
    required double price,
    required double discountPrice,
  }) async {
    return showDialog(
      context: context,
      builder: (_) => ProductPriceDialog(
        id: id,
        price: price,
        discountPrice: discountPrice,
      ),
    );
  }

  @override
  State<ProductPriceDialog> createState() => _ProductPriceDialogState();
}

class _ProductPriceDialogState extends State<ProductPriceDialog> {
  String get _id => widget.id;
  double get _price => widget.price;
  double get _discountPrice => widget.discountPrice;

  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();

  bool isLoading = false;

  Future<void> _save() async {
    double? price = double.tryParse(_priceController.text.trim());
    double? discount = double.tryParse(_discountController.text.trim());

    if (price == null || discount == null || (price - discount) < 0) {
      return;
    }

    setState(() => isLoading = true);
    try {
      await context.read<VendorProductProvider>().updatePrice(_id, {
        'price': price,
        'discountPrice': discount,
      });
    } finally {
      setState(() => isLoading = false);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void initState() {
    super.initState();
    _priceController.text = _price.toString();
    _discountController.text = _discountPrice.toString();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ücret Düzenleme'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16.0,
        children: [
          TextFormField(
            controller: _priceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              label: Text('Ücret'),
              hint: Text('Lütfen bir tutar giriniz.'),
            ),
          ),
          TextFormField(
            controller: _discountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              label: Text('İndirim'),
              hint: Text('Lütfen bir tutar giriniz.'),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: isLoading ? null : () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        ElevatedButton(
          onPressed: isLoading ? null : _save,
          child: isLoading
              ? const CircularProgressIndicator()
              : const Text('Kaydet'),
        ),
      ],
    );
  }
}
