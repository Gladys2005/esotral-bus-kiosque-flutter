import 'dart:convert';
import 'dart:developer';
import 'package:esotralticket/helpers/urls.dart';
import 'package:esotralticket/models/bus_data.dart';
import 'package:esotralticket/models/course.dart';
import 'package:esotralticket/models/mission.dart';
import 'package:esotralticket/models/participant.dart';
import 'package:esotralticket/models/rapportMission.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class RapportController extends GetxController {
  var isLoading = false.obs;
  final recapBus = <RapportMission>[].obs;
  final recapBusSum = RapportMission().obs;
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

  Future<void> refreshData() async{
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
      log(missionResponse!['Data'].toString());
      if (missionResponse != null && missionResponse['Data'] is List && missionResponse['Data'].isNotEmpty) {
/*
        log((missionResponse['Data'] as List)
            .map((e) => Mission.fromJson(e)).toList()
            .where((ms) => (ms.dateheureFin != "" && ms.dateheureFin != null))
            .toList().toString());
        */


        missions.value = (missionResponse['Data'] as List)
            .map((e) => Mission.fromJson(e)).toList();

        lastMission.value = missions.last;

        if(lastMission.value.conducteur != storage.read('user_id') && lastMission.value.controleur != storage.read('user_id') && lastMission.value.billetiste != storage.read('user_id')){
          hasRapport(false);
        } else {
          //hasRapport(true);
          hasRapport(missions.isNotEmpty);
          final courseResponse = await _makeHttpRequest(
            url: Urls.gettodaylistcourses,
            queryParameters: {"mission_detail_id": lastMission.value.id},
          );

          if (courseResponse != null && courseResponse['Data'] is List && courseResponse['Data'].isNotEmpty) {
            List<Course> lesCourses= (courseResponse['Data'] as List).map((e) => Course.fromJson(e)).toList();
            courses.value = lesCourses;
            requestStatus.value = 'Courses récupérées avec succès.';

            getRapportMissionEspece(missionDetailId: lastMission.value.id!, courseId: "", agentId: storage.read("user_id"), missionKiosqueDetailId: "").then((value){
              recapBusEspece.value = value;
            });
            
            getInfoVenteTicket(missionDetailId: lastMission.value.id!, courseId: "", agentId: storage.read("user_id"), missionKiosqueDetailId: "").then((value){
              infoVenteTicket.value = value;
            });

            int nbIV = 0;
            int nbNV = 0;
            int nbIC = 0;
            int nbNC = 0;
            int nbIF = 0;
            int nbNF = 0;
            recapBus.clear();
            for(var i in courses){
             getTicketInfoByCourse(courseId: i.id.toString(), missionDetailId: lastMission.value.id!)
                 .then((value){
                recapBus.add(value);
                nbIV += int.parse(value.nbTicketImpValides ?? '0');
                nbNV += int.parse(value.nbTicketNumValides ?? '0');
                nbIC += int.parse(value.nbTicketImpControles ?? '0');
                nbNC += int.parse(value.nbTicketNumControles ?? '0');
                nbIF += int.parse(value.nbTicketImpFraude ?? '0');
                nbNF += int.parse(value.nbTicketNumControles ?? '0');

                recapBusSum.value = RapportMission(
                    nbTicketImpValides: "$nbIV",
                    nbTicketNumValides: "$nbNV",
                    nbTicketImpControles: "$nbIC",
                    nbTicketNumControles: "$nbNC",
                    nbTicketImpFraude: "$nbIF",
                    nbTicketNumFraude: "$nbNF");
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

  Future<void> imprimerRapport() async {
  isLoading(true);
  try {
    final doc = pw.Document();
    //final logo = await networkImage('https://example.com/logo.png'); // Ajoutez votre URL de logo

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
              // En-tête avec logo et informations
              _buildHeader(logo),
              pw.SizedBox(height: 20),
              
              // Section Informations Générales
              _buildInfoSection(),
              pw.SizedBox(height: 15),
              
              // Tableau des courses
              _buildCoursesSum(),
              pw.SizedBox(height: 20),
              
              // Récapitulatifs financiers
              _buildFinancialSummary(),
              pw.SizedBox(height: 15),
              
              // Pied de page
              _buildFooter(),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) => doc.save(),
    );
    Get.snackbar('Succès', 'PDF généré avec succès', 
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white);
  } catch (e) {
    _handleError("Erreur lors de la génération du PDF: $e");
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
          pw.Text('ESOTRAL TICKET', 
            style: pw.TextStyle(
              fontSize: 40,
              fontWeight: pw.FontWeight.bold)),
          pw.Text('Rapport de Mission', 
            style: pw.TextStyle(fontSize: 30)),
        ],
      ),
      pw.Container(
        height: 150,
        child: logo,
      ),
    ],
  );
}

pw.Widget _buildInfoSection() {
  return pw.Container(
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: PdfColors.grey300),
      borderRadius: pw.BorderRadius.circular(5),
    ),
    padding: pw.EdgeInsets.all(10),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Informations Générales', 
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 20)),
        pw.Divider(),
        pw.Text('Date: ${DateTime.now().toString().substring(0, 10)}',
            style: pw.TextStyle(fontSize: 20)),
        pw.Text('Bus: ${bus.value?.immatriculation ?? "N/A"}',
            style: pw.TextStyle(fontSize: 20)),
        pw.SizedBox(height: 5),
        pw.Text('Mission: ${lastMission.value.id ?? "N/A"}',
            style: pw.TextStyle(fontSize: 20)),
        pw.Text('Ligne: ${lastMission.value.nomPointA ?? "N/A"} - ${lastMission.value.nomPointB ?? "N/A"}',
            style: pw.TextStyle(fontSize: 20)),
        pw.Text('Agent: ${storage.read('user_name') ?? "Non spécifié"}',
            style: pw.TextStyle(fontSize: 20)),
      ],
    ),
  );
}

  pw.Widget _buildCoursesTable() {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
      ),
      child: pw.Table(
        border: pw.TableBorder.symmetric(
            inside: pw.BorderSide(color: PdfColors.grey300)),
        columnWidths: {
          0: pw.FlexColumnWidth(1.5),
          1: pw.FlexColumnWidth(1),
          2: pw.FlexColumnWidth(1),
          3: pw.FlexColumnWidth(1),
        },
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(color: PdfColors.grey200),
            children: [
              _headerCell('Course'),
              _headerCell('Tickets Valides'),
              _headerCell('Tickets Contrôlés'),
              _headerCell('Fraudes'),
            ],
          ),
          for (var i = 0; i < recapBus.length; i++)
            pw.TableRow(
              verticalAlignment: pw.TableCellVerticalAlignment.middle,
              children: [
                _dataCell('Course ${i + 1}'),
                _dataCell('Imp: ${recapBus[i].nbTicketImpValides ?? 0}\n'
                    'Num: ${recapBus[i].nbTicketNumValides ?? 0}'),
                _dataCell('Imp: ${recapBus[i].nbTicketImpControles ?? 0}\n'
                    'Num: ${recapBus[i].nbTicketNumControles ?? 0}'),
                _dataCell('Imp: ${recapBus[i].nbTicketImpFraude ?? 0}\n'
                    'Num: ${recapBus[i].nbTicketNumFraude ?? 0}'),
              ],
            ),
        ],
      ),
    );
  }

  pw.Widget _buildCoursesSum() {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.black),
      ),
      child: pw.Table(
        border: pw.TableBorder.symmetric(
            inside: pw.BorderSide(color: PdfColors.black)),
        columnWidths: {
          0: pw.FlexColumnWidth(1),
          1: pw.FlexColumnWidth(1),
          2: pw.FlexColumnWidth(1),
        },
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(color: PdfColors.grey200),
            children: [
              _headerCell('Tickets Valides'),
              _headerCell('Tickets Contrôlés'),
              _headerCell('Fraudes'),
            ],
          ),
            pw.TableRow(
              verticalAlignment: pw.TableCellVerticalAlignment.middle,
              children: [
                _dataCell('Imp: ${recapBusSum.value.nbTicketImpValides ?? 0}\n'
                    'Num: ${recapBusSum.value.nbTicketNumValides ?? 0}'),
                _dataCell('Imp: ${recapBusSum.value.nbTicketImpControles ?? 0}\n'
                    'Num: ${recapBusSum.value.nbTicketNumControles ?? 0}'),
                _dataCell('Imp: ${recapBusSum.value.nbTicketImpFraude ?? 0}\n'
                    'Num: ${recapBusSum.value.nbTicketNumFraude ?? 0}'),
              ],
            ),
        ]
      ),
    );
  }

pw.Widget _buildFinancialSummary() {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.Text('Récapitulatif Financier',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 25)),
      pw.SizedBox(height: 10),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Total Tickets Imprimés:',
              style: pw.TextStyle(fontSize: 20)),
          pw.Text('${((infoVenteTicket.value.nbTicketImpEspece as int?) ?? 0) + (int.tryParse(infoVenteTicket.value.nbTicketImpFlzmny as String? ?? '0') ?? 0)} FCFA',
              style: pw.TextStyle(fontSize: 20)),
        ],
      ),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Total Tickets Numériques:',
              style: pw.TextStyle(fontSize: 20)),
          pw.Text('${(infoVenteTicket.value.nbTicketNumEspece as int? ?? 0) + (int.tryParse(infoVenteTicket.value.nbTicketNumFlztmny as String? ?? '0') ?? 0)} FCFA',
              style: pw.TextStyle(fontSize: 20)),
        ],
      ),
      pw.Divider(),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Montant Total (Espèces):',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 20)),
          pw.Text('${(num.tryParse(recapBusEspece.value.totalMontantTicketImp ?? '0') ?? 0) + (num.tryParse(recapBusEspece.value.totalMontantTicketNum ?? '0') ?? 0)} FCFA',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 20)),
        ],
      ),
    ],
  );
}

pw.Widget _buildFooter() {
  return pw.Container(
    alignment: pw.Alignment.centerRight,
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Text('Généré le: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}', style: pw.TextStyle(fontSize: 20)),
        pw.Text('Agent: ${storage.read('user_name') ?? ''}', style: pw.TextStyle(fontSize: 20)),
        pw.SizedBox(height: 20),
        pw.Text('Signature:',
            style: pw.TextStyle(fontStyle: pw.FontStyle.italic, fontSize: 20)),
        pw.Container(
          height: 30,
          width: 100,
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide()),
        )),
      ],
    ),
  );
}

pw.Widget _headerCell(String text) {
  return pw.Container(
    child: pw.Container(
      padding: pw.EdgeInsets.all(5),
      child: pw.Text(text,
          style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.black, fontSize: 25)),
      color: PdfColors.white,
    ),
  );
}

pw.Widget _dataCell(String text) {
  return pw.Container(
    padding: pw.EdgeInsets.all(5),
    child: pw.Text(
      text,
      textAlign: pw.TextAlign.left,
      style: pw.TextStyle(fontSize: 25),
    ),
  );
}

}
