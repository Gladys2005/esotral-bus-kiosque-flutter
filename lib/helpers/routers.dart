import 'package:get/get.dart';

import '../screens/intro_screen.dart';
import '../screens/login_screen.dart';


class ESotralRouter {
  static const String initialRoute = IntroScreen.routeNamed;

  static final pages = [
    GetPage(name: IntroScreen.routeNamed, page: () => IntroScreen()),
    GetPage(name: LoginScreen.routeNamed, page: () => const LoginScreen()),
  ];
}