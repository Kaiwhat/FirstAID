import 'package:geolocator/geolocator.dart';

class LocationService {
  // 要求使用者授權定位權限
  static Future<bool> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  // 取得當前位置
  static Future<Position?> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null; // 使用者關閉了定位服務
    }

    final permissionGranted = await requestPermission();
    if (!permissionGranted) {
      return null; // 使用者拒絕授權
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // 簡化版本：回傳座標字串
  static Future<Map<String, String>?> getLatLngString() async {
    final position = await getCurrentPosition();
    if (position == null) return null;

    return {
      'lat': position.latitude.toString(),
      'lng': position.longitude.toString(),
    };
  }
}
