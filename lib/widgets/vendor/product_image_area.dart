import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'image_source_modal.dart';

class VendorProductImageArea extends StatefulWidget {
  final List<File> selectedImages;
  final void Function(File, int?) onSelectImage;
  final ValueChanged<int> onRemoveImage;

  const VendorProductImageArea({
    super.key,
    required this.selectedImages,
    required this.onSelectImage,
    required this.onRemoveImage,
  });

  @override
  State<VendorProductImageArea> createState() => _VendorProductImageAreaState();
}

class _VendorProductImageAreaState extends State<VendorProductImageArea> {
  List<File> get selectedImages => widget.selectedImages;
  void Function(File, int?) get _onSelectImage => widget.onSelectImage;
  ValueChanged<int> get _onRemoveImage => widget.onRemoveImage;

  Future<void> _pickNewImage({required ImageSource source, int? index}) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      _onSelectImage(File(pickedFile.path), index);
    }
  }

  void _removeImage(int index) {
    _onRemoveImage(index);

    Navigator.pop(context);
  }

  Future<void> _showModal() async {
    await ImageSourceModal.show(
      context: context,
      onImageFromGallery: () {
        Navigator.pop(context);
        _pickNewImage(source: ImageSource.gallery);
      },
      onImageFromCamera: () {
        Navigator.pop(context);
        _pickNewImage(source: ImageSource.camera);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    return Container(
      padding: const EdgeInsets.all(0.0),
      child: selectedImages.isEmpty
          ? Column(
              children: [
                const Text('Henüz görsel eklenmedi'),
                TextButton.icon(
                  onPressed: () => ImageSourceModal.show(
                    context: context,
                    onImageFromGallery: () {
                      Navigator.pop(context);
                      _pickNewImage(source: ImageSource.gallery);
                    },
                    onImageFromCamera: () {
                      Navigator.pop(context);
                      _pickNewImage(source: ImageSource.camera);
                    },
                  ),
                  label: const Text('Resim ekle'),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            )
          : GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
              ),
              children: [
                for (int i = 0; i < selectedImages.length; i++)
                  _buildImageBox(context, size, i),
                if (selectedImages.length < 6)
                  GestureDetector(
                    onTap: _showModal,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.add_photo_alternate_outlined,
                          size: size.width * 0.075,
                          color: Colors.cyan,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  GestureDetector _buildImageBox(BuildContext context, Size size, int index) {
    return GestureDetector(
      onTap: () => ImageSourceModal.show(
        context: context,
        onImageFromGallery: () {
          Navigator.pop(context);
          _pickNewImage(source: ImageSource.gallery, index: index);
        },
        onImageFromCamera: () {
          Navigator.pop(context);
          _pickNewImage(source: ImageSource.camera, index: index);
        },
        onRemoveImage: () => _removeImage(index),
      ),
      child: SizedBox(
        width: size.width * 0.15,
        height: size.width * 0.15,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.0),
          clipBehavior: Clip.antiAlias,
          child: _buildImagePreview(selectedImages[index]),
        ),
      ),
    );
  }

  Widget _buildImagePreview(File image) {
    if (kIsWeb) {
      return Image.network(
        image.path,
        width: 100,
        height: 100,
        fit: BoxFit.fill,
      );
    }
    return Image.file(image, width: 100, height: 100, fit: BoxFit.cover);
  }
}
