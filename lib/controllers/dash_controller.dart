import 'dart:convert';
import 'dart:developer';

import 'package:esotralticket/helpers/urls.dart';
import 'package:esotralticket/models/bus_data.dart';
import 'package:esotralticket/models/course.dart';
import 'package:esotralticket/models/mission.dart';
import 'package:esotralticket/models/participant.dart';
import 'package:esotralticket/models/rapportMission.dart';
import 'package:esotralticket/screens/action_screen.dart';
import 'package:esotralticket/screens/dashboard_screen.dart';
import 'package:esotralticket/screens/intro_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class DashController extends GetxController {
  final storage = GetStorage();

  var codeAgent = "".obs;
  var password = "".obs;
  var bus = Rxn<BusData>();
  var firstMissionData = Rxn<Mission>();
  var course = Rxn<Course>();
  var nom = "".obs;
  var prenoms = "".obs;
  var login = "".obs;
  var isLoading = false.obs;
  var isPasswordVisible = false.obs;
  var errorMessage = "".obs;
  var requestStatus = "".obs;
  var participants = Rxn<Participant>();
  var isAuthorized = true.obs;
  var enteredKilometer = "".obs;
  var userRole = "".obs;

  void updateKilometer(String value) {
    enteredKilometer.value = value;
  }

  void checkAuthorization() {
    final userId = storage.read("user_id");
    final userType = storage.read("type");

    // Vérifier si c'est un contrôleur (type '2' ou '3')
    if (userType == '2' || userType == '3') {
      isAuthorized.value = true;
      userRole.value = 'controleur';
      // Rediriger vers le dashboard contrôleur
      Get.offAllNamed('/dashboard-controleur');
      return;
    }

    if (userId == null || participants.value == null) {
      isAuthorized.value = false;
      return;
    }

    final participantIds = [
      participants.value?.idConducteur,
      participants.value?.idControleur,
      participants.value?.idBilletiste,
    ];
    log("PARTICIPANTS ::: " + participantIds.toString());
    isAuthorized.value = participantIds.contains(userId);
  }

  Future<String> getTagId({required String? numeroPuce}) async {
    String result = "0";
    await _makeHttpRequest(
      uri: Uri.parse(
        Urls.getTagId,
      ).replace(queryParameters: {"numero_puce": numeroPuce}),
      onSuccess: (data) {
        log("$data");
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          result = data['Data'][0]['tag_id'];
        } else {
          result = "0";
        }
      },
    );
    return result;
  }

  @override
  void onInit() {
    super.onInit();
    loadUserData();
    fetchBusAndMissionData(busId: storage.read('bus_id'));
  }

  void loadUserData() {
    nom.value = storage.read('nom') ?? '';
    prenoms.value = storage.read('prenoms') ?? '';
    login.value = storage.read('login') ?? '';
  }

  Future<void> fetchBusAndMissionData({required String busId}) async {
    firstMissionData.value = null;
    course.value = null;
    await Future.wait([getBus(busId: busId), fetchFirstMission(busId: busId)]);
  }

  Future<void> getBus({required String busId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getBus).replace(queryParameters: {"bus_id": busId}),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          bus.value = BusData.fromJson(data['Data'][0]);
          requestStatus.value = 'Bus récupéré avec succès.';
        } else {
          requestStatus.value = 'Aucune donnée valide pour le bus.';
        }
        log(requestStatus.value);
      },
    );
  }

  Future<void> fetchFirstMission({required String busId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(
        Urls.firstmission,
      ).replace(queryParameters: {"bus_id": busId}),
      onSuccess: (data) async {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          firstMissionData.value = Mission.fromJson(data['Data'][0]);
          await Future.wait([
            getFirstCourse(missionBusDetailId: firstMissionData.value!.id!),
            getCourseParticipants(missionDetailId: firstMissionData.value!.id!),
          ]);
          requestStatus.value = 'Mission récupérée avec succès.';
        } else {
          requestStatus.value = 'Aucune donnée valide pour la mission.';
        }

        log(requestStatus.value);
      },
    );
  }

  Future<void> getFirstCourse({required String missionBusDetailId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(
        Urls.getfirstcourse,
      ).replace(queryParameters: {"mission_detail_id": missionBusDetailId}),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          course.value = Course.fromJson(data['Data'][0]);
          if (course.value!.heureDebut != "") {
            Get.off(() => ActionScreen());
          }
          requestStatus.value = 'Première course récupérée avec succès.';
        } else {
          requestStatus.value = 'Aucune donnée valide pour la course.';
        }
        log(requestStatus.value);
      },
    );
  }

  Future<void> getCourseParticipants({required String missionDetailId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(
        Urls.getcourseparticipants,
      ).replace(queryParameters: {"mission_detail_id": missionDetailId}),
      onSuccess: (data) {
        if (data['Data'] is List) {
          participants.value = Participant.fromJson(data['Data'][0]);
          requestStatus.value = 'Participants récupérés avec succès.';
        } else {
          requestStatus.value = 'Aucune donnée valide pour les participants.';
        }
        checkAuthorization();
        log(requestStatus.value);
      },
    );
  }

  Future<void> startCourse({
    required String courseId,
    required String missionDetailId,
    required String km,
  }) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.startcourse).replace(
        queryParameters: {
          "course_id": courseId,
          "mission_detail_id": missionDetailId,
          "agent_id": storage.read('user_id'),
          "km": km,
        },
      ),
      onSuccess: (data) {
        if (data['Data'] is List) {
          requestStatus.value = 'Cours démarré avec succès.';
          Get.offAll(ActionScreen());
        } else {
          requestStatus.value =
              'Échec du démarrage du cours : ${data['message']}';
        }
        log(requestStatus.value);
      },
    );
  }

  Future<void> endCourse({
    required DashController controller,
    required String courseId,
    required String km,
  }) async {
    try {
      controller.isLoading(true);

      // Construction de l'URI
      final Uri uri = Uri.parse(Urls.endcourse).replace(
        queryParameters: {
          "course_id": courseId,
          "km": km,
          "mission_details_id": controller.firstMissionData.value!.id!,
        },
      );

      // Envoi de la requête
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['Data'] is List && data['Data'].isNotEmpty) {
          if (data['Data'][0]['StatusCode'] == '200' &&
              data['Data'][0]['StatusMessage'] == 'Update done') {
            Get.snackbar(
              "Succès",
              "La course a été terminée avec succès.",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
            );
            Get.off(() => DashboardScreen());
          } else {
            log(
              "Une erreur est survenue : ${data['Data'][0]['StatusMessage']}",
            );
          }
        } else {
          Get.snackbar(
            "Erreur",
            "Échec de la fin de la course",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } else {
        Get.snackbar(
          "Erreur",
          "Erreur serveur : ${response.statusCode}",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Erreur",
        "Une erreur est survenue : $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      controller.isLoading(false);
    }
  }

  Future<void> _makeHttpRequest({
    required Uri uri,
    required Function(Map<String, dynamic>) onSuccess,
  }) async {
    try {
      isLoading(true);

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        onSuccess(data);
      } else {
        requestStatus.value = 'Erreur serveur : ${response.statusCode}';
        showSnackbar('Erreur serveur', 'Code : ${response.statusCode}');
      }
    } catch (e) {
      requestStatus.value = 'Erreur : $e';
      showSnackbar('Erreur', 'Une erreur est survenue : $e');
    } finally {
      isLoading(false);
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
    var busId = storage.read('bus_id');
    storage.erase();
    storage.write('num_douchette', numDouchette);
    storage.write('id', id);
    storage.write('centre_type', centreType);
    storage.write('centre_id', centreId);
    storage.write('mac_imprimante', macImprimante);
    storage.write('mac_douchette', macDouchette);
    storage.write('num_serie', numSerie);
    storage.write('bus_id', busId);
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

  void fullLogout() {
    storage.erase();
    Get.offAll(IntroScreen());
  }
}
