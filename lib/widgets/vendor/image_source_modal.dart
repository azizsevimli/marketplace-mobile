import 'package:flutter/material.dart';

class ImageSourceModal extends StatelessWidget {
  final BuildContext context;
  final VoidCallback onImageFromGallery;
  final VoidCallback onImageFromCamera;
  final VoidCallback? onRemoveImage;

  const ImageSourceModal({
    super.key,
    required this.context,
    required this.onImageFromGallery,
    required this.onImageFromCamera,
    this.onRemoveImage,
  });

  static Future<void> show({
    required BuildContext context,
    required VoidCallback onImageFromGallery,
    required VoidCallback onImageFromCamera,
    VoidCallback? onRemoveImage,
  }) async {
    return showModalBottomSheet(
      context: context,
      builder: (context) => ImageSourceModal(
        context: context,
        onImageFromGallery: onImageFromGallery,
        onImageFromCamera: onImageFromCamera,
        onRemoveImage: onRemoveImage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: [
        ListTile(
          leading: const Icon(Icons.photo_library),
          title: const Text("Galeriden seç"),
          onTap: onImageFromGallery,
        ),
        ListTile(
          leading: const Icon(Icons.camera),
          title: const Text("Kamera ile çek"),
          onTap: onImageFromCamera,
        ),
        if (onRemoveImage != null) ...[
          ListTile(
            leading: const Icon(Icons.delete),
            title: const Text("Resmi sil"),
            onTap: onRemoveImage!,
          ),
        ],
      ],
    );
  }
}
