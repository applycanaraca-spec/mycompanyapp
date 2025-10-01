import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  static Future<bool> requestAll() async {
    final sms = await Permission.sms.request();
    final phone = await Permission.phone.request();
    final camera = await Permission.camera.request();
    return sms.isGranted && phone.isGranted && camera.isGranted;
  }
}