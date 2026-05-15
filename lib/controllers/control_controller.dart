import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:esotralticket/helpers/urls.dart';
import 'package:esotralticket/models/bus_data.dart';
import 'package:esotralticket/models/client.dart';
import 'package:esotralticket/models/course.dart';
import 'package:esotralticket/models/mission.dart';
import 'package:esotralticket/models/participant.dart';
import 'package:esotralticket/models/typeLigne.dart';
import 'package:esotralticket/screens/action_screen.dart';
import 'package:esotralticket/screens/controls/action_screen.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:ftpconnect/ftpconnect.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:volume_controller/volume_controller.dart';

class ControlController extends GetxController {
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
  var responseMessage = ''.obs;
  var ticketsImprimesValides = 0.obs;
  var badColor = false.obs;
  var ticketsNumeriquesValides = 0.obs;
  var nbTicketImpControles = 0.obs;
  var nbTicketNumControles = 0.obs;
  var nbTicketImpFraude = 0.obs;
  var nbTicketNumFraude = 0.obs;
  String validationMessage = 'Aucun ticket scanné';
  Color validationMessageColor = Colors.black;
  var tagId = "".obs;
  var availableLignes = <TypeLigne>[].obs;
  Rxn<TypeLigne> selectedLigne = Rxn<TypeLigne>();
  var toolScanned = 0.obs;

  var fraudeCodeQr = "".obs;
  var fraudeTagId = "".obs;
  var fraudeClient = Rxn<Client>();


  Future<void> setFraudeur(String codeQr, String tagId) async{
    final newTagId = (codeQr.isEmpty) ? tagId : "";
    fraudeCodeQr.value = codeQr;
    fraudeTagId.value = tagId;
    checkUserDetails(tagId);
  }

  Future<bool> checkUserDetails(String tagId) async {
    try {
      final url =
      Uri.parse("${Urls.getUserInfoByPuce}?numero_puce=&tag_id=$tagId");

      final response = await http.post(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        print("tagId = $tagId getUserInfoByPuce ${data}");

        if (data['Data'] is List && data['Data'].isNotEmpty) {
          Fluttertoast.showToast(msg: data['Data'].toString());
          print("getUserInfoByPuce ${data['Data'][0]}");
          fraudeClient.value = Client.fromJson(data['Data'][0]);
          // numeroTelephone.value = client.value?.numeroPhone ?? '';
          return true;

        } else {
          fraudeClient.value = Client();
          return false;
          // numeroTelephone.value = '';
        }
      } else {
        // Handle non-200 status codes
        throw Exception("Failed to fetch user details: ${response.statusCode}");
      }
    } catch (e) {
      // Log the error and handle it
      print("Error fetching user details: $e");
      return false;
    }
  }


  final AudioPlayer audioPlayer = AudioPlayer();

  Future<void> setMaxVolume() async{
    // Optional: hide system volume UI
    VolumeController.instance.showSystemUI = false;
    // Set volume to max
    await VolumeController.instance.setVolume(1.0);
    // Check current volume
    double currentVolume = await VolumeController.instance.getVolume();
    print('Current volume: $currentVolume');
  }


  @override
  void onInit() {
    super.onInit();
    loadUserData();
    fetchBusAndMissionData(busId: storage.read('bus_id'));
    fetchAvailableLignes();
  }

  void checkAuthorization() {
    final userId = storage.read("controller_id");
    if (userId == null || participants.value == null) {
      isAuthorized.value = false;
      return;
    }

    final participantIds = [
      participants.value?.idConducteur,
      participants.value?.idControleur,
      participants.value?.idBilletiste,
    ];
    log("PARTICIPANTS CONTROLE ::: " + participantIds.toString());
    isAuthorized.value = participantIds.contains(userId);
  }

  Future<String> getTagId({required String? numeroPuce}) async {
    String result = "0";
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getTagId).replace(
        queryParameters: {"numero_puce": numeroPuce},
      ),
      onSuccess: (data) {
        log("$data");
        if (data['Data'] is List &&
            data['Data'].isNotEmpty) {
          result = data['Data'][0]['tag_id'];
        } else {
          result = "0";
        }
      },
    );
    return result;
  }

  Future<void> loginControl({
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
          "num_douchette": numDouchette
        },
      );
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json; charset=UTF-8"},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final myData = data['Data'][0];
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          storage.write('controller_id', myData['id']);
          storage.write('controller_sotral_id', myData['id_sotral']);
          storage.write('controller_nom', myData['nom']);
          storage.write('controller_prenoms', myData['prenoms']);
          storage.write('controller_login', myData['login']);
          storage.write('controller_type', myData['type']);
          storage.write('controller_puce', myData['puce']);
          if (myData['type'] == "2") {
            Fluttertoast.showToast(msg: "Vous êtes connecté.", backgroundColor: Colors.green, textColor: Colors.white);
            Get.offAll(() => ActionScreenControl());
          } else {
            Fluttertoast.showToast(msg: "Vous n'avez pas un profil controleur.", backgroundColor: Colors.red, textColor: Colors.white);
          }
        } else {
          Fluttertoast.showToast(msg: "Identifiants incorrects ou utilisateur non trouvé.", backgroundColor: Colors.red, textColor: Colors.white);
        }
      } else {
        Fluttertoast.showToast(msg: "Erreur serveur : ${response.statusCode}", backgroundColor: Colors.red, textColor: Colors.white);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Erreur de connexion : $e", backgroundColor: Colors.red, textColor: Colors.white);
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

  bool validateInput() {
    if (codeAgent.value.isEmpty) {
      errorMessage.value = "Le code agent ne peut pas être vide.";
      return false;
    }
    errorMessage.value = ""; // Clear previous error messages
    return true;
  }

  void loadUserData() {
    nom.value = storage.read('controller_nom') ?? '';
    prenoms.value = storage.read('controller_prenoms') ?? '';
    login.value = storage.read('controller_login') ?? '';
  }

  Future<void> fetchBusAndMissionData({required String busId}) async {
    await Future.wait([
      getBus(busId: busId),
      fetchFirstMission(busId: busId),
    ]);
  }

  Future<void> getBus({required String busId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getBus).replace(queryParameters: {"bus_id": busId}),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          bus.value = BusData.fromJson(data['Data'][0]);
          requestStatus.value = 'Bus récupéré avec succès.';
          badColor.value = false;
        } else {
          requestStatus.value = 'Aucune donnée valide pour le bus.';
          badColor.value = true;
        }
        log(requestStatus.value);
      },
    );
  }

  Future<void> fetchFirstMission({required String busId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.firstmission)
          .replace(queryParameters: {"bus_id": busId}),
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
      uri: Uri.parse(Urls.getfirstcourse).replace(
        queryParameters: {"mission_detail_id": missionBusDetailId},
      ),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          course.value = Course.fromJson(data['Data'][0]);
          requestStatus.value = 'Première course récupérée avec succès.';
        } else {
          requestStatus.value = 'Aucune donnée valide pour la course.';
        }
        log(requestStatus.value);
      },
    );
  }

  Future<void> fetchAvailableLignes() async {
    isLoading(true);
    try {
      final response = await http.post(Uri.parse(Urls.getTypeLigne));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          availableLignes.value =
              (data['Data'] as List).map((e) => TypeLigne.fromJson(e)).toList();
          selectedLigne.value = availableLignes.first;
        } else {
          requestStatus.value = "Aucune ligne disponible.";
        }
      } else {
        requestStatus.value = "Erreur serveur : ${response.statusCode}";
      }
    } catch (e) {
      requestStatus.value = "Erreur inattendue : $e";
    } finally {
      isLoading(false);
    }
  }

  Future<void> getControlTicketNum({required String tagId, required String courseId, required String agentId}) async {

    setMaxVolume();
    await _makeHttpRequest(
      uri: Uri.parse(Urls.controlTicketNum).replace(
        queryParameters: 
          {
            "tag_id": formatStringWithSpaces(tagId, 2),
            "ticket_id": "",
            "course_id": courseId,
            "agent_id": agentId
          },
      ),

      onSuccess: (data) async {
        if (data['Data'] is List && data['Data'].isNotEmpty && data['Data'][0]['StatusCode'] == '200') {
          Fluttertoast.showToast(msg: "Ticket contrôlé avec succès.");
          responseMessage.value = "Ticket numérique approuvé";
          badColor.value = false;
          await audioPlayer.play(AssetSource('audio/valide.wav'));
          getTicketInfoByCourse(courseId: courseId, missionDetailId: firstMissionData.value!.id!);
        } else {
          Fluttertoast.showToast(msg: "${data['Data'][0]['StatusMessage']}");
          responseMessage.value = "Pas de ticket validé à cette course";
          await audioPlayer.play(AssetSource('audio/invalide.wav'));
          badColor.value = true;
        }
        log(requestStatus.value);
      },
    );
  }

  Future<void> getControlTicketImp({required String codeQr, required String courseId, required String agentId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.controlTicketImp).replace(
        queryParameters: 
          {
            "code_qr": codeQr,
            "course_id": courseId,
            "agent_id": agentId,
          },
      ),
      onSuccess: (data) async {
        if (data['Data'] is List && data['Data'].isNotEmpty && data['Data'][0]['StatusCode'] == '200') {
          Fluttertoast.showToast(msg: "${data['Data'][0]['StatusMessage']}");
          getTicketInfoByCourse(courseId: courseId, missionDetailId: firstMissionData.value!.id!);
          responseMessage.value = "Ticket imprimé approuvé";
          badColor.value = false;
          await audioPlayer.play(AssetSource('audio/valide.wav'));
        } else {
          Fluttertoast.showToast(msg: "${data['Data'][0]['StatusMessage']}");
          responseMessage.value = "Ticket imprimé invalide";
          badColor.value = true;
          await audioPlayer.play(AssetSource('audio/invalide.wav'));
        }
        log(responseMessage.value);
      },
    );
  }

  Future<void> getCourseParticipants({required String missionDetailId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getcourseparticipants).replace(
        queryParameters: {"mission_detail_id": missionDetailId},
      ),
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

    Future<void> getTicketInfoByCourse({
    required String courseId,
    required String missionDetailId,
  }) async {
    final baseUri = Uri.parse(Urls.getTicketInfos);

    final uri = baseUri.replace(
      queryParameters: {
        "course_id": courseId,
        "mission_detail_id": missionDetailId,
        "agent_id": storage.read("controller_id"),
      },
    );

    try {
      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['Data'] is List && data['Data'].isNotEmpty) {
          final valueData = data['Data'][0];

          ticketsImprimesValides.value = int.parse(valueData['nbTicketImpValides']);
          ticketsNumeriquesValides.value = int.parse(valueData['nbTicketNumValides']);
          nbTicketImpControles.value = int.parse(valueData['nbTicketImpControles']);
          nbTicketNumControles.value = int.parse(valueData['nbTicketNumControles']);
          nbTicketImpFraude.value = int.parse(valueData['nbTicketImpFraude']);
          nbTicketNumFraude.value = int.parse(valueData['nbTicketNumFraude']);

          Fluttertoast.showToast(msg: "Informations des tickets mises à jour.");
        } else {
          Fluttertoast.showToast(msg: "Erreur de conexion.");
        }
      } else {
        Fluttertoast.showToast(msg: "Problème de conexion.");
      }
    } catch (e) {
      responseMessage.value = "Erreur: $e";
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
    List<String> keysToRemove = [
      'controller_id',
      'controller_sotral_id',
      'controller_nom',
      'controller_prenoms',
      'controller_login',
      'controller_type',
      'controller_puce',
    ];

    for (String key in keysToRemove) {
      storage.remove(key);
    }

    Get.offAll(() => ActionScreen());
  }


Future<void> signalerFraudeTicketImp({
  required String courseId,
  required String codeQr,
  required String photoPath,
}) async {
  const String leFTPHost = "72.167.133.99"; 
  const String leFTPUser = "sotral";
  const String leFTPPwd = "Sotralapp@";
  const int leFTPPort = 21;

  isLoading(true); 

  try {
    final FTPConnect ftpConnect = FTPConnect(
      leFTPHost,
      user: leFTPUser,
      pass: leFTPPwd,
      port: leFTPPort,
    );

    await ftpConnect.connect();
    final bool uploaded = await ftpConnect.uploadFile(File(photoPath));
    if (!uploaded) {
      throw Exception("Échec de l'envoi de la photo via FTP.");
    }

    await ftpConnect.disconnect();
   
    final baseUri = Uri.parse(Urls.addFraudticketimp);

    final uri = baseUri.replace(
      queryParameters: {
        "course_id": courseId,
      "code_qr": codeQr,
      "photo": photoPath.split('/').last,
      "controleur_id": storage.read("controller_id"),
      },
    );

    final response = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == "success") {
        Fluttertoast.showToast(
          msg: "Fraude signalée avec succès.",
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
      } else {
        throw Exception(data['message'] ?? "Erreur inconnue.");
      }
    } else {
      throw Exception("Erreur serveur : ${response.statusCode}");
    }
  } catch (e) {
    Fluttertoast.showToast(
      msg: "Erreur lors du signalement : $e",
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  } finally {
    isLoading(false);
  }
}

String formatStringWithSpaces(String input, int chunkSize) {
    List<String> chunks = [];
    for (int i = 0; i < input.length; i += chunkSize) {
      chunks.add(input.substring(
          i, i + chunkSize > input.length ? input.length : i + chunkSize));
    }
    return chunks.join(' ');
  }

}
