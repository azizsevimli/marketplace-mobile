import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_profile_provider.dart';

class StoreEditScreen extends StatefulWidget {
  final String storeId;
  const StoreEditScreen({super.key, required this.storeId});

  @override
  State<StoreEditScreen> createState() => _StoreEditScreenState();
}

class _StoreEditScreenState extends State<StoreEditScreen> {
  String get storeId => widget.storeId;

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    // Mağaza bilgisi profil ekranında yüklendiği için provider'dan okunur.
    final store = context.read<VendorProfileProvider>().store;
    _nameController = TextEditingController(text: store?.name ?? '');
    _descriptionController = TextEditingController(
      text: store?.description ?? '',
    );
    _emailController = TextEditingController(text: store?.email ?? '');
    _phoneController = TextEditingController(text: store?.phone ?? '');
    _addressController = TextEditingController(text: store?.address ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final provider = context.read<VendorProfileProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final success = await provider.updateStore(
      data: {
        'id': storeId,
        if (_nameController.text.trim().isNotEmpty)
          'name': _nameController.text.trim(),
        if (_descriptionController.text.trim().isNotEmpty)
          'description': _descriptionController.text.trim(),
        if (_phoneController.text.trim().isNotEmpty)
          'phone': _phoneController.text.trim(),
        if (_emailController.text.trim().isNotEmpty)
          'email': _emailController.text.trim(),
        if (_addressController.text.trim().isNotEmpty)
          'address': _addressController.text.trim(),
      },
    );

    if (!mounted) return;

    if (success) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Mağaza bilgileri güncellendi.')),
      );
      context.pop();
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            provider.storeSaveError ??
                'Mağaza bilgileri güncellenemedi. Lütfen tekrar dene.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VendorProfileProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mağaza Bilgilerini Düzenle')),
      body: provider.store == null
          ? const Center(child: Text('Mağaza bilgisi bulunamıyor.'))
          : _buildForm(provider.isSavingStore),
    );
  }

  Widget _buildForm(bool isSaving) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          spacing: 16.0,
          children: [
            TextFormField(
              controller: _nameController,
              enabled: !isSaving,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Mağaza Adı',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Mağaza adı zorunludur.';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _descriptionController,
              enabled: !isSaving,
              keyboardType: TextInputType.multiline,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Açıklama',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            TextFormField(
              controller: _emailController,
              enabled: !isSaving,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            TextFormField(
              controller: _phoneController,
              enabled: !isSaving,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Telefon',
                border: OutlineInputBorder(),
              ),
            ),
            TextFormField(
              controller: _addressController,
              enabled: !isSaving,
              keyboardType: TextInputType.streetAddress,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Adres',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSaving ? null : _save,
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Değişiklikleri Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
