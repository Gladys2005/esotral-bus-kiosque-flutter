import 'dart:convert';
import 'package:esotralticket/models/bus.dart';
import 'package:esotralticket/screens/kiosques/dash_screen_kiosque.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../helpers/urls.dart';
import '../screens/dashboard_screen.dart';

class LoginController extends GetxController {
  var codeAgent = "".obs;
  var password = "".obs;
  var isLoading = false.obs;
  var isPasswordVisible = false.obs;
  Rxn<Bus> myBus = Rxn<Bus>();
  var errorMessage = "".obs;
  var requestStatus = "".obs;
  final storage = GetStorage();

  @override
  void onInit() {
    super.onInit();
    getBus();
  }

  @override
  void onReady() {
    super.onReady();
    getBus();
  }

  void clearInfo() {
    codeAgent.value = "";
    password.value = "";
    isLoading.value = false;
    isPasswordVisible.value = false;
    errorMessage.value = "";
    requestStatus.value = "";
  }

  void setCodeAgent(String value) {
    codeAgent.value = value;
  }

  void setPassword(String value) {
    password.value = value;
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  bool validateInput() {
    if (codeAgent.value.trim().isEmpty) {
      errorMessage.value = "Le code agent ne peut pas être vide.";
      return false;
    }
    errorMessage.value = ""; // Clear previous error messages
    return true;
  }

  Future<void> getBus() async {
    try {
      isLoading(true);

      final String? centreType = storage.read('centre_type');
      final String? centreId = storage.read('centre_id');

      if (centreType == null || centreId == null) {
        requestStatus.value = 'Centre type ou ID manquant.';
        return;
      }

      Uri uri;
      if (centreType == '1') {
        uri = Uri.parse(
          Urls.getBus,
        ).replace(queryParameters: {"bus_id": centreId});
      } else {
        uri = Uri.parse(
          Urls.getKiosque,
        ).replace(queryParameters: {"kiosque_id": centreId});
      }

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData.containsKey('Data') && responseData['Data'] is List) {
          final dataList = responseData['Data'];
          if (dataList.isNotEmpty) {
            final myData = dataList[0];

            if (centreType == '1') {
              storage.write('bus_id', myData['id']);
              storage.write('sotral_id', myData['id_sotral']);
              storage.write('immatriculation', myData['immatriculation']);
              storage.write('modele', myData['modele']);
              storage.write('marque', myData['marque']);
              requestStatus.value = 'Bus N° ${myData['id']} bien récupéré.';
            } else {
              storage.write('kiosque_id', myData['id']);
              storage.write('nom', myData['nom']);
              storage.write('quartier', myData['quartier']);
              storage.write('type_ligne', myData['Estudiantine']);
              requestStatus.value = 'Kiosque ${myData['nom']} bien récupéré.';
            }
          } else {
            requestStatus.value = 'Aucun résultat trouvé.';
          }
        } else {
          requestStatus.value = 'Structure inattendue des données reçues.';
        }
      } else {
        requestStatus.value = 'Erreur serveur : ${response.statusCode}';
        showSnackbar(
          'Erreur serveur',
          'Code d\'erreur : ${response.statusCode}',
        );
      }
    } catch (e, stackTrace) {
      requestStatus.value = 'Erreur : $e';
      showSnackbar('Erreur de connexion', 'Une erreur est survenue : $e');
      print('Error: $e');
      print('StackTrace: $stackTrace');
    } finally {
      isLoading(false);
    }
  }

  Future<void> login({
    required String login,
    required String password,
    required String numDouchette,
  }) async {
    if (!validateInput()) {
      showSnackbar('Erreur de validation', errorMessage.value);
      return;
    }

    isLoading(true);

    try {
      final Uri uri = Uri.parse(Urls.connexion).replace(
        queryParameters: {
          "login": login,
          "password": password,
          "num_douchette": numDouchette,
        },
      );
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json; charset=UTF-8"},
      );

      if (response.statusCode == 200) {
        final dynamic decodedData = json.decode(response.body);

        // L'API C# retourne { "Data": [...] }
        if (decodedData is Map<String, dynamic> &&
            decodedData.containsKey('Data')) {
          final dynamic dataField = decodedData['Data'];

          if (dataField is List && dataField.isNotEmpty) {
            final myData = dataField[0] as Map<String, dynamic>;
            final centreType = storage.read('centre_type');
            storage.write('user_name', "${myData['nom']} ${myData['prenoms']}");

            if (centreType == '1' && myData['type'] == '1') {
              storage.write('user_id', myData['id']);
              storage.write('sotral_id', myData['id_sotral']);
              storage.write('nom', myData['nom']);
              storage.write('prenoms', myData['prenoms']);
              storage.write('login', myData['login']);
              storage.write('type', myData['type']);
              storage.write('puce', myData['puce']);
              Get.offAll(() => DashboardScreen());
            } else if (centreType == '1' &&
                (myData['type'] == '2' || myData['type'] == '3')) {
              storage.write('user_id', myData['id']);
              storage.write('sotral_id', myData['id_sotral']);
              storage.write('nom', myData['nom']);
              storage.write('prenoms', myData['prenoms']);
              storage.write('login', myData['login']);
              storage.write('type', myData['type']);
              storage.write('puce', myData['puce']);
              Get.offAllNamed('/dashboard-controleur');
            } else if (centreType == '2' && myData['type'] == '4') {
              storage.write('bt_user_id', myData['id']);
              storage.write('bt_sotral_id', myData['id_sotral']);
              storage.write('bt_nom', myData['nom']);
              storage.write('bt_prenoms', myData['prenoms']);
              storage.write('bt_login', myData['login']);
              storage.write('type', myData['type']);
              storage.write('puce', myData['puce']);
              Get.offAll(() => DashScreenKiosque());
            } else {
              showSnackbar(
                'Erreur de connexion',
                'Code Agent et mot de passe invalides.',
              );
            }
            return;
          }
        }

        showSnackbar(
          'Erreur de connexion',
          'Identifiants incorrects ou utilisateur non trouvé.',
        );
      } else {
        showSnackbar(
          'Erreur serveur',
          'Impossible de se connecter. Veuillez réessayer plus tard.',
        );
      }
    } catch (e) {
      print('❌ Erreur API login: $e');
      showSnackbar('Erreur de connexion', 'Une erreur est survenue : $e');
    } finally {
      isLoading(false);
    }
  }

  void showSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }
}
