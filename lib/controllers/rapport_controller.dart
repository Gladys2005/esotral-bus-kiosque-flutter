import 'dart:convert';
import 'dart:developer';
import 'package:esotralticket/helpers/urls.dart';
import 'package:esotralticket/models/bus_data.dart';
import 'package:esotralticket/models/course.dart';
import 'package:esotralticket/models/mission.dart';
import 'package:esotralticket/models/participant.dart';
import 'package:esotralticket/models/rapportMission.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class RapportController extends GetxController {
  var isLoading = false.obs;
  final recapBus = <RapportMission>[].obs;
  final recapBusEspece = RapportMissionEspece().obs;
  final infoVenteTicket = InfoVenteTicket().obs;
  final missions = <Mission>[].obs;
  final lastMission = Mission().obs;
  final courses = <Course>[].obs;
  final participants = Participant().obs;
  var hasRapport = false.obs;
  var bus = Rxn<BusData>();

  @override
  onInit(){
    super.onInit();
    getBus();
    recupLastMission();
  }

  var errorMessage = "".obs;
  var requestStatus = "".obs;
  final storage = GetStorage();

 
  void _handleError(String message) {
    requestStatus.value = message;
    log(message, level: 2);
    isLoading(false);
  }

  Future<void> getBus() async {
    final missionResponse = await _makeHttpRequest(
        url: Urls.getBus,
        queryParameters: {"bus_id": storage.read('bus_id')},
      );

      if (missionResponse != null && missionResponse['Data'] is List && missionResponse['Data'].isNotEmpty) {
        bus.value = BusData.fromJson(missionResponse['Data'][0]);
      }
  }


  Future<void> recupLastMission() async {
    isLoading(true);
    try {
      // Étape 1 : Récupérer les missions
      final missionResponse = await _makeHttpRequest(
        url: Urls.gettodaylistmissionbus,
        queryParameters: {"bus_id": storage.read('bus_id')},
      );

      if (missionResponse != null && missionResponse['Data'] is List && missionResponse['Data'].isNotEmpty) {
        missions.value = missionResponse['Data'].map((e) => Mission.fromJson(e)).toList();
        lastMission.value = missions.last;

        if(lastMission.value.conducteur != storage.read('user_id') && lastMission.value.controleur != storage.read('user_id') && lastMission.value.billetiste != storage.read('user_id')){
          hasRapport(false);
        } else {
          hasRapport(true);
          final courseResponse = await _makeHttpRequest(
            url: Urls.gettodaylistcourses,
            queryParameters: {"mission_detail_id": lastMission.value.missionBusId},
          );

          if (courseResponse != null && courseResponse['Data'] is List && courseResponse['Data'].isNotEmpty) {
            courses.value = courseResponse['Data'].map((e) => Course.fromJson(e)).toList();
            requestStatus.value = 'Courses récupérées avec succès.';

            getRapportMissionEspece(missionDetailId: lastMission.value.missionBusId!, courseId: "", agentId: storage.read("user_id"), missionKiosqueDetailId: "").then((value){
              recapBusEspece.value = value;
            });
            
            getInfoVenteTicket(missionDetailId: lastMission.value.missionBusId!, courseId: "", agentId: storage.read("user_id"), missionKiosqueDetailId: "").then((value){
              infoVenteTicket.value = value;
            });
            for(var i in courses){
             getTicketInfoByCourse(courseId: i.id.toString(), missionDetailId: lastMission.value.missionBusId!).then((value){
            recapBus.add(value);

            });
            }
          } else {
            _handleError('Aucune course trouvée pour la mission.');
          }
        }
        
      } else {
        hasRapport(false);
      }
    } catch (e) {
      _handleError('Erreur de la requête : $e');
    } finally {
      isLoading(false);
    }
  }


  /// Fonction générique pour effectuer une requête HTTP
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

    Future<RapportMission> getTicketInfoByCourse({
    required String courseId,
    required String missionDetailId,
  }) async {
    final baseUri = Uri.parse(Urls.getTicketInfos);

    final uri = baseUri.replace(
      queryParameters: {
        "course_id": courseId,
        "mission_detail_id": missionDetailId,
        "agent_id": storage.read("user_id"),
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
        return RapportMission.fromJson(valueData);
      } else {
        throw Exception('No data found');
      }
    } else {
      throw Exception('Failed to load ticket info');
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
        "agent_id": storage.read("user_id"),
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
        throw Exception('No data found');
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
    final baseUri = Uri.parse(Urls.getInfoByVenteTicketBus);

    final uri = baseUri.replace(
      queryParameters: {
        "course_id": courseId,
        "mission_detail_id": missionDetailId,
        "agent_id": storage.read("user_id"),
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
        throw Exception('No data found');
      }
    } else {
      throw Exception('Failed to load ticket info');
    }
  }

}
