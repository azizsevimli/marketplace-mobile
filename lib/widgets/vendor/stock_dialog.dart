import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_products_provider.dart';

class StockDialog extends StatefulWidget {
  final String id;
  const StockDialog({super.key, required this.id});

  static Future<void> show({
    required BuildContext context,
    required String id,
  }) async {
    return showDialog(
      context: context,
      builder: (_) => StockDialog(id: id),
    );
  }

  @override
  State<StockDialog> createState() => _StockDialogState();
}

class _StockDialogState extends State<StockDialog> {
  String get id => widget.id;

  final TextEditingController _controller = TextEditingController();
  late int stock;
  bool isLoading = false;

  Future<void> _save() async {
    setState(() => isLoading = true);
    if (stock < 0) return;
    try {
      await context.read<VendorProductProvider>().updateStock(id, {
        'stockQuantity': stock,
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
        Navigator.pop(context);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    final provider = context.read<VendorProductProvider>();
    setState(() => stock = provider.product!.stockQuantity);
    _controller.text = stock.toString();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: const EdgeInsets.all(16.0),
      title: const Text('Stok Düzenleme'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            decoration: InputDecoration(
              prefixIcon: IconButton(
                onPressed: () => setState(() {
                  if (stock > 0) {
                    stock--;
                    _controller.text = stock.toString();
                  }
                }),
                icon: const Icon(Icons.remove_rounded),
              ),
              suffixIcon: IconButton(
                onPressed: () => setState(() {
                  stock++;
                  _controller.text = stock.toString();
                }),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
            textAlign: TextAlign.center,
            controller: _controller,
            keyboardType: TextInputType.number,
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
