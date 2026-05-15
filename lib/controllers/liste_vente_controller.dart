import 'dart:convert';
import 'package:esotralticket/helpers/urls.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:esotralticket/models/liste_vente.dart';

class ListeVenteController extends GetxController {
  var isLoading = false.obs;
  var ventes = <ListeVente>[].obs;

  Future<void> getVenteByCourse({
    required String agentId,
    required String missionDetailId,
    required String courseId,
    required String missionKiosqueDetailId,
  }) async {
    isLoading(true);
    try {
      final Uri baseUri = Uri.parse(Urls.getHistoVenteByMission).replace(
        queryParameters: {
          "agent_id": agentId,
          "mission_detail_id": missionDetailId,
          "course_id": courseId,
          "mission_kiosque_detail_id": missionKiosqueDetailId,
        },
      );


      final response = await http.post(
        baseUri,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['Data'] is List && data['Data'].isNotEmpty) {
          List<ListeVente> laListe = (data['Data'] as List)
              .map((json) => ListeVente.fromJson(json))
              .toList();
          laListe.sort((vteA, vteB) => (vteB.dateheureVente ?? '').compareTo((vteA.dateheureVente ?? '')));
          ventes.value = laListe;
        } else {
          ventes.clear();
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
