import 'package:material_ui/material_ui.dart';

class AppNavigator {
  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  static NavigatorState? get _nav => key.currentState;

  static Future<T?> pushNamed<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) {
    return _nav!.pushNamed<T>(routeName, arguments: arguments);
  }

  static void toMissionDetail(String eventId) {
    _nav?.pushNamed('/mission/detail', arguments: {'eventId': eventId});
  }
}
