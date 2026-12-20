import 'package:file_picker/file_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final fileServiceProvider = Provider<FileServiceNotifier>((ref) {
  return FileServiceNotifier(FilePicker.platform);
});

class FileServiceNotifier {
  FilePicker filePicker;
  FileServiceNotifier(this.filePicker);

  Future<XFile?>? pickSingle({
    List<String>? extensions,
    FileType? fileType,
  }) async {
    FilePickerResult? result = await filePicker.pickFiles(
      allowedExtensions: extensions,
      type: fileType ?? FileType.any,
    );
    if (result != null) {
      return result.files.single.xFile;
    } else {
      return null;
    }
  }

  Future<List<XFile>?>? pickMultiple({
    List<String>? extensions,
    FileType fileType = FileType.any,
  }) async {
    FilePickerResult? result = await filePicker.pickFiles(
      allowMultiple: true,
      allowedExtensions: extensions,
      type: fileType,
    );
    if (result != null) {
      return result.xFiles;
    } else {
      return null;
    }
  }
}
