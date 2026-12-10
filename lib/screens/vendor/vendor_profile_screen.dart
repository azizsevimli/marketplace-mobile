import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/providers/vendor_profile_provider.dart';
import '../../models/store_model.dart';
import '../../models/vendor_model.dart';
import '../../widgets/admin/error_screen.dart';
import '../../widgets/admin/loading_screen.dart';
import '../../widgets/vendor/profile_edit_dialog.dart';

class VendorProfileScreen extends StatefulWidget {
  final String storeId;
  const VendorProfileScreen({super.key, required this.storeId});

  @override
  State<VendorProfileScreen> createState() => _VendorProfileScreenState();
}

class _VendorProfileScreenState extends State<VendorProfileScreen> {
  String get storeId => widget.storeId;

  static const _titleStyle = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.bold,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VendorProfileProvider>().fetchProfile(storeId);
    });
  }

  Future<void> _openVendorEditDialog(VendorModel vendor) async {
    final updated = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => VendorInfoEditDialog(vendor: vendor),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Satıcı bilgileri güncellendi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mağaza Profili')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Consumer<VendorProfileProvider>(
      builder: (context, provider, child) {
        // Yenileme sırasında veri varsa ekran loading'e dönmez.
        if (provider.isLoading && !provider.hasData) {
          return const LoadingScreen();
        }

        if (provider.errorMessage != null) {
          return ErrorScreen(
            errorMessage: provider.errorMessage!,
            onPressed: () => provider.fetchProfile(storeId),
          );
        }

        final vendor = provider.vendor;
        final store = provider.store;

        if (vendor == null || store == null) {
          return const Center(child: Text('Profil bilgileri bulunamıyor.'));
        }

        return RefreshIndicator(
          onRefresh: () => provider.fetchProfile(storeId),
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: 8.0,
              vertical: 16.0,
            ),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [_buildVendorCard(vendor), _buildStoreCard(store)],
          ),
        );
      },
    );
  }

  Card _buildVendorCard(VendorModel vendor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.0,
          children: [
            const Text('Satıcı Bilgileri', style: _titleStyle),
            const Divider(height: 1),
            _buildInfoRow(
              Icons.person_outline_rounded,
              'Ad Soyad',
              '${vendor.firstName} ${vendor.lastName}',
            ),
            _buildInfoRow(Icons.email_outlined, 'E-posta', vendor.email),
            _buildInfoRow(Icons.phone_outlined, 'Telefon', vendor.phone),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _openVendorEditDialog(vendor),
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Bilgileri Düzenle'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Card _buildStoreCard(StoreModel store) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.0,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Mağaza Bilgileri', style: _titleStyle),
                IconButton(
                  tooltip: 'Mağaza Bilgilerini Düzenle',
                  onPressed: () => context.push('/vendor/store-edit/$storeId'),
                  icon: const Icon(Icons.edit_rounded),
                ),
              ],
            ),
            const Divider(height: 1),
            _buildInfoRow(Icons.storefront_outlined, 'Mağaza Adı', store.name),
            _buildInfoRow(
              Icons.description_outlined,
              'Açıklama',
              store.description,
            ),
            _buildInfoRow(Icons.phone_outlined, 'Telefon', store.phone),
            _buildInfoRow(Icons.location_on_outlined, 'Adres', store.address),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String? value) {
    final text = (value == null || value.trim().isEmpty) ? '-' : value;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12.0,
      children: [
        Icon(icon, size: 20.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(text),
            ],
          ),
        ),
      ],
    );
  }
}
