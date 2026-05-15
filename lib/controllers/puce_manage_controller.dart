import 'dart:convert';
import 'dart:developer';
import 'package:esotralticket/helpers/urls.dart';
import 'package:esotralticket/models/client.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class PuceManageController extends GetxController {
  final GetStorage storage = GetStorage();

  // Données clients et puces
  Rx<Client?> client = Rx<Client?>(null);
  RxString phoneNumber = "".obs;
  RxString tagId = "".obs;
  RxString numeroPuce = "".obs;
  RxBool isLoading = false.obs;
  RxBool hasClientData = false.obs;
  var tagStatus = 0.obs;

  // NFC & QR Scanning
  QRViewController? qrController;
  RxBool isScanningQR = true.obs;
  RxBool isNFCActive = false.obs;
  RxBool isRunningNFC = false.obs;
  var isNewTag = false.obs;

  /// 📲 Récupérer les infos d'un client par son numéro de téléphone
  Future<void> getUserInfoByPhone({required String numeroPhone}) async {
    client.value = null;
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getuserinfobyphone).replace(
        queryParameters: {"numero_phone": numeroPhone},
      ),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          client.value = Client.fromJson(data['Data'][0]);
          Fluttertoast.showToast(msg: 'Client récupéré avec succès.');
        } else {
          Fluttertoast.showToast(msg: 'Aucun client trouvé.');
        }
      },
    );
  }

  Future<bool> getPuceByTagId({required String tagId}) async {
    bool result = false;
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getPuceByTagId).replace(
        queryParameters: {"tag_id": tagId},
      ),
      onSuccess: (data) {
        if(data['Data'] is List){
          if(data['Data'].isNotEmpty){
            if(data['Data'][0]["numero_phone"] != ""){
              result = true;
              tagStatus.value = 0;
            } else {
              result = false;
              tagStatus.value = 1;
            }
          } else {
            result = false;
            tagStatus.value = 2;
          }
        } 
      }
    );
    return result;
  }

  Future<bool> getPuceByNumPuce({required String numPuceUser}) async {
    bool result = false;
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getPuceByNumPuce).replace(
        queryParameters: {"numero_puce_user": numPuceUser},
      ),
      onSuccess: (data) {
        if(data['Data'] is List){
          if(data['Data'].isNotEmpty){
            if(data['Data'][0]["numero_phone"] != ""){
              result = true;
              tagStatus.value = 0;
            } else {
              result = false;
              tagStatus.value = 1;
            }
          } else {
            result = false;
            tagStatus.value = 2;
          }
        } 
      },
      
    );
    return result;
  }

  /// 🔍 Récupérer l'identifiant du tag via un numéro de puce
  Future<void> getTagId({required String numeroPuce}) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getTagId).replace(
        queryParameters: {"numero_puce": numeroPuce},
      ),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          tagId.value = data['Data'][0]['tag_id'];
          Fluttertoast.showToast(msg: "Tag ID récupéré avec succès.");
        } else {
          tagId.value = "0";
          Fluttertoast.showToast(msg: "Tag ID introuvable.");
        }
      },
    );
  }

  /// ✅ Activer/Désactiver une puce
  Future<void> puceActivate({
    required String numeroPhone,
    required String numeroPuce,
    required String tagId,
    required String newStatus, // '1' pour activer, '0' pour désactiver
  }) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.activationdesactivation).replace(
        queryParameters: {
          "numero_phone": numeroPhone,
          "numero_puce": numeroPuce,
          "tag_id": tagId,
          "new_status": newStatus,
        },
      ),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          Fluttertoast.showToast(
              msg: newStatus == '1' ? "Puce activée !" : "Puce désactivée !");
          getUserInfoByPhone(numeroPhone: numeroPhone);
        } else {
          Fluttertoast.showToast(msg: "Échec de l'opération.");
        }
      },
    );
  }

  /// 💾 Sauvegarder une puce
  Future<void> savePuce({
    required String tagId,
    required String phone,
    required String nom,
    required String prenoms,
    required String numeroCarteEtudiant,
    required String anneeAcademique,
    required String dateExpiration,
    required String agentId,
    required String missionKiosqueDetailId,
  }) async {
    await _makeHttpRequest(
      uri: Uri.parse(Urls.remplacementpuce).replace(
        queryParameters: {
          "numero_phone": phone,
          "new_tag_id": tagId,
          "agent_id": agentId,
          "mission_kiosque_detail_id": missionKiosqueDetailId,
        },
      ),
      onSuccess: (data) {
        if(data['Data'] is List && data['Data'].isNotEmpty && data['Data'][0]['StatusCode'] == '200') {
          Fluttertoast.showToast(msg: "Puce enregistrée avec succès !");
        } else {
          Fluttertoast.showToast(msg: "Échec de l'enregistrement de la puce.");
        }
        
        
      },
    );
  }

  /// 📡 Démarrer l'écoute NFC
  Future<void> startNFCStream() async {
    if (isNFCActive.value) return;
    isNFCActive.value = true;
    isRunningNFC.value = true;

    try {
      var availability = await FlutterNfcKit.nfcAvailability;
      if (availability != NFCAvailability.available) {
        Fluttertoast.showToast(msg: "NFC non disponible sur cet appareil");
        isNFCActive.value = false;
        return;
      }

      while (isRunningNFC.value) {
        try {
          var tag = await FlutterNfcKit.poll(
            timeout: const Duration(seconds: 10),
            iosMultipleTagMessage: "Plusieurs tags détectés. Veuillez en scanner un seul.",
            iosAlertMessage: "Veuillez scanner un tag NFC.",
          );

          tagId.value = tag.id;
          checkUserDetails(tag.id);
          Fluttertoast.showToast(msg: "Tag NFC détecté : ${tag.id}");
        } catch (e) {
          log("Erreur NFC : $e");
          // Fluttertoast.showToast(msg: "Erreur NFC : $e");
        } finally {
          await FlutterNfcKit.finish();
        }
      }
    } catch (e) {
      log("Erreur NFC générale : $e");
    } finally {
      isNFCActive.value = false;
    }
  }

  /// 📷 Gestion du scanner QR
  void onQRViewCreated(QRViewController myController) {
    qrController = myController;
    qrController?.scannedDataStream.listen((scanData) async {
      if (!isScanningQR.value || scanData.code == null || scanData.code!.isEmpty) return;

      isScanningQR.value = false;
      final thePrefix = "http://85.31.239.158:9090/qr_code/";
      scanData.code!.replaceAll(thePrefix, "");

      try {
        getPuceByNumPuce(numPuceUser: scanData.code!).then((value){
            if(value == true){
              tagId.value = "0";
              return;
            }
          });
        await getTagId(numeroPuce: scanData.code!);
        Fluttertoast.showToast(msg: "Données récupérées pour le QR Code : ${scanData.code}");
        qrController?.pauseCamera();
      } catch (e) {
        Fluttertoast.showToast(msg: "Erreur lors de la récupération des données : $e");
      } finally {
        await Future.delayed(const Duration(seconds: 2));
        isScanningQR.value = true;
        qrController?.resumeCamera();
      }
    });
  }

  /// 🔍 Vérifier les détails du client avec le tag ID
  Future<void> checkUserDetails(String tagId) async {
    await _makeHttpRequest(
      uri: Uri.parse("${Urls.getUserInfoByPuce}?tag_id=$tagId&numero_puce="),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty) {
          client.value = Client.fromJson(data['Data'][0]);
          isNewTag.value = false;
          Fluttertoast.showToast(msg: "Client détecté via NFC !");
        } else {
          isNewTag.value = true;
          Fluttertoast.showToast(msg: "Aucun client associé à ce tag.");
        }
      },
    );
  }

  /// ✅ Gestion des requêtes HTTP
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
        Fluttertoast.showToast(msg: "Erreur serveur : ${response.statusCode}");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Erreur : $e");
    } finally {
      isLoading(false);
    }
  }
}
