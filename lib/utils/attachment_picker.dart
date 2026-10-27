import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// Local file chosen for upload (leave apply, task create, etc.).
class PickedAttachmentFile {
  const PickedAttachmentFile({required this.path, required this.name});

  final String path;
  final String name;
}

class AttachmentPicker {
  AttachmentPicker._();

  static final ImagePicker _imagePicker = ImagePicker();

  static Future<PickedAttachmentFile?> pickDocument() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any, allowMultiple: false);
    return _fromFilePickerResult(result);
  }

  static Future<PickedAttachmentFile?> pickGalleryImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: false);
    return _fromFilePickerResult(result);
  }

  /// Opens the device camera and returns the saved photo path.
  static Future<PickedAttachmentFile?> pickFromCamera() async {
    try {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 85,
      );
      if (photo == null) return null;
      final path = photo.path;
      if (path.trim().isEmpty) return null;
      final name = photo.name.trim().isNotEmpty ? photo.name : _fallbackCameraFileName(path);
      return PickedAttachmentFile(path: path, name: name);
    } catch (e, st) {
      debugPrint('AttachmentPicker.pickFromCamera failed: $e\n$st');
      rethrow;
    }
  }

  static PickedAttachmentFile? _fromFilePickerResult(FilePickerResult? result) {
    if (result == null || result.files.isEmpty) return null;
    final file = result.files.single;
    final path = file.path;
    if (path == null || path.trim().isEmpty) return null;
    final name = file.name.trim().isNotEmpty ? file.name : path.split('/').last;
    return PickedAttachmentFile(path: path, name: name);
  }

  static String _fallbackCameraFileName(String path) {
    final segment = path.split('/').last;
    return segment.isNotEmpty ? segment : 'camera_photo.jpg';
  }
}
