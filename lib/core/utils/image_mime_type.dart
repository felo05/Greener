import 'dart:typed_data';

/// MIME type from an image's file signature (its first 12 bytes are enough).
///
/// The image picker may return JPEG, PNG, WebP or HEIC; anything unrecognized
/// is reported as JPEG.
String imageMimeType(Uint8List bytes) {
  bool startsWith(List<int> sig, [int offset = 0]) {
    if (bytes.length < offset + sig.length) return false;
    for (var i = 0; i < sig.length; i++) {
      if (bytes[offset + i] != sig[i]) return false;
    }
    return true;
  }

  if (startsWith([0x89, 0x50, 0x4E, 0x47])) return 'image/png';
  if (startsWith([0x52, 0x49, 0x46, 0x46]) &&
      startsWith([0x57, 0x45, 0x42, 0x50], 8)) {
    return 'image/webp';
  }
  if (startsWith([0x66, 0x74, 0x79, 0x70], 4) &&
      (startsWith([0x68, 0x65, 0x69, 0x63], 8) || // heic
          startsWith([0x68, 0x65, 0x69, 0x78], 8) || // heix
          startsWith([0x6D, 0x69, 0x66, 0x31], 8))) {
    return 'image/heic';
  }
  return 'image/jpeg';
}
