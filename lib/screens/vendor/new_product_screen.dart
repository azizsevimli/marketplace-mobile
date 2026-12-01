import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_products_provider.dart';
import '../../core/utils/images_upload.dart';
import '../../core/utils/validations.dart';
import '../../models/category_model.dart';
import '../../widgets/vendor/product_image_area.dart';

class NewProductScreen extends StatefulWidget {
  final String storeId;
  const NewProductScreen({super.key, required this.storeId});

  @override
  State<NewProductScreen> createState() => _NewProductScreenState();
}

class _NewProductScreenState extends State<NewProductScreen> {
  String get _storeId => widget.storeId;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _skuController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  CategoryModel? selectedCategory;
  SubcategoryModel? selectedSubcategory;

  List<File> selectedImages = [];

  bool _isCreating = false;

  Future<void> _save(VendorProductProvider provider) async {
    try {
      setState(() => _isCreating = true);
      if (_formKey.currentState!.validate()) {
        final String title = _titleController.text.trim();
        final String description = _descriptionController.text.trim();
        final String sku = _skuController.text.trim();
        final int stock = int.parse(_stockController.text.trim());
        final double price = double.parse(_priceController.text.trim());

        final imageUrls = await ImagesUploadService.uploadImages(
          images: selectedImages,
          bucket: "images",
          storeId: _storeId,
        );

        await provider.createProduct(_storeId, {
          'storeId': _storeId,
          'categoryId': selectedCategory?.id,
          'subcategoryId': selectedSubcategory?.id,
          'title': title,
          'description': description,
          'sku': sku,
          'stockQuantity': stock,
          'price': price,
          'images': imageUrls,
        });

        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => _isCreating = false);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VendorProductProvider>().fetchCategories();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _skuController.dispose();
    _stockController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Ürün')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 16.0),
      child: Form(key: _formKey, child: _buildFormColumn()),
    );
  }

  Column _buildFormColumn() {
    return Column(
      spacing: 16.0,
      children: [
        VendorProductImageArea(
          selectedImages: selectedImages,
          onSelectImage: (image, index) {
            if (index != null) {
              setState(() {
                selectedImages[index] = image;
              });
            } else {
              setState(() {
                selectedImages.add(image);
              });
            }
          },
          onRemoveImage: (index) => setState(() {
            selectedImages.removeAt(index);
          }),
        ),
        TextFormField(
          minLines: 1,
          maxLines: 2,
          maxLength: 64,
          controller: _titleController,
          validator: Validations.validateName,
          keyboardType: TextInputType.text,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
            labelText: 'Başlık',
            hintText: 'Lütfen bir başlık giriniz',
          ),
        ),
        TextFormField(
          minLines: 1,
          maxLines: 8,
          maxLength: 255,
          controller: _descriptionController,
          validator: Validations.validateName,
          keyboardType: TextInputType.text,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
            labelText: 'Açıklama',
            hintText: 'Lütfen açıklama giriniz',
          ),
        ),
        TextFormField(
          controller: _skuController,
          keyboardType: TextInputType.text,
          validator: Validations.validateName,
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
            labelText: 'SKU',
            hintText: 'Lütfen sku giriniz',
          ),
        ),
        TextFormField(
          controller: _stockController,
          validator: Validations.validateInteger,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
            labelText: 'Stok',
            hintText: 'Lütfen stok giriniz',
            suffixText: 'Adet',
          ),
        ),
        TextFormField(
          controller: _priceController,
          keyboardType: TextInputType.number,
          validator: Validations.validateDouble,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*[.]?\d{0,2}')),
          ],
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 8.0),
            labelText: 'Ücret',
            hintText: 'Lütfen ücret giriniz',
            suffixText: '₺',
          ),
        ),
        _buildCategoryDropdown(),
        _buildSubcategoryDropdown(),
        _buildSaveButton(),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Consumer<VendorProductProvider>(
      builder: (context, provider, child) => DropdownMenu<CategoryModel>(
        expandedInsets: EdgeInsets.zero,
        decorationBuilder: (context, controller) => const InputDecoration(
          floatingLabelBehavior: FloatingLabelBehavior.always,
          labelText: 'Kategori',
          hintText: 'Kategori seçiniz',
        ),
        onSelected: (value) => setState(() => selectedCategory = value),
        dropdownMenuEntries: provider.categories
            .map((c) => DropdownMenuEntry(value: c, label: c.title))
            .toList(),
      ),
    );
  }

  Widget _buildSubcategoryDropdown() {
    return DropdownMenu<SubcategoryModel>(
      key: ValueKey(selectedCategory),
      expandedInsets: EdgeInsets.zero,
      decorationBuilder: (context, controller) => InputDecoration(
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelText: 'Alt Kategori',
        hintText: selectedCategory == null
            ? 'Önce kategori seçiniz'
            : 'Alt kategori seçiniz',
      ),
      onSelected: (value) => setState(() => selectedSubcategory = value),
      dropdownMenuEntries: selectedCategory != null
          ? selectedCategory!.subcategories
                .map((s) => DropdownMenuEntry(value: s, label: s.title))
                .toList()
          : [],
    );
  }

  Widget _buildSaveButton() {
    return Consumer<VendorProductProvider>(
      builder: (context, provider, child) => ElevatedButton(
        onPressed: _isCreating ? null : () => _save(provider),
        child: _isCreating
            ? const CircularProgressIndicator()
            : const Text('Kaydet'),
      ),
    );
  }
}
