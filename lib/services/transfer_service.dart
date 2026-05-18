import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

class TransferService {
  final dio = Dio();
  Future<void> pickAndSendFile() async {
    final result = await FilePicker.pickFiles();
    if (result == null) return;
    final file = result.files.first;

    final formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(file.path!, filename: file.name),
    });
    await dio.post("http://192.168.137.231:8080/upload", data: formData);
  }
}
