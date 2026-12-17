import 'package:material_ui/material_ui.dart';
import 'navigator.dart';
import 'routes.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '緊急醫療助手',
      initialRoute: '/',
      navigatorKey: AppNavigator.key,
      routes: appRoutes,
    );
  }
}
