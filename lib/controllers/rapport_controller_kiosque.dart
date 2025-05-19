import 'dart:convert';
import 'dart:developer';

import 'package:esotralticket/helpers/urls.dart';
import 'package:esotralticket/models/kiosque_data.dart';
import 'package:esotralticket/models/mission_kiosque.dart';
import 'package:esotralticket/models/rapportMission.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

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

  

// Ajouter dans la classe RapportControllerKiosque
Future<void> imprimerRapport() async {
  isLoading(true);
  try {
    final doc = pw.Document();
    final img = await rootBundle.load('assets/images/esotralticket.png');
    final imageBytes = img.buffer.asUint8List();
    //Create an image from the ImageBytes
    pw.Image logo = pw.Image(pw.MemoryImage(imageBytes));

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(logo),
              pw.SizedBox(height: 20),
              _buildKiosqueInfo(),
              pw.Divider(),
              _buildFinancialSection(),
              pw.SizedBox(height: 15),
              _buildTicketDetails(),
              pw.SizedBox(height: 20),
              _buildPucesSection(),
              pw.SizedBox(height: 25),
              _buildFooter(),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) => doc.save(),
    );
    
    Get.snackbar(
      'PDF Généré',
      'Rapport kiosque disponible',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
    
  } catch (e) {
    _handleError("Erreur génération PDF: ${e.toString()}");
  } finally {
    isLoading(false);
  }
}

pw.Widget _buildHeader(pw.Image logo) {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('RAPPORT KIOSQUE', 
            style: pw.TextStyle(
              fontSize: 30,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black)),
          pw.Text(kiosque.value?.nom ?? 'Kiosque non spécifié',
            style: pw.TextStyle(fontSize: 20)),
        ],
      ),
      pw.Container(
      height: 150,
      child: logo,
      ),
    ],
  );
}

pw.Widget _buildKiosqueInfo() {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text('Informations Générales',
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 20)),
      pw.SizedBox(height: 8),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Date: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
              style: pw.TextStyle(fontSize: 20)),
          pw.Text('Mission N°: ${lastMission.value.id ?? 'N/A'}',
              style: pw.TextStyle(fontSize: 20)),
        ],
      ),
      pw.Text('Responsable: ${storage.read('user_name') ?? 'Non spécifié'}',
          style: pw.TextStyle(fontSize: 20)),
    ],
  );
}

pw.Widget _buildFinancialSection() {
  return pw.Container(
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.black),
      borderRadius: pw.BorderRadius.circular(5),
    ),
    padding: pw.EdgeInsets.all(10),
    child: pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _buildAmountCard('Espèces', '${recapKiosqueEspece.value.totalMontantTicketImp ?? 0} FCFA'),
            _buildAmountCard('Mobile Money', '${recapKiosqueEspece.value.totalMontantTicketNum ?? 0} FCFA'),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Container(
          color: PdfColors.white,
          padding: pw.EdgeInsets.all(8),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('TOTAL GENERAL:',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 20)),
              pw.Text(
                '${(double.tryParse(recapKiosqueEspece.value.totalMontantTicketImp ?? '0') ?? 0) + (double.tryParse(recapKiosqueEspece.value.totalMontantTicketNum ?? '0') ?? 0)} FCFA',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 20,
                  color: PdfColors.black)),
            ],
          ),
        ),
      ],
    ),
  );
}

pw.Widget _buildAmountCard(String title, String amount) {
  return pw.Container(
    width: 100,
    padding: pw.EdgeInsets.all(8),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.black),
      borderRadius: pw.BorderRadius.circular(5),
    ),
    child: pw.Column(
      children: [
        pw.Text(title,
          style: pw.TextStyle(
            fontSize: 20,
            color: PdfColors.black)),
        pw.SizedBox(height: 5),
        pw.Text(amount,
          style: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            fontSize: 20)),
      ],
    ),
  );
}

pw.Widget _buildTicketDetails() {
  return pw.Table(
    border: pw.TableBorder.all(color: PdfColors.black),
    columnWidths: {
      0: pw.FlexColumnWidth(2),
      1: pw.FlexColumnWidth(1),
      2: pw.FlexColumnWidth(1),
    },
    children: [
      pw.TableRow(
        decoration: pw.BoxDecoration(color: PdfColors.black),
        children: [
          _tableHeader('Type Ticket'),
          _tableHeader('Quantité'),
          _tableHeader('Montant'),
        ]),
      _buildTableRow('Tickets Physiques', 
        infoVenteTicket.value.nbTicketImpEspece ?? '0', 
        recapKiosqueEspece.value.totalMontantTicketImp ?? '0'),
      _buildTableRow('Tickets Numériques', 
        infoVenteTicket.value.nbTicketNumEspece ?? '0', 
        recapKiosqueEspece.value.totalMontantTicketNum ?? '0'),
    ],
  );
}

pw.TableRow _buildTableRow(String label, String quantity, String amount) {
  return pw.TableRow(
    verticalAlignment: pw.TableCellVerticalAlignment.middle,
    children: [
      pw.Padding(
        padding: pw.EdgeInsets.all(8),
        child: pw.Text(label,
          style: pw.TextStyle(fontSize: 20))),
      pw.Padding(
        padding: pw.EdgeInsets.all(8),
        child: pw.Text(quantity,
          style: pw.TextStyle(fontSize: 20))),
      pw.Padding(
        padding: pw.EdgeInsets.all(8),
        child: pw.Text('$amount FCFA',
                  style: pw.TextStyle(fontSize: 20)),
      )
    ],
  );
}

pw.Widget _buildPucesSection() {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.center,
    children: [
      pw.Container(
        padding: pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.black),
          borderRadius: pw.BorderRadius.circular(10),
        ),
        child: pw.Text('Puces liées: ${nbrePucesLiees.value}',
          style: pw.TextStyle(
            fontSize: 20,
            color: PdfColors.black,
            fontWeight: pw.FontWeight.bold)),
      ),
    ],
  );
}

pw.Widget _buildFooter() {
  return pw.Column(
    children: [
      pw.Divider(),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Généré le: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
            style: pw.TextStyle(fontSize: 20)),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text('Signature:',
                style: pw.TextStyle(fontStyle: pw.FontStyle.italic, fontSize: 20)),
              pw.Container(
                width: 120,
                height: 1,
                color: PdfColors.white),
            ],
          ),
        ],
      ),
    ],
  );
}

pw.Widget _tableHeader(String text) {
  return pw.Padding(
    padding: pw.EdgeInsets.all(8),
    child: pw.Text(text,
      style: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.black,
        fontSize: 25
      ),
    ),
  );
}

}