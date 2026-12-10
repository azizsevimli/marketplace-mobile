import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_products_provider.dart';
import '../../models/category_model.dart';

class CategoryChangeDialog extends StatefulWidget {
  final String id;
  const CategoryChangeDialog({super.key, required this.id});

  static Future<void> show({
    required BuildContext context,
    required String id,
  }) {
    return showDialog(
      context: context,
      builder: (_) => CategoryChangeDialog(id: id),
    );
  }

  @override
  State<CategoryChangeDialog> createState() => _CategoryChangeDialogState();
}

class _CategoryChangeDialogState extends State<CategoryChangeDialog> {
  String get id => widget.id;
  bool isLoading = false;
  CategoryModel? selectedCategory;
  SubcategoryModel? selectedSubcategory;

  @override
  void initState() {
    super.initState();
    final provider = context.read<VendorProductProvider>();
    selectedCategory = provider.category;
    selectedSubcategory = provider.subcategory;
  }

  Future<void> _save() async {
    setState(() => isLoading = true);
    try {
      await context.read<VendorProductProvider>().updateCategory(id, {
        'categoryId': selectedCategory?.id,
        'subcategoryId': selectedSubcategory?.id,
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<VendorProductProvider>().categories;

    return AlertDialog(
      contentPadding: const EdgeInsets.all(16.0),
      title: const Text('Kategori Düzenleme'),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width * 0.9,
        child: Column(
          spacing: 16.0,
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownMenu<CategoryModel>(
              label: const Text('Kategori'),
              expandedInsets: EdgeInsets.zero,
              initialSelection: selectedCategory,
              onSelected: (value) => setState(() {
                selectedCategory = value;
                selectedSubcategory = null;
              }),
              dropdownMenuEntries: [
                for (final c in categories)
                  DropdownMenuEntry(value: c, label: c.title),
              ],
            ),
            DropdownMenu<SubcategoryModel>(
              key: ValueKey(selectedCategory),
              label: const Text('Alt Kategori'),
              hintText: selectedCategory == null
                  ? 'Önce kategori seçiniz'
                  : null,
              expandedInsets: EdgeInsets.zero,
              enabled: selectedCategory != null,
              initialSelection: selectedSubcategory,
              onSelected: (value) =>
                  setState(() => selectedSubcategory = value),
              dropdownMenuEntries: [
                for (final s in selectedCategory?.subcategories ?? [])
                  DropdownMenuEntry(value: s, label: s.title),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isLoading ? null : () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        ElevatedButton(
          onPressed: (isLoading) ? null : _save,
          child: isLoading
              ? const CircularProgressIndicator()
              : const Text('Kaydet'),
        ),
      ],
    );
  }
}
