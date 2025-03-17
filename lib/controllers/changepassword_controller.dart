import 'dart:convert';

import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../helpers/urls.dart';

class ChangePasswordController extends GetxController {
  var oldPassword = ''.obs;
  var newPassword = ''.obs;
  var confirmPassword = ''.obs;
  var isOldPasswordVisible = false.obs;
  var isNewPasswordVisible = false.obs;
  var isConfirmPasswordVisible = false.obs;
  var errorMessage = ''.obs;
  var isLoading = false.obs;

  void setOldPassword(String value) => oldPassword.value = value;

  void setNewPassword(String value) {
    newPassword.value = value;
    validateForm();
  }

  void setConfirmPassword(String value) {
    confirmPassword.value = value;
    validateForm();
  }

  void toggleOldPasswordVisibility() {
    isOldPasswordVisible.value = !isOldPasswordVisible.value;
  }

  void toggleNewPasswordVisibility() {
    isNewPasswordVisible.value = !isNewPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  bool get isValidForm =>
          newPassword.value.isNotEmpty &&
          confirmPassword.value.isNotEmpty &&
          newPassword.value == confirmPassword.value;

  void validateForm() {
    if (newPassword.value != confirmPassword.value) {
      errorMessage.value = "Les mots de passe ne correspondent pas";
    } else {
      errorMessage.value = '';
    }
  }

Future<void> changePassword({
  required String id,
  required String oldPassword,
  required String newPassword,
}) async {
  if (!isValidForm) {
    errorMessage.value = 'Veuillez remplir correctement le formulaire';
    Get.snackbar(
      'Erreur de validation',
      errorMessage.value,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
    return;
  }

  isLoading.value = true;

  try {
    // Construire l'URL
    final Uri uri = Uri.parse('${Urls.resetpasswordagent}?id=$id&old_password=$oldPassword&new_password=$newPassword');
    
    final response = await http.post(
      uri
    );
    // Analyser la réponse JSON
    final responseData = jsonDecode(response.body);
    if (responseData.containsKey('Data') && responseData['Data'] is List && responseData['Data'].isNotEmpty) {
      final statusCode = responseData['Data'][0]['StatusCode'];
      final statusMessage = responseData['Data'][0]['StatusMessage'];

      // Vérifier le succès ou l'erreur basé sur StatusCode
      if (statusCode == "200") {
        // Succès: Mot de passe mis à jour
        Get.snackbar(
          'Succès',
          statusMessage ?? 'Mot de passe mis à jour avec succès',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        // Erreur spécifique renvoyée par l'API
        errorMessage.value = statusMessage ?? 'Erreur inconnue';
        Get.snackbar(
          'Erreur',
          errorMessage.value,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } else {
      // Erreur de format de réponse inattendu
      errorMessage.value = 'Réponse inattendue du serveur.';
      Get.snackbar(
        'Erreur',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  } catch (e) {
    // Gestion des erreurs de connexion ou autres exceptions
    errorMessage.value = 'Erreur réseau. Veuillez réessayer.';
    Get.snackbar(
      'Erreur',
      errorMessage.value,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  } finally {
    isLoading.value = false;
  }
}
}