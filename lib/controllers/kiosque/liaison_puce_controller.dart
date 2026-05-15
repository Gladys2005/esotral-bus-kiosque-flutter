import 'dart:convert';
import 'dart:developer';

import 'package:esotralticket/helpers/urls.dart';
import 'package:esotralticket/models/client.dart';
import 'package:esotralticket/models/kiosque_data.dart';
import 'package:esotralticket/models/mission_kiosque.dart';
import 'package:esotralticket/models/puce_data.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class LiaisonPuceController extends GetxController {
  var kiosque = Rxn<KiosqueData>();
  var errorMessage = "".obs;
  var requestStatus = "".obs;
  var storage = GetStorage();
  var firstMissionData = Rxn<MissionKiosque>();
  var isLoading = false.obs;

  Future<bool> getUserInfoByPhone(
      {required String numeroPhone, required String tagId}) async {
    bool result = false;
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getuserinfobyphone).replace(
        queryParameters: {"numero_phone": numeroPhone},
      ),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          var client = Client.fromJson(data['Data'][0]);
          if (client.tagId == formatStringWithSpaces(tagId, 2)) {
            result = false;
          } else {
            result = true;
          }
        } else {
          result = false;
        }
      },
    );
    return result;
  }

  Future<bool> getPuceByTagId({required String tagId}) async {
    bool result = false;

    await _makeHttpRequest(
        uri: Uri.parse(Urls.getPuceByTagId).replace(
          queryParameters: {"tag_id": tagId},
        ),
        onSuccess: (data) {
          if (data['Data'] is List && data['Data'].isNotEmpty) {
            print("getPuceByTagId => $data");
            result = true;
          } else {
            result = false;
          }
        });
    return result;
  }

  Future<bool> getPuceByNumPuce({required String numPuceUser}) async {
    bool result = false;
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getPuceByNumPuce).replace(
        queryParameters: {"numero_puce_user": numPuceUser},
      ),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          result = true;
        } else {
          result = false;
        }
      },
    );
    return result;
  }

  Future<bool> setInfosClientByPuce(
      {required String kiosqueId,
      required String tagId,
      required String phone,
      required String nom,
      required String prenoms,
      required String numeroCarteEtudiant,
      required String anneeAcademique,
      required String dateExpiration,
      required String agentId,
      required String missionKiosqueDetailId}) async {
    var result = false;

    var containSpace = tagId.contains(" ");


    await _makeHttpRequest(
      uri: Uri.parse(Urls.modificationInfoClientByPuce)
          .replace(queryParameters: {
        "kiosque_id": kiosqueId,
        "tag_id": containSpace? tagId: formatStringWithSpaces(tagId, 2),
        "phone": phone,
        "nom": nom,
        "prenoms": prenoms,
        "numero_carte_etudiant": numeroCarteEtudiant,
        "annee_academique": anneeAcademique,
        "date_expiration": dateExpiration,
        "agent_id": agentId,
        "mission_kiosque_detail_id": missionKiosqueDetailId
      }),
      onSuccess: (data) {
        log("$kiosqueId $tagId $phone $nom $prenoms $numeroCarteEtudiant $anneeAcademique $dateExpiration $agentId $missionKiosqueDetailId");
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          kiosque.value = KiosqueData.fromJson(data['Data'][0]);
          requestStatus.value = 'Informations client modifiées avec succès.';
          result = true;
        } else {
          requestStatus.value =
              'Une erreur s\'est produite lors de la modification des informations du client.';
          result = false;
        }
        log(requestStatus.value);
      },
    );
    return result;
  }

  Future<void> getTagId({required String? numeroPuce}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getTagId).replace(
        queryParameters: {"numero_puce": numeroPuce},
      ),
      onSuccess: (data) {
        if (data['Data'] is List &&
            data['Data'].isNotEmpty &&
            data['Data'][0]) {
          return data['Data'][0]['tag_id'];
        } else {
          return '0';
        }
      },
    );
  }

  Future<bool> saveClient(
      {required String kiosqueId,
      required String tagId,
      required String phone,
      required String nom,
      required String prenoms,
      required String numeroCarteEtudiant,
      required String anneeAcademique,
      required String dateExpiration,
      required String agentId,
      required String missionKiosqueDetailId}) async {
    var result = false;

    var containSpace = tagId.contains(" ");


    await _makeHttpRequest(
      uri: Uri.parse(Urls.setphonenumber).replace(queryParameters: {
        "kiosque_id": kiosqueId,
        "tag_id": containSpace? tagId: formatStringWithSpaces(tagId, 2),
        "phone": phone,
        "nom": nom,
        "prenoms": prenoms,
        "numero_carte_etudiant": numeroCarteEtudiant,
        "annee_academique": anneeAcademique,
        "date_expiration": dateExpiration,
        "agent_id": agentId,
        "mission_kiosque_detail_id": missionKiosqueDetailId
      }),
      onSuccess: (data) {
        Fluttertoast.showToast(
          msg:
              "$kiosqueId $tagId $phone $nom $prenoms $numeroCarteEtudiant $anneeAcademique $dateExpiration $agentId $missionKiosqueDetailId",
          toastLength: Toast.LENGTH_LONG, // Longer duration for Android
          timeInSecForIosWeb: 5, // 5 seconds for iOS/Web
          gravity: ToastGravity.BOTTOM, // Position on screen (optional)
        );

        Fluttertoast.showToast(
          msg: data.toString(),
          toastLength: Toast.LENGTH_LONG,
          timeInSecForIosWeb: 5,
          gravity: ToastGravity.BOTTOM,
        );

        if (data['Data'] is List && data['Data'].isNotEmpty) {
          // kiosque.value = KiosqueData.fromJson(data['Data'][0]);
          requestStatus.value = 'Informations client modifiées avec succès.';
          result = true;
        } else {
          requestStatus.value =
              'Une erreur s\'est produite lors de la modification des informations du client.';
          result = false;
        }
        log(requestStatus.value);
      },
    );
    return result;
  }

  Future<void> fetchFirstMissionKiosque({required String kiosqueId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getFirstMissionKiosque).replace(queryParameters: {
        "kiosque_id": kiosqueId,
        "kiosquier_id": storage.read('bt_user_id')
      }),
      onSuccess: (data) async {
        log("$data}");
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          var mission = MissionKiosque.fromJson(data['Data'][0]);

          if (mission.hrDeb != "" && mission.hrFin == "") {
            firstMissionData.value = mission;
          } else if (mission.hrDeb != "" && mission.hrFin != "") {
            firstMissionData.value = null;
            kiosque.value = null;
          } else {
            firstMissionData.value = mission;
          }
          requestStatus.value = 'Mission récupérée avec succès.';
        } else {
          firstMissionData.value = null;
          kiosque.value = null;
          requestStatus.value = 'Aucune donnée valide pour la mission.';
        }

        log(firstMissionData.value!.toJson().toString());
        update(); // Mise à jour forcée de l'état
      },
    );
  }

  String formatStringWithSpaces(String input, int chunkSize) {
    List<String> chunks = [];
    for (int i = 0; i < input.length; i += chunkSize) {
      chunks.add(input.substring(
          i, i + chunkSize > input.length ? input.length : i + chunkSize));
    }
    return chunks.join(' ');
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
        log("Message : ${response.body}");
        showSnackbar('Erreur serveur', 'Code : ${response.statusCode}\nMessage : ${response.body}');
      }
    } catch (e) {
      requestStatus.value = 'Erreur : $e';
      showSnackbar('Erreur', 'Une erreur est survenue : $e');
    } finally {
      isLoading(false);
    }
  }

  void showSnackbar(String title, String message) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        backgroundColor: Colors.red,
        textColor: Colors.white);
  }
}
