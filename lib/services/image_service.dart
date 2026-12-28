import 'dart:convert';

import 'package:image_picker/image_picker.dart';

/// Takes or picks a photo and returns it as compressed Base64 text.
///
/// The photo is saved inside the complaint document in Firestore,
/// so the app works on Firebase's free plan (no Cloud Storage needed).
class ImageService {
  ImageService._();
  static final ImageService instance = ImageService._();

  final ImagePicker _picker = ImagePicker();

  Future<String?> pick(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 55,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }
}
