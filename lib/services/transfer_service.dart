import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../services/network_service.dart';
import '../models/device.dart';

class TransferService {
  final dio = Dio();
  Future<void> pickAndSendFile(Device device) async {
    final result = await FilePicker.pickFiles();
    if (result == null) return;
    final file = result.files.first;
    var deviceName = await NetworkService().getDeviceName();
    var targetDeviceIp = device.ipAddress;

    if (targetDeviceIp == null) {
      //TODO: Handle the case where the local IP address cannot be determined
      return;
    }

    final response = await dio.post(
      "http://$targetDeviceIp:8080/request",
      data: {
        "name": file.name,
        "size": file.size,
        "device": deviceName ?? 'Unknown Device',
      },
    );

    if (response.statusCode == 200) {
      final formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(file.path!, filename: file.name),
      });
      await dio.post("http://$targetDeviceIp:8080/upload", data: formData);
      // TODO: handle the response and show success/failure message to the user
    }
  }
}
