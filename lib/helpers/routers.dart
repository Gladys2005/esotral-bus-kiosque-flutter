import 'package:get/get.dart';

import '../bindings/controleur_binding.dart';
import '../screens/controleur/dashboard_controleur.dart';
import '../screens/controleur/mission_controleur_page.dart';
import '../screens/intro_screen.dart';
import '../screens/login_screen.dart';

class ESotralRouter {
  static const String initialRoute = IntroScreen.routeNamed;

  static final pages = [
    GetPage(name: IntroScreen.routeNamed, page: () => IntroScreen()),
    GetPage(name: LoginScreen.routeNamed, page: () => const LoginScreen()),
    GetPage(
      name: '/dashboard-controleur',
      page: () => DashboardControleur(),
      binding: ControleurBinding(),
    ),
    GetPage(
      name: '/mission-controleur',
      page: () => const MissionControleurPage(),
    ),
  ];
}
