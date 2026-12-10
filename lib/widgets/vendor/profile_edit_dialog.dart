import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_profile_provider.dart';
import '../../core/utils/validations.dart';
import '../../models/vendor_model.dart';

/// Satıcı bilgilerini düzenleme dialogu.
///
/// Başarılı kayıtta `true`, vazgeçilirse `false` döner:
/// `final updated = await showDialog<bool>(...)`
class VendorInfoEditDialog extends StatefulWidget {
  final VendorModel vendor;

  const VendorInfoEditDialog({super.key, required this.vendor});

  @override
  State<VendorInfoEditDialog> createState() => _VendorInfoEditDialogState();
}

class _VendorInfoEditDialogState extends State<VendorInfoEditDialog> {
  VendorModel get vendor => widget.vendor;
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  String? _errorText;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: vendor.firstName);
    _lastNameController = TextEditingController(text: vendor.lastName);
    _emailController = TextEditingController(text: vendor.email);
    _phoneController = TextEditingController(text: vendor.phone ?? '');
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _errorText = null);

    final provider = context.read<VendorProfileProvider>();
    final success = await provider.updateVendor(
      data: {
        if (_firstNameController.text.trim().isNotEmpty)
          'firstName': _firstNameController.text.trim(),
        if (_lastNameController.text.trim().isNotEmpty)
          'lastName': _lastNameController.text.trim(),
        if (_emailController.text.trim().isNotEmpty)
          'email': _emailController.text.trim(),
        if (_phoneController.text.trim().isNotEmpty)
          'phone': _phoneController.text.trim(),
      },
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _errorText =
            provider.vendorSaveError ??
            'Satıcı bilgileri güncellenemedi. Lütfen tekrar dene.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<VendorProfileProvider>().isSavingVendor;

    return AlertDialog(
      title: const Text('Satıcı Bilgilerini Düzenle'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16.0,
            children: [
              TextFormField(
                controller: _firstNameController,
                enabled: !isSaving,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'İsim',
                  border: OutlineInputBorder(),
                ),
                validator: Validations.validateName,
              ),
              TextFormField(
                controller: _lastNameController,
                enabled: !isSaving,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Soyisim',
                  border: OutlineInputBorder(),
                ),
                validator: Validations.validateName,
              ),
              TextFormField(
                controller: _emailController,
                enabled: !isSaving,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'E-posta',
                  border: OutlineInputBorder(),
                ),
                validator: Validations.validateEmail,
              ),
              TextFormField(
                controller: _phoneController,
                enabled: !isSaving,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Telefon',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_errorText != null)
                Text(
                  _errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('İptal'),
        ),
        ElevatedButton(
          onPressed: isSaving ? null : _save,
          child: isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Kaydet'),
        ),
      ],
    );
  }
}
