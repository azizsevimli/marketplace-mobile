import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/product_model.dart';

// Supabase'deki (public) bucket adı
const String kBucket = 'images/product-images';

/// Kaydet'e basılınca çağrılır.
/// [ordered]: Ekrandaki son sıra (index = yeni sortOrder).
/// [removed]: Kullanıcının sildiği resimler.
typedef SaveProductImages = Future<void> Function(
  List<ProductImageModel> ordered,
  List<ProductImageModel> removed,
);

class ProductImagesDialog extends StatefulWidget {
  final List<ProductImageModel> images;
  final SaveProductImages onSave;

  const ProductImagesDialog({
    super.key,
    required this.images,
    required this.onSave,
  });

  /// Kaydedildiyse true döner (listeyi yeniden yüklemek için kullan).
  static Future<bool?> show(
    BuildContext context, {
    required List<ProductImageModel> images,
    required SaveProductImages onSave,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ProductImagesDialog(images: images, onSave: onSave),
    );
  }

  @override
  State<ProductImagesDialog> createState() => _ProductImagesDialogState();
}

class _ProductImagesDialogState extends State<ProductImagesDialog> {
  final SupabaseStorageClient client = Supabase.instance.client.storage;

  late final List<ProductImageModel> _items;
  late final List<int> _initialOrder;
  final List<ProductImageModel> _removed = [];
  bool _saving = false;

  bool get _orderChanged {
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].id != _initialOrder[i]) return true;
    }
    return false;
  }

  bool get _hasChanges => _removed.isNotEmpty || _orderChanged;

  void _onReorderItem(int oldIndex, int newIndex) {
    setState(() {
      final item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
  }

  void _remove(int index) {
    setState(() {
      _removed.add(_items.removeAt(index));
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);

    try {
      await widget.onSave(List.of(_items), List.of(_removed));

      await _deleteFromStorage(_removed.map((e) => e.supaPath).toList());

      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      _showMessage('Kaydedilemedi: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteFromStorage(List<String> paths) async {
    final valid = paths.where((p) => p.isNotEmpty).toList();
    if (valid.isEmpty) return;
    try {
      await client.from('images').remove(valid);
    } catch (_) {}
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  void initState() {
    super.initState();
    _items = [...widget.images]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    _initialOrder = _items.map((e) => e.id).toList();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return PopScope(
      canPop: !_saving,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 480, maxHeight: maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Ürün resimleri',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '${_items.length} resim • Sıralamak için sürükle ya da okları kullan',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: _items.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(child: Text('Resim kalmadı')),
                        )
                      : ReorderableListView.builder(
                          shrinkWrap: true,
                          buildDefaultDragHandles: false,
                          itemCount: _items.length,
                          onReorderItem: _onReorderItem,
                          itemBuilder: (context, index) => _buildRow(index),
                        ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(false),
                      child: const Text('İptal'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      // Değişiklik yoksa gereksiz istek atılmasın
                      onPressed: (_saving || !_hasChanges) ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Kaydet'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(int index) {
    final item = _items[index];

    return Padding(
      key: ValueKey(item.id), // ReorderableListView için zorunlu
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            enabled: !_saving,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.drag_handle),
            ),
          ),
          const SizedBox(width: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Image.network(
                item.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (c, o, s) =>
                    const Icon(Icons.broken_image_outlined),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Resim ${index + 1}', overflow: TextOverflow.ellipsis),
          ),
          _iconButton(
            tooltip: 'Sil',
            icon: Icons.delete_outline,
            onPressed: _saving ? null : () => _remove(index),
          ),
        ],
      ),
    );
  }

  Widget _iconButton({
    required String tooltip,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: 22,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      visualDensity: VisualDensity.compact,
    );
  }
}

class ProductImageChanges {
  ProductImageChanges._(this.reordered, this.removedIds);

  /// Sırası değişen resimler: {id, sortOrder}
  final List<Map<String, dynamic>> reordered;

  /// Silinen resimlerin id'leri
  final List<int> removedIds;

  bool get isEmpty => reordered.isEmpty && removedIds.isEmpty;

  factory ProductImageChanges.from(
    List<ProductImageModel> ordered,
    List<ProductImageModel> removed,
  ) {
    final reordered = <Map<String, dynamic>>[];

    for (var i = 0; i < ordered.length; i++) {
      if (ordered[i].sortOrder != i) {
        reordered.add({'id': ordered[i].id, 'sortOrder': i});
      }
    }

    return ProductImageChanges._(reordered, removed.map((e) => e.id).toList());
  }

  Map<String, dynamic> toJson() => {
    'reordered': reordered,
    'removedIds': removedIds,
  };
}
