import 'dart:convert';
import 'package:esotralticket/helpers/urls.dart';
import 'package:esotralticket/models/liste_ticket.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class TicketValidController extends GetxController {
  var isLoading = false.obs;
  var scans = <ScanDetails>[].obs;

  Future<void> getTicketValidatedByCourse({
    required String agentId,
    required String missionDetailId,
    required String courseId,
  }) async {
    isLoading(true);
    try {
      final Uri baseUri = Uri.parse(Urls.getListTicketValidation).replace(
  queryParameters: {
    "agent_id": agentId,
        "mission_detail_id": missionDetailId,
        "course_id": courseId,
  },
);

      final response = await http.post(
        baseUri,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['Data'] is List && data['Data'].isNotEmpty) {
           List<ScanDetails> laListe = (data['Data'] as List)
              .map((json) => ScanDetails.fromJson(json))
              .toList();
           laListe.sort((scnA, scnB) => (scnB.dateheureScan ?? '').compareTo((scnA.dateheureScan ?? '')));
          scans.value = laListe;
        } else {
          scans.clear();
        }
      } else {
        print("Error: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print("Unexpected error: $e");
    } finally {
      isLoading(false);
    }
  }
}
