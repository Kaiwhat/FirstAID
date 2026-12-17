import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '/app/app.dart';
import '/app/navigator.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 4) Local notifications init + 點擊跳頁
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidInit);

  await flutterLocalNotificationsPlugin.initialize(
    initSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      final payload = response.payload;
      if (payload != null && payload.isNotEmpty) {
        // 前景點擊通知跳轉
        AppNavigator.toMissionDetail(payload);
      }
    },
  );

  runApp(const App());
}
