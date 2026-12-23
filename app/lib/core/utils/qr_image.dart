import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Server limit for `paymentQrImage` (data URL length).
const int maxQrImageChars = 600000;

/// Encodes picked image bytes as a data URL accepted by `PATCH /settings`.
///
/// Returns `null` when the format is unsupported or the image cannot be
/// compressed below [maxChars]. JPEG/PNG/WebP inputs are supported.
String? encodeQrImageDataUrl(Uint8List bytes, {int maxChars = 598000}) {
  if (bytes.isEmpty) return null;

  final mime = _detectMime(bytes);
  if (mime == null) return null;

  final dataUrl = 'data:$mime;base64,${base64Encode(bytes)}';
  if (dataUrl.length <= maxChars) return dataUrl;

  // Too large: decode, downscale and re-encode as JPEG until it fits.
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;

  const widths = [900, 720, 560, 420, 320];
  const qualities = [70, 60, 50, 40];
  for (final width in widths) {
    final resized = decoded.width <= width
        ? decoded
        : img.copyResize(
            decoded,
            width: width,
            interpolation: img.Interpolation.average,
          );
    for (final quality in qualities) {
      final encoded = img.encodeJpg(resized, quality: quality);
      final candidate =
          'data:image/jpeg;base64,${base64Encode(encoded)}';
      if (candidate.length <= maxChars) return candidate;
    }
  }
  return null;
}

/// True when the bytes look like PNG, JPEG or WebP.
bool isSupportedImageBytes(Uint8List bytes) => _detectMime(bytes) != null;

String? _detectMime(Uint8List bytes) {
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return 'image/jpeg';
  }
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return 'image/png';
  }
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }
  return null;
}
