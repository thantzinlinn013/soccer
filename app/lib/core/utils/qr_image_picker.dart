import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

/// Picks an MMQR/payment QR image from the device gallery.
abstract class QrImagePicker {
  Future<Uint8List?> pick();
}

class GalleryQrImagePicker implements QrImagePicker {
  GalleryQrImagePicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 75,
    );
    if (file == null) return null;
    return file.readAsBytes();
  }
}
