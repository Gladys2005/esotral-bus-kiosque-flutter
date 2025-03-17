import 'dart:convert';
import 'dart:developer';

import 'package:esotralticket/helpers/urls.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class DouchetteIntroController extends GetxController {
  var isLoading = false.obs;
  var numDouchette = "".obs;
  var isPasswordVisible = false.obs;
  var errorMessage = "".obs;
  var requestStatus = "".obs;
  final storage = GetStorage();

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
  Future<void> getDouchette({
    
    required String numDouchette,
  }) async {
    isLoading(true); // Start loading
    try {
      // Build the URL with query parameters
      final Uri uri = Uri.parse(Urls.getDouchette).replace(
        queryParameters: {
          "num_douchette": numDouchette,
        },
      );

      // Make the POST request
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
      );

      // Handle response
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        // Check if response contains valid data
        if (data.containsKey('Data') &&
            data['Data'] is List &&
            data['Data'].isNotEmpty && data['Data'][0]['centre_type'] != '0') {
          final douchetteData = data['Data'][0];


          // Store relevant data in GetStorage
          storage.erase();
          storage.write('id', douchetteData['id']);
          storage.write('centre_type', douchetteData['centre_type']);
          storage.write('centre_id', douchetteData['centre_id']);
          storage.write('mac_imprimante', douchetteData['mac_imprimante']);
          storage.write('mac_douchette', douchetteData['mac_douchette']);
          storage.write('num_serie', douchetteData['num_serie']);
          storage.write('bus_id', douchetteData['bus_id']);
          storage.write('num_douchette', douchetteData['num_douchette']);

          log("${storage.read('num_douchette')}");

          // Update request status
          requestStatus.value =
              'Douchette N° ${douchetteData['num_douchette']} bien enregistrée';
        } else {
          requestStatus.value =
              'Aucune douchette trouvée avec l\'étiquette $numDouchette';
        }
      } else {
        // Handle server-side errors
        requestStatus.value =
            'Échec de l\'enregistrement : ${response.statusCode}';
        Get.snackbar(
          'Erreur serveur',
          'Impossible de traiter la demande. Code d\'erreur : ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      // Handle exceptions
      requestStatus.value = 'Erreur: $e';
      Get.snackbar(
        'Erreur de connexion',
        'Une erreur est survenue : $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading(false); // Stop loading
    }
  }
}
