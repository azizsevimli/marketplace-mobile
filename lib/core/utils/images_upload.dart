import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ImagesUploadService {
  static Future<List<Map<String, dynamic>>> uploadImages({
    required List<File> images,
    required String bucket,
    required String storeId,
  }) async {
    try {
      final SupabaseStorageClient client = Supabase.instance.client.storage;
      List<Map<String, dynamic>> urls = [];

      for (int index = 0; index < images.length; index++) {
        final image = images[index];

        final bytes = await image.readAsBytes();
        final ext = image.path.split(Platform.pathSeparator).last.contains('.')
            ? image.path
                  .split(Platform.pathSeparator)
                  .last
                  .split('.')
                  .last
                  .toLowerCase()
            : 'jpg';
        final path =
            'product-images/$storeId/${DateTime.now().millisecondsSinceEpoch}.$ext';

        await client
            .from(bucket)
            .uploadBinary(
              path,
              bytes,
              fileOptions: FileOptions(
                contentType: ext == 'png' ? 'image/png' : 'image/jpeg',
              ),
            );

        final url = client.from(bucket).getPublicUrl(path);

        urls.add({'imageUrl': url, 'sortOrder': index, 'supaPath': path});
      }

      return urls;
    } on StorageException catch (e) {
      debugPrint('Yükleme hatası: ${e.message}');
      return [];
    } catch (e) {
      debugPrint('Bir hata oluştu: $e');
      return [];
    }
  }

  static Future<Object> uploadImage({
    required File image,
    required String bucket,
    required int sortOrder,
    required String storeId,
  }) async {
    try {
      final SupabaseStorageClient client = Supabase.instance.client.storage;

      final bytes = await image.readAsBytes();
      final ext = image.path.split(Platform.pathSeparator).last.contains('.')
          ? image.path
                .split(Platform.pathSeparator)
                .last
                .split('.')
                .last
                .toLowerCase()
          : 'jpg';
      final path = '$storeId/${DateTime.now().millisecondsSinceEpoch}.$ext';

      await client
          .from(bucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              contentType: ext == 'png' ? 'image/png' : 'image/jpeg',
            ),
          );

      final url = client.from(bucket).getPublicUrl(path);

      final Object data = {
        'imageUrl': url,
        'sortOrder': sortOrder,
        'supaPath': path,
      };

      debugPrint(data.toString());

      return data;
    } on StorageException catch (e) {
      debugPrint('Yükleme hatası: ${e.message}');
      return [];
    } catch (e) {
      debugPrint('Bir hata oluştu: $e');
      return [];
    }
  }
}
