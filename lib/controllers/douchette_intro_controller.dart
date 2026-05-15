import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class DouchetteIntroController extends GetxController {
  var isLoading = false.obs;
  var numDouchette = "".obs;
  var isPasswordVisible = false.obs;
  var errorMessage = "".obs;
  var requestStatus = "".obs;
  final storage = GetStorage();

  /// Méthode sécurisée pour afficher les snackbars
  void _showSnackbar(String title, String message, {bool isError = true}) {
    // Éviter les appels pendant le build
    Future.microtask(() {
      if (Get.context != null) {
        Get.snackbar(
          title,
          message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: isError ? Colors.red : Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        print('⚠️ Snackbar bloqué: $title - $message');
      }
    });
  }

  /// Validates the input field for the Douchette number
  bool validateInput() {
    if (numDouchette.value.trim().isEmpty) {
      errorMessage.value = "L'étiquette de la douchette ne peut pas être vide.";
      return false;
    }
    errorMessage.value = ""; // Clear any previous errors
    return true;
  }

  /// Fetches Douchette data from the server
  Future<void> getDouchette({required String numDouchette}) async {
    isLoading(true); // Start loading

    // MODE MOCK - À GARDER POUR LES TESTS
    storage.erase();
    storage.write('id', '22');
    storage.write('centre_type', '1');
    storage.write('centre_id', '22');
    storage.write('mac_imprimante', '00:11:22:33:44:55');
    storage.write('mac_douchette', '00:AA:BB:CC:DD:EE');
    storage.write('num_serie', 'SN123456');
    storage.write('num_douchette', numDouchette);

    log("✅ Douchette mockée enregistrée: $numDouchette");
    requestStatus.value = 'Douchette N° $numDouchette bien enregistrée (mock)';
    _showSnackbar('Succès', 'Douchette bien enregistrée', isError: false);

    Future.delayed(Duration(milliseconds: 500), () {
      Get.offAllNamed('/login');
    });
    isLoading(false);
    return;
  }
}
