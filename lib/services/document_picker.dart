import 'package:file_selector/file_selector.dart';

/// Where scanned documents come from.
abstract interface class DocumentPicker {
  /// Returns the path of a JPG, PNG or PDF, or null when cancelled.
  Future<String?> pickFile();
}

class DeviceDocumentPicker implements DocumentPicker {
  const DeviceDocumentPicker();

  @override
  Future<String?> pickFile() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'Documents',
          extensions: ['jpg', 'jpeg', 'png', 'pdf'],
          mimeTypes: ['image/jpeg', 'image/png', 'application/pdf'],
          uniformTypeIdentifiers: [
            'public.jpeg',
            'public.png',
            'com.adobe.pdf',
          ],
        ),
      ],
    );
    return file?.path;
  }
}
