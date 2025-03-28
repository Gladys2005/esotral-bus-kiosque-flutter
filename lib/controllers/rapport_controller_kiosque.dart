import 'dart:convert';
import 'dart:developer';

import 'package:esotralticket/helpers/urls.dart';
import 'package:esotralticket/models/kiosque_data.dart';
import 'package:esotralticket/models/mission_kiosque.dart';
import 'package:esotralticket/models/rapportMission.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class RapportControllerKiosque extends GetxController{
  final storage = GetStorage();
  final missionKs = <MissionKiosque>[].obs;
  final lastMission = MissionKiosque().obs;
  final recapKiosqueEspece = RapportMissionEspece().obs;
  final infoVenteTicket = InfoVenteTicket().obs;
  RxInt nbrePucesLiees = 0.obs;
  var kiosque = Rxn<KiosqueData>();

  var isLoading = false.obs;
  var errorMessage = "".obs;
  var requestStatus = "".obs;
  var hasRapport = false.obs;

  @override
  onInit(){
    super.onInit();
    getKiosque(kiosqueId: storage.read('kiosque_id'));
    recupLastKiosqueMissions();

  }

  Future<void> getKiosque({required String kiosqueId}) async {
    final missionResponse = await _makeHttpRequest(
      url: Urls.getKiosque,
      queryParameters: {"kiosque_id": kiosqueId},
    );

    if (missionResponse != null && missionResponse['Data'] is List && missionResponse['Data'].isNotEmpty) {
      kiosque.value = KiosqueData.fromJson(missionResponse['Data'][0]);
    }
  }


  Future<Map<String, dynamic>?> _makeHttpRequest({
    required String url,
    required Map<String, dynamic> queryParameters,
  }) async {
    try {
      final Uri uri = Uri.parse(url).replace(queryParameters: queryParameters);
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        _handleError('Erreur du serveur : ${response.statusCode}');
        return null;
      }
    } catch (e) {
      _handleError('Erreur de la requête : $e');
      return null;
    }
  }



  void _handleError(String message) {
    requestStatus.value = message;
    log(message, level: 2);
    isLoading(false);
  }

  Future<void> recupLastKiosqueMissions() async {
    isLoading(true);
    try {
      final missionResponse = await _makeHttpRequest(
        url: Urls.gettodaylistmissionkiosque,
        queryParameters: {"kiosque_id": storage.read('kiosque_id')},
      );

      if (missionResponse != null && missionResponse['Data'] is List && missionResponse['Data'].isNotEmpty) {
    // Cast 'missionResponse['Data']' to a List<Map<String, dynamic>> before mapping
    missionKs.value = (missionResponse['Data'] as List<dynamic>)
        .map((e) => MissionKiosque.fromJson(e as Map<String, dynamic>))
        .toList();

    lastMission.value = missionKs.first;
    hasRapport(true);

    getRapportMissionEspece(
      missionDetailId: "",
      courseId: "",
      agentId: storage.read("bt_user_id"),
      missionKiosqueDetailId: lastMission.value.id!,
    ).then((value) {
      log("${storage.read("bt_user_id")} ${lastMission.value.id}");
      recapKiosqueEspece.value = value;
      log("Recap kiosque espece: ${recapKiosqueEspece.value.toJson()}");
    });

    getInfoVenteTicket(
      missionDetailId: "",
      courseId: "",
      agentId: storage.read("bt_user_id"),
      missionKiosqueDetailId: lastMission.value.id!,
    ).then((value) {
      infoVenteTicket.value = value;
      log("Info vente ticket: ${infoVenteTicket.value.toJson()}");
    });

    getNbrePucesLiees(
      kiosquierId: storage.read("bt_user_id"),
      missionKiosqueDetailId: lastMission.value.id!,
    ).then((value) {
      nbrePucesLiees.value = value;
      log("Nombre de puces liées: $value");
    });
} else {
    hasRapport(false);
}

    } catch (e) {
      _handleError('Erreur de la requête : $e');
    } finally {
      isLoading(false);
    }
  }

  Future<RapportMissionEspece> getRapportMissionEspece({
    required String missionDetailId,
    required String courseId,
    required String agentId,
    required String missionKiosqueDetailId
  }) async {
    final baseUri = Uri.parse(Urls.getAmountEspeceByAgent);

    final uri = baseUri.replace(
      queryParameters: {
        "course_id": courseId,
        "mission_detail_id": missionDetailId,
        "agent_id": agentId,
        "mission_kiosque_detail_id": missionKiosqueDetailId
      },
    );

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
        return RapportMissionEspece.fromJson(valueData);
      } else {
        return RapportMissionEspece(agentId: agentId, nbTicketImp: "0", totalMontantTicketImp: "0", nbTicketNum: "0", totalMontantTicketNum: "0", nbPaiementFraude: "0", totalMontantPaiementFraude: "0");
      }
    } else {
      throw Exception('Failed to load ticket info');
    }
  }

  Future<InfoVenteTicket> getInfoVenteTicket({
    required String missionDetailId,
    required String courseId,
    required String agentId,
    required String missionKiosqueDetailId
  }) async {
    final baseUri = Uri.parse(Urls.getInfoByVenteTicketBus); // c'est fait expres

    final uri = baseUri.replace(
      queryParameters: {
        "course_id": courseId,
        "mission_detail_id": missionDetailId,
        "agent_id": agentId,
        "mission_kiosque_detail_id": missionKiosqueDetailId
      },
    );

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
        return InfoVenteTicket.fromJson(valueData);
      } else {
        return InfoVenteTicket(typeLigne: "0", nbTicketImpEspece: "0", nbTicketImpFlzmny: "0", nbTicketNumEspece: "0", nbTicketNumFlztmny: "0");
      }
    } else {
      throw Exception('Failed to load ticket info');
    }
  }

  Future<int> getNbrePucesLiees({
    required String kiosquierId,
    required String missionKiosqueDetailId
  }) async {
    final baseUri = Uri.parse(Urls.getnbrepuceslieesagent);

    final uri = baseUri.replace(
      queryParameters: {
        "kiosquier_id": storage.read("bt_user_id"),
        "mission_kiosque_detail_id": missionKiosqueDetailId
      },
    );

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
        return valueData['nbre'];
      } else {
        return 0;
      }
    } else {
      throw Exception('Failed to load ticket info');
    }
  }

}