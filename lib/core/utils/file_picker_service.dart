import 'package:file_picker/file_picker.dart';

class FilePickerService {
  FilePickerService._();

  /// Returns the picked [PlatformFile], or null if the user cancels.
  /// Always loads bytes (withData: true) so uploads work on Android
  /// where content URIs may not expose a real file-system path.
  static Future<PlatformFile?> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );

    if (result == null || result.files.isEmpty) {
      return null;
    }

    return result.files.single;
  }

  /// Convenience: returns only the file path (may be null on some Android devices).
  static Future<String?> pickImagePath() async {
    final file = await pickImage();
    return file?.path;
  }
}
