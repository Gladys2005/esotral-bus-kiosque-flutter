import 'package:esotralticket/controllers/controleur/controleur_controller.dart';
import 'package:get/get.dart';

class ControleurBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ControleurController());
  }
}
