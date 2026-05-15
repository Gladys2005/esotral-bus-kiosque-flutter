import 'dart:convert';
import 'dart:developer';

import 'package:esotralticket/helpers/urls.dart';
import 'package:esotralticket/models/mission_controleur.dart';
import 'package:esotralticket/screens/intro_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class ControleurController extends GetxController {
  final storage = GetStorage();

  var missions = <MissionControleur>[].obs;
  var isLoading = false.obs;
  var errorMessage = "".obs;
  var requestStatus = "".obs;
  var nom = "".obs;
  var prenoms = "".obs;
  var login = "".obs;

  @override
  void onInit() {
    super.onInit();
    loadUserData();
    fetchMissions();
  }

  void loadUserData() {
    nom.value = storage.read('nom') ?? '';
    prenoms.value = storage.read('prenoms') ?? '';
    login.value = storage.read('login') ?? '';
  }

  Future<void> fetchMissions() async {
    isLoading(true);
    try {
      final busId = storage.read('bus_id');
      if (busId == null) {
        errorMessage.value = "Bus ID manquant";
        isLoading(false);
        return;
      }

      // Appel API pour récupérer les missions du contrôleur avec bus_id
      final Uri uri = Uri.parse(
        Urls.gettodaylistmissionbus,
      ).replace(queryParameters: {"bus_id": busId});

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final dynamic decodedData = json.decode(response.body);

        // L'API C# retourne { "Data": [...] }
        if (decodedData is Map<String, dynamic> &&
            decodedData.containsKey('Data')) {
          final dynamic dataField = decodedData['Data'];

          if (dataField is List && dataField.isNotEmpty) {
            missions.value = dataField
                .map((json) => _convertToMissionControleur(json))
                .toList();
            requestStatus.value = 'Missions récupérées avec succès.';
            return;
          }
        }

        // Si aucune donnée
        missions.value = [];
        requestStatus.value = 'Aucune mission trouvée pour ce bus.';
      } else {
        requestStatus.value = 'Erreur serveur : ${response.statusCode}';
      }
    } catch (e) {
      requestStatus.value = 'Erreur: $e';
      log("Erreur fetchMissions: $e");
    } finally {
      isLoading(false);
    }
  }

  MissionControleur _convertToMissionControleur(Map<String, dynamic> json) {
    return MissionControleur(
      missionId: json['id']?.toString(),
      statut: _determineStatut(json),
      date: _formatDate(json['date_debut_prevue']),
      heureDepart: _formatTime(json['dateheure_debut']),
      heureArrivee: _formatTime(json['dateheure_fin']),
      nomConducteur: "${json['conducteur'] ?? 'N/A'}",
      ligne: "${json['nom_point_A']} - ${json['nom_point_B']}",
      busImmatriculation: json['immatriculation']?.toString() ?? 'N/A',
      idConducteur: json['conducteur']?.toString(),
      idLigne: json['id_ligne']?.toString(),
    );
  }

  String _determineStatut(Map<String, dynamic> json) {
    final heureDebut = json['dateheure_debut'];
    final heureFin = json['dateheure_fin'];

    if (heureDebut != null &&
        heureDebut.isNotEmpty &&
        (heureFin == null || heureFin.isEmpty)) {
      return 'en_cours';
    } else if (heureFin != null && heureFin.isNotEmpty) {
      return 'termine';
    } else {
      return 'planifie';
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.length < 8) return 'N/A';
    try {
      return '${dateString.substring(6, 8)}/${dateString.substring(4, 6)}/${dateString.substring(0, 4)}';
    } catch (e) {
      return 'N/A';
    }
  }

  String _formatTime(String? timeString) {
    if (timeString == null || timeString.length < 14) return 'N/A';
    try {
      return '${timeString.substring(8, 10)}:${timeString.substring(10, 12)}';
    } catch (e) {
      return 'N/A';
    }
  }

  void showMissionDetails(MissionControleur mission) {
    Get.toNamed('/mission-controleur', arguments: mission);
  }

  Color getMissionStatusColor(String statut) {
    switch (statut) {
      case 'en_cours':
        return Colors.green;
      case 'termine':
        return Colors.grey;
      case 'planifie':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  String getMissionStatusText(String statut) {
    switch (statut) {
      case 'en_cours':
        return 'En cours';
      case 'termine':
        return 'Terminé';
      case 'planifie':
        return 'Planifié';
      default:
        return 'Inconnu';
    }
  }

  Future<void> logout() async {
    var numDouchette = storage.read('num_douchette');
    var id = storage.read('id');
    var centreType = storage.read('centre_type');
    var centreId = storage.read('centre_id');
    var macImprimante = storage.read('mac_imprimante');
    var macDouchette = storage.read('mac_douchette');
    var numSerie = storage.read('num_serie');

    storage.erase();
    storage.write('num_douchette', numDouchette);
    storage.write('id', id);
    storage.write('centre_type', centreType);
    storage.write('centre_id', centreId);
    storage.write('mac_imprimante', macImprimante);
    storage.write('mac_douchette', macDouchette);
    storage.write('num_serie', numSerie);

    Get.offAll(() => IntroScreen());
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
