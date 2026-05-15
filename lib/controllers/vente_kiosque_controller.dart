import 'dart:convert';
import 'dart:developer';
import 'package:esotralticket/models/client.dart';
import 'package:esotralticket/models/resultat_payment.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:qr_flutter/qr_flutter.dart';
import '../helpers/urls.dart';
import '../models/typeLigne.dart';


class VenteKiosqueController extends GetxController {
  Rxn<TypeLigne> selectedLigne = Rxn<TypeLigne>();
  var selectedTypeTicket = 'Imprimé'.obs;
  var selectedMoyenPaiement = 'Espèces'.obs;
  RxInt nombreTickets = 1.obs;
  var numeroTelephone = ''.obs;
  var valueLigne = ''.obs;
  RxInt nbreUtiliser = 0.obs;
  var storage = GetStorage();
  var responseMessage = ''.obs;
  RxBool isNumeriqueEnabled = false.obs; // Désactivé par défaut
  RxString tagId = ''.obs; // Stocker l'ID du tag NFC

  var isLoading = false.obs;
  var requestStatus = ''.obs;

  var availableLignes = <TypeLigne>[].obs;
  var lastPrintedUUIDs = <String>[].obs;
  var client = Client().obs;
  var isGetClientData = false.obs;

  var useScan = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAvailableLignes();
  }

  String? findLibelleById(String id) {
  try {
    final ligne = availableLignes.firstWhere((ligne) => ligne.id == id);
    return ligne.libelle; 
  } catch (e) {
    return null;
  }
}

int? findAmountById(int nbre, String id){
  try{
    final ligne = availableLignes.firstWhere((ligne) => ligne.id == id);
    return int.parse(ligne.tarifCourse) * nbre.toInt();
  } catch (e){
    return null;
  }
}


  void resetForm() {
    tagId.value = '';
    client.value = Client();
    selectedLigne.value = null;
    selectedTypeTicket.value = '';
    nombreTickets.value = 0;
    nbreUtiliser.value = 0;
    selectedMoyenPaiement.value = '';
    numeroTelephone.value = '';
    requestStatus.value = '';
    isLoading.value = false;
  }

  // Future<void> getUserTag(String tagId) async {
  //   isLoading(true);
  //   try {
  //     final response = await http.post(
  //         Uri.parse("${Urls.getUserInfoByPuce}?numero_puce=&tag_id=$tagId"));
  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       if (data['Data'] is List && data['Data'].isNotEmpty) {
  //         client.value = Client.fromJson(data['Data'][0]);
  //       } else {
  //         client.value = Client();
  //       }
  //     } else {
  //       requestStatus.value = "Erreur serveur : ${response.statusCode}";
  //     }
  //   } catch (e) {
  //     requestStatus.value = "Erreur inattendue : $e";
  //   } finally {
  //     isLoading(false);
  //   }
  // }

  bool statusForm() {
    if (selectedMoyenPaiement.value.isEmpty ||
        selectedTypeTicket.value.isEmpty) {
      return false;
    }
    if(nombreTickets.value == 0){
      return false;
    }

    if (selectedMoyenPaiement.value == "Flooz/TMoney" &&
        numeroTelephone.value.isEmpty) {
      return false;
    }
    if (selectedTypeTicket.value == "Numérique" && tagId.value == "") {
      return false;
    }
    if(tagId.value != "" && client.value.id == null) {
      return false;
    }

    return true;
  }

  Future<void> checkUserDetails(String tagId) async {
    isLoading.value = true;
    try {
      final url =
          Uri.parse("${Urls.getUserInfoByPuce}?numero_puce=&tag_id=$tagId");

      log("checkUserDetails ${url.query}");
      final response = await http.post(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['Data'] is List && data['Data'].isNotEmpty) {
          client.value = Client.fromJson(data['Data'][0]);
          numeroTelephone.value = client.value.numeroPhone!;
          isGetClientData.value = true;
        } else {
          client.value = Client();
          isGetClientData.value = false;
          numeroTelephone.value = '';
        }
      } else {
        throw Exception("Failed to fetch user details: ${response.statusCode}");
      }
    } catch (e) {
      isGetClientData.value = false;
    } finally {
      isLoading.value = false;
    }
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

  Future<void> vendreTicket(
      {required BuildContext context,
      required String agentId,
      required String courseId,
      required String missionDetailId}) async {
    if (!_validateFields()) return;

    isLoading(true);
    try {
      // Prepare the base URL
      final Uri baseUri = _getUri(selectedTypeTicket.value);

      // Construct the query parameters dynamically
      final queryParameters = {
        "nombre": nombreTickets.value.toString(),
        "type_ligne": selectedLigne.value?.id ?? '',
        "agent_id": agentId,
        "course_id": courseId,
        "mission_kiosque_detail_id": missionDetailId,
      };

      if (tagId.value != '' && selectedTypeTicket.value == "Numérique") {
        queryParameters["tag_id"] = formatStringWithSpaces(tagId.value, 2);
      }

      if (selectedTypeTicket.value == "Numérique" && selectedMoyenPaiement.value == 'Flooz/TMoney') {
        queryParameters["num_client_payeur"] = numeroTelephone.value;
      } else {
        queryParameters["num_client_payeur"] = '';
      }

      // Use Uri.replace to attach the query parameters
      final Uri uri = baseUri.replace(queryParameters: queryParameters);

      if (selectedTypeTicket.value == "Numérique" && tagId.value == '') {
        _handleError("Veuillez scanner un tag NFC.");
        return;
      }

      // Make the HTTP request
      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
      );

      _handleResponse(context, response, agentId, courseId, missionDetailId, selectedLigne.value!.libelle);
    } catch (e) {
      _handleError("Erreur inattendue : $e");
    } finally {
      isLoading(false);
    }
  }


  Future<void> reimprimerTicket() async {
    if (lastPrintedUUIDs.isEmpty) {
      requestStatus.value = "Aucune vente à réimprimer.";
      Fluttertoast.showToast(
        msg: requestStatus.value,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    try {
      // Lire les informations de l'utilisateur
      final nom = storage.read('bt_nom') ?? '';
      final prenom = storage.read('bt_prenoms') ?? '';
      final userId = (nom.isNotEmpty && prenom.isNotEmpty)
          ? "$nom $prenom"
          : "Utilisateur";

      // Réimprimer les tickets
      await printDirectly(
        uuids: lastPrintedUUIDs,
        agentId: userId,
        courseId: valueLigne.value,
        modePaiement: selectedMoyenPaiement.value,
        nbreUtiliser: nbreUtiliser.value,
        typeLigne: selectedLigne.value!.libelle
      );

      requestStatus.value = "Réimpression réussie.";
      Fluttertoast.showToast(
        msg: requestStatus.value,
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    } catch (e) {
      requestStatus.value = "Erreur lors de la réimpression : $e";
      Fluttertoast.showToast(
        msg: requestStatus.value,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  void _handleResponse(BuildContext context, http.Response response,
      String agentId, String courseId, String missionDetailId, String type_ligne) {
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['Data'] is List && data['Data'].isNotEmpty) {

        final info = InfoAffVente(
            clientName: "${client.value.nom} ${client.value.prenoms}",
            montant: "${findAmountById(nombreTickets.toInt(), selectedLigne.value!.id)}",
            nombreTickets: "${nombreTickets.value}",
            typeLigne: "${findLibelleById(selectedLigne.value!.id)}",
            nbrUsed: "${nbreUtiliser.value}",
            typeTicket: selectedTypeTicket.value,
            moyenPayment: selectedMoyenPaiement.value,
            clientPhone: "${client.value.numeroPhone}",
            clientNumeroPuce: "${client.value.numeroPuce}",
            phonePayeur: numeroTelephone.value
        );
        if (selectedTypeTicket.value == 'Imprimé') {
          if (selectedMoyenPaiement.value == 'Espèces') {
            // Typage explicite de ticketUUIDs en List<String>
            final List<String> ticketUUIDs = (data['Data'] as List)
                .map((e) => e['value'].toString())
                .toList();
            _handlePrintedCash(
                context, ticketUUIDs, agentId, courseId, missionDetailId, type_ligne);
                _showSuccessModal(
              context,
              "${client.value.nom} ${client.value.prenoms}",
              "${findAmountById(nombreTickets.toInt(), selectedLigne.value!.id)}",
              "${ticketUUIDs.length}",
              "${findLibelleById(selectedLigne.value!.id)}",
              "${nbreUtiliser.value}",
              selectedTypeTicket.value,
              selectedMoyenPaiement.value,
              "${client.value.numeroPhone}",
              "${client.value.numeroPuce}",
              phonePayeur: numeroTelephone.value
            );
          } else {
            _handleFloozIdentifier(context, data['Data'][0]['payment_ID'], info);
          }
        } else if (selectedTypeTicket.value == 'Numérique') {
          if (selectedMoyenPaiement.value == 'Espèces') {
            // Typage explicite de ticketUUIDs en List<String>
            final List<String> ticketUUIDs = (data['Data'] as List)
                .map((e) => e['value'].toString())
                .toList();
            // _handleNumericCash(
            //     context, ticketUUIDs, agentId, courseId, missionDetailId);
            _showSuccessModal(
              context,
              "${client.value.nom} ${client.value.prenoms}",
              "${findAmountById(nombreTickets.toInt(), selectedLigne.value!.id)}",
              "${nombreTickets.value}",
              "${findLibelleById(selectedLigne.value!.id)}",
              "${nbreUtiliser.value}",
              selectedTypeTicket.value,
              selectedMoyenPaiement.value,
                "${client.value.numeroPhone}",
                "${client.value.numeroPuce}",
                phonePayeur: numeroTelephone.value
            );
          } else {
            _handleFloozIdentifier(context, data['Data'][0]['payment_ID'], info);
          }
        }
      } else {
        _handleError(data['message'] ?? "Réponse inattendue du serveur.");
      }
    } else {
      _handleError("${response.statusCode}");
    }
  }

  void _showSuccessModal(
    BuildContext context,
    String clientName,
    String montant,
    String nombreTickets,
    String typeLigne, 
    String nbrUsed,
    String typeTicket,
    String moyenPayment,
    String clientPhone,
    String clientNumeroPuce,
      {
        String phonePayeur = "",
        ResultatPmt? rsltPmt
      }
  ) {
    final blSuccess = (rsltPmt == null) ||
        (switch(rsltPmt.cause){
            ReliquatPaiement.pmtCause_VTEIMP => rsltPmt.rsltIMP.isNotEmpty,
            ReliquatPaiement.pmtCause_VTENUM => rsltPmt.rsltNUM,
            ReliquatPaiement.pmtCause_FRAUDE => rsltPmt.rsltFRD.montantRestant > -1,
            _ => false
            });
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Container(
            width: double.infinity,
            alignment: Alignment.center,
            color: (blSuccess) ? Colors.green : Colors.redAccent,
            child: Text(
              (blSuccess) ? "Détails de la vente" : "Échec de la vente",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white
              ),
            )
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (client.value.nom != null)
                Text(
                  "Client : $clientName\n\t Phone : $clientPhone\n\t N°Puce : $clientNumeroPuce",
                  style: const TextStyle(fontSize: 16),
                ),
              if (phonePayeur.isNotEmpty)
              Text(
                "N° Payeur : $phonePayeur",
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                "Montant : $montant F",
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                "Nombre de tickets : $nombreTickets",
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                "Type de ligne : $typeLigne",
                style: const TextStyle(fontSize: 16),
              ),
              if (int.parse(nbrUsed) > 0)
                Text(
                  "Nombre à utiliser : $nbrUsed",
                  style: const TextStyle(fontSize: 16),
                ),
              Text(
                "Type de ticket : $typeTicket",
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                "Moyen de paiement : $moyenPayment",
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                nouvelleVente();
                Get.back();
              },
              child: const Text(
                "OK",
                style: TextStyle(color: Colors.blue),
              ),
            ),
          ],
        );
      },
    );
  }

  void _handleFloozIdentifier(BuildContext context, String data, InfoAffVente info) {
    final identifier = data;
    requestStatus.value = "Transaction initiée avec l'identifier : $identifier";
    Fluttertoast.showToast(
      msg: requestStatus.value,
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
    final tempsAttente = 50;
    Future<ResultatPmt>.delayed(Duration(seconds: tempsAttente),
            () async {
        return await checkPayment(identifier: identifier);
      }
    ).then(
      (rsltPmt) async {
        if (rsltPmt.cause > 0) {
          return rsltPmt;
        } else {
          return await Future<ResultatPmt>.delayed(Duration(seconds: tempsAttente),
                  () async {
                return await checkPayment(identifier: identifier);
              });
        }
      }
    ).then(
        (rsltPmt) async {
          print("handleFloozIdentifier ${rsltPmt.toString()}");
          _showSuccessModal(context,
              info.clientName,
              info.montant,
              info.nombreTickets,
              info.typeLigne,
              info.nbrUsed,
              info.typeTicket,
              info.moyenPayment,
              info.clientPhone,
              info.clientNumeroPuce,
              phonePayeur: info.phonePayeur,
              rsltPmt: rsltPmt
          );
        }
    );
  }

  // Future<void> _handleNumericCash(BuildContext context, List<String> dataList,
  //     String agentId, String courseId, String missionDetailId) async {
  //   // requestStatus.value = "Impression réussie. Codes QR générés.";
  //   final validList = <String>[];
  //   Fluttertoast.showToast(
  //     msg: requestStatus.value,
  //     backgroundColor: Colors.green,
  //     textColor: Colors.white,
  //   );

  //   // for (var i = 0; i < nbreUtiliser.value; i++) {
  //   //   validTicket(
  //   //       codeQR: dataList[i],
  //   //       courseId: courseId,
  //   //       missionDetailId: missionDetailId);
  //   //   validList.add(dataList[i]);
  //   // }

  //   lastPrintedUUIDs.value = validList;

  //   final nom = storage.read('nom');
  //   final prenom = storage.read('prenoms');
  //   final userId = "$nom $prenom";

  //   // Appeler l'impression pour tous les tickets sur une seule page
  //   await printDirectly(
  //     uuids: validList,
  //     agentId: userId.toString(),
  //     courseId: valueLigne.value,
  //     modePaiement: selectedMoyenPaiement.value,
  //     nbreUtiliser: nbreUtiliser.value,
  //   );
  // }

  Future<void> _handlePrintedCash(BuildContext context, List<String> dataList,
      String agentId, String courseId, String missionDetailId, String type_ligne) async {
    // requestStatus.value = "Impression réussie. Codes QR générés.";
    Fluttertoast.showToast(
      msg: requestStatus.value,
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );

    for (var i = 0; i < nbreUtiliser.value; i++) {
      validTicket(
          codeQR: dataList[i],
          courseId: courseId,
          missionDetailId: missionDetailId);
    }

    lastPrintedUUIDs.value = dataList;

    final nom = storage.read('nom') ?? "";
    final prenom = storage.read('prenoms') ?? "";
    final userId = "$nom $prenom";

    // Appeler l'impression pour tous les tickets sur une seule page
    await printDirectly(
      uuids: dataList,
      agentId: userId.toString(),
      courseId: valueLigne.value,
      modePaiement: selectedMoyenPaiement.value,
      nbreUtiliser: nbreUtiliser.value,
      typeLigne: type_ligne
    );
  }

  QrImageView _generateQRCode(String uuid) {
    return QrImageView(
      data: uuid,
      version: QrVersions.auto,
      size: 200.0,
    );
  }

  bool _validateFields() {
    if (selectedLigne.value == null) {
      _handleError("Veuillez sélectionner une ligne.");
      return false;
    }
    if (selectedTypeTicket.value.isEmpty) {
      _handleError("Veuillez sélectionner un type de ticket.");
      return false;
    }
    if (nombreTickets.value <= 0) {
      _handleError("Le nombre de tickets doit être supérieur à zéro.");
      return false;
    }
    if (selectedMoyenPaiement.value != 'Espèces' &&
        (numeroTelephone.value.isEmpty ||
            !_isValidPhoneNumber(numeroTelephone.value))) {
      _handleError("Veuillez entrer un numéro de téléphone valide.");
      return false;
    }
    return true;
  }

  bool _isValidPhoneNumber(String phone) {
    final regex = RegExp(r'^\d{8,15}$');
    return regex.hasMatch(phone);
  }

  void _handleError(String message) {
    requestStatus.value = message;
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  }

  void nouvelleVente() {
    selectedLigne.value =
        availableLignes.isNotEmpty ? availableLignes.first : null;
    selectedTypeTicket.value = 'Imprimé';
    client.value = Client();
    tagId.value = '';
    selectedMoyenPaiement.value = 'Espèces';
    nombreTickets.value = 1;
    numeroTelephone.value = '';
    nbreUtiliser.value = 0;
    requestStatus.value = '';
    Fluttertoast.showToast(
      msg: "Formulaire réinitialisé.",
      backgroundColor: Colors.blue,
      textColor: Colors.white,
    );
  }

  Uri _getUri(String typeTicket) {
    return typeTicket == 'Imprimé'
        ? Uri.parse(Urls.venteTicketImp)
        : Uri.parse(Urls.venteTicketNum);
  }

  Map<String, dynamic> _buildPayload({
    required String agentId,
    required String courseId,
    required String missionDetailId,
    String? tagId,
  }) {
    final payload = {
      "num_client_payeur": numeroTelephone.value,
      "nombre": nombreTickets.value,
      "type_ligne": selectedLigne.value?.id,
      "agent_id": agentId,
      "course_id": courseId,
      "mission_kiosque_detail_id": missionDetailId,
    };
    if (tagId != null) payload["tag_id"] = formatStringWithSpaces(tagId, 2);
    return payload;
  }

  void updateSelectedMoyenPaiement(String? value) {
    final newValue = (selectedTypeTicket.value == "Imprimé")
        ? "Espèces"
        : value;
    selectedMoyenPaiement.value = newValue ?? '';
  }

  void updateNombreTickets(int value) {
    nombreTickets.value = value;
  }

  // void updateNumeroTelephone(String value) {
  //   numeroTelephone.value = value.trim();
  // }

  void updateNombreUtiliser(int value) {
    nbreUtiliser.value = value;
  }

  Future<bool> validTicket({
    required String codeQR,
    required String courseId,
    required String missionDetailId,
  }) async {
    isLoading(true);
    try {
      final baseUri = Uri.parse(Urls.validateTicket);

      final uri = baseUri.replace(
        queryParameters: {
          "code_qr": codeQR,
          "course_id": courseId,
          "agent_id": storage.read("bt_user_id"),
        },
      );

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Data'] is List &&
            data['Data'].isNotEmpty &&
            data['Data'][0]['StatusCode'] != '200') {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } catch (e) {
      responseMessage.value = "Erreur: $e";
      return false;
    } finally {
      isLoading(false);
    }
  }

  Future<void> printDirectly({
    required List<String> uuids,
    required String agentId,
    required String courseId,
    required String modePaiement,
    required int nbreUtiliser,
    required String typeLigne
  }) async {
    final doc = pw.Document();
    log("UUIDs à imprimer : ${uuids.toString()}");
    log("Nombre de tickets utilisés : $nbreUtiliser");

    try {
      // Génération des pages PDF pour chaque UUID
      for (int i = 0; i < uuids.length; i++) {
        final isUsed =
            i < nbreUtiliser; // Marquer comme "utilisé" si dans la limite
        doc.addPage(
          pw.Page(
            build: (pw.Context context) {
              return _buildTicket(
                uuid: uuids[i],
                agentId: agentId,
                courseId: courseId,
                modePaiement: modePaiement,
                isUsed: isUsed,
                typeLigne: typeLigne
              );
            },
          ),
        );
      }

      // Impression directe sans sélection d'imprimante
      log("Début de l'impression directe.");
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => doc.save(),
      );

      Fluttertoast.showToast(
        msg: "Impression réussie.",
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
    } catch (e) {
      // Gestion des erreurs
      log("Erreur lors de l'impression : $e");
      Fluttertoast.showToast(
        msg: "Erreur d'impression : $e",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  pw.Widget _buildTicket({
    required String uuid,
    required String agentId,
    required String courseId,
    required String modePaiement,
    required String typeLigne,
    required bool
        isUsed, // Nouveau paramètre pour savoir si le ticket est utilisé
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Titre du ticket
        pw.Text(
          "TICKETS DE BUS SOTRAL",
          style: pw.TextStyle(fontSize: 40, fontWeight: pw.FontWeight.bold),
          textAlign: pw.TextAlign.center,
        ),
        pw.SizedBox(height: 20),

        // Informations générales
        pw.Text("AGENT: $agentId", style: const pw.TextStyle(fontSize: 30)),
        pw.Text("TYPE LIGNE: $typeLigne",
            style: const pw.TextStyle(fontSize: 30)),
        pw.Text("HEURE: ${DateTime.now()}",
            style: const pw.TextStyle(fontSize: 30)),
        pw.Text("MODE DE PAIEMENT: $modePaiement",
            style: const pw.TextStyle(fontSize: 30)),
        pw.SizedBox(height: 20),

        // Marquage si le ticket est utilisé
        if (isUsed)
          pw.Container(
            alignment: pw.Alignment.center, // Centre le texte horizontalement
            child: pw.Text(
              "++++ DÉJÀ UTILISÉ ++++",
              style: pw.TextStyle(
                fontSize: 30,
                color: PdfColors.red,
                fontWeight: pw.FontWeight.bold,
              ),
              textAlign: pw.TextAlign.center,
            ),
          ),
        pw.SizedBox(height: 20),

        // QR Code
        pw.Center(
          child: pw.BarcodeWidget(
            barcode: pw.Barcode.qrCode(),
            data: uuid,
            width: 300,
            height: 300,
          ),
        ),
        pw.SizedBox(height: 10),

        // Message de fin
        pw.Text(
          "Bonne course, Bonne journée!",
          style: const pw.TextStyle(fontSize: 40),
          textAlign: pw.TextAlign.center,
        ),
        pw.Divider(thickness: 1, color: PdfColors.grey), // Séparateur
        pw.SizedBox(height: 20),
      ],
    );
  }

  void setTypeTicketToNumerique(String nfcTagId) {
    selectedTypeTicket.value = 'Numérique';
    isNumeriqueEnabled.value = true; // Activer "Numérique"
    tagId.value = nfcTagId;
  }

  void updateSelectedTypeTicket(String? value) {
    if (value == 'Numérique' && !isNumeriqueEnabled.value) {
      return; // Empêcher la sélection si non activé
    }
    selectedTypeTicket.value = value ?? 'Imprimé';
  }

  String formatStringWithSpaces(String input, int chunkSize) {
    List<String> chunks = [];
    for (int i = 0; i < input.length; i += chunkSize) {
      chunks.add(input.substring(
          i, i + chunkSize > input.length ? input.length : i + chunkSize));
    }
    return chunks.join(' ');
  }

  Future<ResultatPmt> checkPayment({
    required String identifier,
  }) async {
    var cause = 0;
    var rsltNum = false;
    var rsltImp = List<String>.empty();
    var rsltFrd = ReliquatPaiement(
        montantRestant: -1,
        montantARetourner: -1,
        paymentID: -1);
    try {
      final baseUri = Uri.parse(Urls.getinfobypaymentid);

      final uri = baseUri.replace(
        queryParameters: {
          "identifier": identifier,
        },
      );

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Data'] is List &&
            data['Data'].isNotEmpty) {
          print("pmtCause_VTENUM => ${(data['Data'] as List)[0].toString()}");
          try{
            cause = ReliquatPaiement.pmtCause_VTEIMP;
            rsltImp = (data['Data'] as List)
                .map((e) => e['value'].toString())
                .where((value) => value != "null")
                .toList();

            if (rsltImp.isEmpty){
                cause = ReliquatPaiement.pmtCause_VTENUM;
                rsltNum = true;
                for (var e in (data['Data'] as List)) {
                  rsltNum = rsltNum && (e['StatusCode'].toString() == '200'
                  && (e['StatusMessage'].toString()
                      != "0 Tickte(s) crees"));
                }
            }
          }  catch (eNum){
            try{
              cause = ReliquatPaiement.pmtCause_FRAUDE;
              rsltFrd = ReliquatPaiement.fromJson((data['Data'] as List)[0]);
            }  catch (eFrd){
              cause = 0;
            }
          }
        }
      }
    } catch (e) {
      responseMessage.value = "Erreur: $e";
    }
      return ResultatPmt(
          identifier: identifier,
          cause: cause,
          rsltIMP: rsltImp,
          rsltNUM: rsltNum,
          rsltFRD: rsltFrd,
          servi: false);
  }







}



