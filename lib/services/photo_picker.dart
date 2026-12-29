import 'package:image_picker/image_picker.dart';

enum PhotoSource { camera, gallery }

/// Where progress photos come from. Screens depend on this, not on a plugin.
abstract interface class PhotoPicker {
  /// Returns the file path, or null when the user cancels.
  Future<String?> pick(PhotoSource source);
}

class DevicePhotoPicker implements PhotoPicker {
  const DevicePhotoPicker();

  @override
  Future<String?> pick(PhotoSource source) async {
    final file = await ImagePicker().pickImage(
      source: switch (source) {
        PhotoSource.camera => ImageSource.camera,
        PhotoSource.gallery => ImageSource.gallery,
      },
      maxWidth: 1600,
      imageQuality: 85,
    );
    return file?.path;
  }
}
