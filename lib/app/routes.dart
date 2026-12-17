import 'package:material_ui/material_ui.dart';
import '../features/home/home_screen.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => HomeScreen(),
  '/home': (context) => HomeScreen(),
};
