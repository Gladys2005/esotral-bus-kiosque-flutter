import 'dart:convert';
import 'dart:developer';

import 'package:esotralticket/helpers/urls.dart';
import 'package:esotralticket/models/academic_year.dart';
import 'package:esotralticket/models/client.dart';
import 'package:esotralticket/models/kiosque_data.dart';
import 'package:esotralticket/models/mission_kiosque.dart';
import 'package:esotralticket/models/rapportMission.dart';
import 'package:esotralticket/models/typeLigne.dart';
import 'package:esotralticket/screens/intro_screen.dart';
import 'package:esotralticket/screens/kiosques/dash_screen_kiosque.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

class DashKiosqueController extends GetxController {
  final storage = GetStorage();

  var codeAgent = "".obs;
  var password = "".obs;
  var kiosque = Rxn<KiosqueData>();
  var firstMissionData = Rxn<MissionKiosque>();
  var hasClientData = false.obs;
  var myClientData = Rxn<Client>();
  var client = Rxn<Client>();
  var numeroTelephone = ''.obs;
  var isGetClientData = false.obs;
  var selectedAcademicYear = 0.obs;
  var todayMissionKiosqueList = <MissionKiosque>[].obs;
  var newTag = "".obs;

  var nom = "".obs;
  var prenoms = "".obs;
  var login = "".obs;
  var isLoading = false.obs;
  var isPasswordVisible = false.obs;
  var errorMessage = "".obs;
  var requestStatus = "".obs;
  var isAuthorized = true.obs;
  var tagId = "".obs;
  var availableLignes = <TypeLigne>[].obs;
  var availableAcademicYear = <AcademicYear>[].obs;
  var phoneNumber = "".obs;
  var hasRapport = false.obs;
  var fromQr = false.obs;
  var infoNbSold = Rxn<InfoVenteTicket>();
  var infoMtSold = Rxn<RapportMissionEspece>();

  Rxn<TypeLigne> selectedLigne = Rxn<TypeLigne>();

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

  @override
  void onInit() {
    super.onInit();
    fetchAvailableLignes();
    loadUserData();
    recupLastKiosqueMissions();
    fetchKiosqueAndMissionData(kiosqueId: storage.read('kiosque_id'));
  }

  void fetchAllNigga(){
    fetchAvailableLignes();
    loadUserData();
    recupLastKiosqueMissions();
    fetchKiosqueAndMissionData(kiosqueId: storage.read('kiosque_id')).then((value) => fetchSmallRecap());
  }

  void loadUserData() {
    nom.value = storage.read('nom') ?? '';
    prenoms.value = storage.read('prenoms') ?? '';
    login.value = storage.read('login') ?? '';
  }

  Future<void> fetchKiosqueAndMissionData({required String kiosqueId}) async {
    await Future.wait([
      getKiosque(kiosqueId: kiosqueId),
      fetchFirstMissionKiosque(kiosqueId: kiosqueId),
    ]);

  }

  Future<void> getKiosque({required String kiosqueId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getKiosque)
          .replace(queryParameters: {"kiosque_id": kiosqueId}),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          kiosque.value = KiosqueData.fromJson(data['Data'][0]);
          requestStatus.value = 'Kiosque récupéré avec succès.';
        } else {
          requestStatus.value = 'Aucune donnée valide pour le bus.';
        }
        log(requestStatus.value);
      },
    );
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

        // log(firstMissionData.value!.toJson().toString());
        update(); // Mise à jour forcée de l'état
      },
    );
  }


  Future<void> fetchSmallRecap() async {
    await Future.wait(
      [
        getInfoVenteTicket(courseId:"", missionDetailId: "",
                          agentId: storage.read('bt_user_id'),
                          missionKiosqueDetailId: firstMissionData.value!.id!),
        getRapportMissionEspece(courseId:"", missionDetailId: "",
                          agentId: storage.read('bt_user_id'),
                          missionKiosqueDetailId: firstMissionData.value!.id!)
      ]
    ).then((valueList){
      if (valueList.length == 2){
        infoNbSold.value = (valueList[0]) as InfoVenteTicket;
        infoMtSold.value = (valueList[1]) as RapportMissionEspece;
      }
    });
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
        showSnackbar('Erreur serveur', 'Code : ${response.statusCode}');
      }
    } catch (e) {
      requestStatus.value = 'Erreur : $e';
      showSnackbar('Erreur', 'Une erreur est survenue : $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> savePuce(
      {required String tagId,
      required String phone,
      required String nom,
      required String prenoms,
      required String numeroCarteEtudiant,
      required String anneeAcademique,
      required String dateExpiration,
      required String agentId,
      required String missionKiosqueDetailId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.modificationInfoClientByPuce).replace(
        queryParameters: {
          "tag_id": tagId,
          "phone": phone,
          "nom": nom,
          "prenoms": prenoms,
          "numero_carte_etudiant": numeroCarteEtudiant,
          "annee_academique": anneeAcademique,
          "date_expiration": dateExpiration,
          "agent_id": agentId,
          "mission_kiosque_detail_id": missionKiosqueDetailId
        },
      ),
      onSuccess: (data) {
        if (data['Data'] is List &&
            data['Data'].isNotEmpty &&
            data['Data'][0]['id'] != null) {
          Get.back();
          Fluttertoast.showToast(msg: 'Puce enregistrée avec succès.');
        } else {
          Fluttertoast.showToast(msg: 'Aucune donnée valide pour la puce.');
        }
        log(requestStatus.value);
      },
    );
  }

  Future<void> getUserInfoByPhone({required String numeroPhone}) async {
    client.value = null;
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getuserinfobyphone).replace(
        queryParameters: {"numero_phone": numeroPhone},
      ),
      onSuccess: (data) {
        if (data['Data'] is List &&
            data['Data'].isNotEmpty &&
            data['Data'][0]['id'] != null) {
          client.value = Client.fromJson(data['Data'][0]);
          Fluttertoast.showToast(msg: 'Client récupéré avec succès.');
        } else {
          Fluttertoast.showToast(
              msg: 'Aucune donnée valide pour le numéro de téléphone.');
        }
        log(requestStatus.value);
      },
    );
  }

  Future<void> getTodayListMissionKiosque({required String kiosqueId}) async {
    // await _makeHttpRequest(
    //   uri: Uri.parse(Urls.gettodaylistmissionkiosque).replace(
    //     queryParameters: {"kiosque_id": kiosque_id},
    //   ),
    //   onSuccess: (data) {
    //     if (data['Data'] is List && data['Data'].isNotEmpty && data['Data'][0]['id'] != null) {

    //       client.value = Client.fromJson(data['Data'][0]);
    //       Fluttertoast.showToast(msg: 'Client récupéré avec succès.');
    //     } else {
    //       Fluttertoast.showToast(msg: 'Aucune donnée valide pour le numéro de téléphone.');
    //     }
    //     log(requestStatus.value);
    //   },
    // );
  }

  Future<void> setData(var flux) async {
    myClientData.value = Client.fromJson(flux);
  }

  Future<List<dynamic>> getClientPuceData(
      {required String tagId, required String numeroPuce}) async {
    try {
      final response = await http.post(
        Uri.parse(Urls.getUserInfoByPuce).replace(
          queryParameters: {"tag_id": tagId, "numero_puce": numeroPuce},
        ),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          hasClientData.value = true;
          return data['Data'];
        } else {
          hasClientData.value = false;
          return [];
        }
      } else {
        hasClientData.value = false;
        debugPrint('Server Error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      hasClientData.value = false;
      debugPrint('Error fetching client data: $e');
      return [];
    }
  }

  Future<void>  startMissionKiosque(
      {required String missionKiosqueDetailId}) async {
    await _makeHttpRequest(
        uri: Uri.parse(Urls.startMissionKiosque).replace(queryParameters: {
          "mission_kiosque_detail_id": missionKiosqueDetailId
        }),
        onSuccess: (data) {
          if (data['Data'] is List &&
              data['Data'].isNotEmpty &&
              data['Data'][0]['StatusCode'] == '200') {
            Fluttertoast.showToast(msg: data['Data'][0]['StatusMessage']);
            fetchAllNigga();
            Get.offAll(DashScreenKiosque());
          } else {
            Fluttertoast.showToast(msg: data['Data'][0]['StatusMessage']);
          }
          log(requestStatus.value);
        });
  }

  Future<void> endMissionKiosque(
      {required String missionKiosqueDetailId}) async {
    await _makeHttpRequest(
        uri: Uri.parse(Urls.endMissionKiosque).replace(queryParameters: {
          "mission_kiosque_detail_id": missionKiosqueDetailId
        }),
        onSuccess: (data) {
          if (data['Data'] is List &&
              data['Data'].isNotEmpty &&
              data['Data'][0]['StatusCode'] == '200') {
            Fluttertoast.showToast(msg: data['Data'][0]['StatusMessage']);
            firstMissionData.value = null;
            kiosque.value = null;
            Get.offAll( DashScreenKiosque());
          } else {
            Fluttertoast.showToast(msg: data['Data'][0]['StatusMessage']);
          }
          log(requestStatus.value);
        });
  }

  Future<void> remplacerPuce(
      {required String missionKiosqueDetailId,
      required String agentId,
      required String newTagId,
      required String numeroPhone}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.remplacerPuce).replace(
        queryParameters: {
          "numero_phone": numeroPhone,
          "agent_id": agentId,
          "mission_kiosque_detail_id": missionKiosqueDetailId,
          "new_tag_id": newTagId
        },
      ),
      onSuccess: (data) {
        if (data['Data'] is List &&
            data['Data'].isNotEmpty &&
            data['Data'][0]['StatusMessage'] == '200') {
          Fluttertoast.showToast(msg: data['Data'][0]['StatusMessage']);
        } else {
          Fluttertoast.showToast(msg: data['Data'][0]['StatusMessage']);
        }
        log(requestStatus.value);
      },
    );
  }

  Future<void> puceActivate(
      {required String numeroPhone,
      required String numeroPuce,
      required String tagId,
      required String newStatus}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.activationdesactivation).replace(
        queryParameters: {
          "numero_phone": numeroPhone,
          "numero_puce": numeroPuce,
          "tag_id": tagId,
          "new_status": newStatus
        },
      ),
      onSuccess: (data) {
        if (data['Data'] is List &&
            data['Data'].isNotEmpty &&
            data['Data'][0]['StatusCode'] == '200') {
          newStatus == 1
              ? Fluttertoast.showToast(msg: 'Puce activée avec succès.')
              : Fluttertoast.showToast(msg: 'Puce désactivée avec succès.');
          getUserInfoByPhone(numeroPhone: numeroPhone);
        } else {
          Fluttertoast.showToast(msg: 'Er.');
        }
        log(requestStatus.value);
      },
    );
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
          tagId.value = '0';
          result = "0";
        }
      },
    );
    return result;
  }

  Future<void> checkUserDetails(String tagId) async {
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
          client.value = Client.fromJson(data['Data'][0]);
          // numeroTelephone.value = client.value?.numeroPhone ?? '';
          isGetClientData.value = true;
          
        } else {
          client.value = Client();
          isGetClientData.value = false;
          // numeroTelephone.value = '';
        }
        newTag.value = tagId;
      } else {
        // Handle non-200 status codes
        throw Exception("Failed to fetch user details: ${response.statusCode}");
      }
    } catch (e) {
      // Log the error and handle it
      isGetClientData.value = false;
      print("Error fetching user details: pppp$e");
    }
  }

  Future<void> checkUserDetailsByQr(String numero) async {
    try {
      // Obtenir le tagId
      String tagIdValue = await getTagId(numeroPuce: numero);
      log("tagIdValue $tagIdValue");
      newTag.value = tagIdValue;
      tagId.value = tagIdValue;
      
      if (tagIdValue != "0") {
        fromQr.value = true;
        await checkUserDetails(tagIdValue);
      } else {
        client.value = Client();
        isGetClientData.value = false;
        fromQr.value = false; // Réinitialisation seulement si l'utilisateur n'existe pas
      }
    } catch (e) {
      isGetClientData.value = false;
      print("Error fetching user details: $e");
      fromQr.value = false; // Réinitialisation seulement en cas d'erreur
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
    var kiosqueId = storage.read('kiosque_id');
    storage.erase();
    storage.write('num_douchette', numDouchette);
    storage.write('id', id);
    storage.write('centre_type', centreType);
    storage.write('centre_id', centreId);
    storage.write('mac_imprimante', macImprimante);
    storage.write('mac_douchette', macDouchette);
    storage.write('num_serie', numSerie);
    storage.write('kiosque_id', kiosqueId);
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

  void _handleError(String message) {
    requestStatus.value = message;
    log(message, level: 2);
    isLoading(false);
  }

  Future<void> recupLastKiosqueMissions() async {
    isLoading(true);
    try {
      final leKsqId = storage.read('kiosque_id');
      final leKsqrId = storage.read('bt_user_id');
      final url = Uri.parse(
          "${Urls.gettodaylistmissionkiosque}?kiosque_id=${leKsqId}");
      final response = await http.post(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          //hasRapport(true);

          final allMine = (data['Data'] as List)
              .map((e) => MissionKiosque.fromJson(e))
              .toList()
              .where((ms) => ms.kiosquierId == leKsqrId && (ms.hrFin != "" && ms.hrFin != null));
          hasRapport(allMine.isNotEmpty);


        } else {
          hasRapport(false);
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



  @override
  void dispose() {
    // Libérer les ressources ici
    client.close();
    kiosque.close();
    firstMissionData.close();
    hasClientData.close();
    myClientData.close();
    numeroTelephone.close();
    isGetClientData.close();
    selectedAcademicYear.close();
    todayMissionKiosqueList.close();
    newTag.close();
    nom.close();
    prenoms.close();
    login.close();
    isLoading.close();
    isPasswordVisible.close();
    errorMessage.close();
    requestStatus.close();
    isAuthorized.close();
    tagId.close();
    availableLignes.close();
    availableAcademicYear.close();
    phoneNumber.close();
    hasRapport.close();
    fromQr.close();
    super.dispose();
  }
}
