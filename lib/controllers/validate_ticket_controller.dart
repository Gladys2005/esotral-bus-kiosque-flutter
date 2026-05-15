import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:volume_controller/volume_controller.dart';
import '../helpers/urls.dart';
import 'package:audioplayers/audioplayers.dart';


class ValidateTicketController extends GetxController {
  var isLoading = false.obs;
  var responseMessage = ''.obs;
  var ticketsImprimesValides = 0.obs;
  var ticketsNumeriquesValides = 0.obs;
  var nbTicketImpControles = 0.obs;
  var nbTicketNumControles = 0.obs;
  var nbTicketImpFraude = 0.obs;
  var nbTicketNumFraude = 0.obs;
  var storage = GetStorage();
  var ticketsValidated = [].obs;
  var colorTag = true.obs;
  // var tagToPrint = ''.obs;
  final AudioPlayer audioPlayer = AudioPlayer();

  Future<void> setMaxVolume() async{
    // Optional: hide system volume UI
    VolumeController.instance.showSystemUI = false;
    // Set volume to max
    await VolumeController.instance.setVolume(1.0);
    // Check current volume
    double currentVolume = await VolumeController.instance.getVolume();
    print('Current volume: $currentVolume');
  }

  Future<void> validTicket({
    required String codeQR,
    required String courseId,
    required String missionDetailId,
  }) async {
    isLoading(true);
    setMaxVolume();
    try {
      final baseUri = Uri.parse(Urls.validateTicket);

      final uri = baseUri.replace(
        queryParameters: {
          "code_qr": codeQR,
          "course_id": courseId,
          "agent_id": storage.read("user_id"),
        },
      );

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
      );

      if (ticketsValidated.contains(codeQR)) {
        Fluttertoast.showToast(
            msg: "Ticket déjà validé",
            backgroundColor: Colors.yellow,
            textColor: Colors.black);
        return;
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['Data'] is List &&
            data['Data'].isNotEmpty &&
            data['Data'][0]['StatusCode'] == '200') {
          ticketsValidated.add(codeQR);

          // Fluttertoast.showToast(msg: data['Data'][0]['StatusMessage']);
          responseMessage.value = "IMPRIMÉ";
          colorTag.value = true;
          await audioPlayer.play(AssetSource('audio/valide.wav'));
          await getTicketInfoByCourse(
              courseId: courseId,
              missionDetailId: missionDetailId); // Mise à jour
        } else {
          responseMessage.value = "IMPRIMÉ";
          colorTag.value = false;
          await audioPlayer.play(AssetSource('audio/invalide.wav'));
        }
      } else {
        Fluttertoast.showToast(
            msg: "Erreur du serveur: ${response.statusCode}. Réessayez.");
      }
    } catch (e) {
      responseMessage.value = "Erreur: $e";
    } finally {
      isLoading(false);
    }
  }

  String formatStringWithSpaces(String input, int chunkSize) {
    List<String> chunks = [];
    for (int i = 0; i < input.length; i += chunkSize) {
      chunks.add(input.substring(
          i, i + chunkSize > input.length ? input.length : i + chunkSize));
    }
    return chunks.join(' ');
  }

 Future<void> validTicketNum({
  required String tagId,
  required String courseId,
  required String missionDetailId,
}) async {
  isLoading(true); // Activate loader
  setMaxVolume();
  try {
    bool containSpace = tagId.contains(" ");
    final uri = Uri.parse(Urls.validateTicketNum).replace(
      queryParameters: {
        "tag_id": containSpace == true? tagId:formatStringWithSpaces(tagId, 2),
        "course_id": courseId,
        "nombre": "1",
        "agent_id": storage.read("user_id")?.toString() ?? "0",
      },
    );

    log("URI: $uri");

    final response = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
    );

    log("Response: ${response.body}");

    if (response.statusCode == 200) {
  final data = json.decode(response.body);

  if (data['Data'] is List && data['Data'].isNotEmpty) {
    final firstItem = data['Data'][0]; // Access the first item correctly

    if (firstItem.containsKey('StatusCode') && firstItem['StatusCode'] == '400') {
      responseMessage.value = firstItem['StatusMessage'];
      if (responseMessage.value == "Puce inactive") {
        responseMessage.value = "Puce inconnue / inactive";
      }
      colorTag.value = false;

      // Play the audio file for 'false'
      await audioPlayer.play(AssetSource('audio/invalide.wav'));
    } else if (firstItem.containsKey('id')) {
      if (firstItem['id'] == '') {
        responseMessage.value = "NUMERIQUE";
        colorTag.value = false;

        // Play the audio file for 'false'
        await audioPlayer.play(AssetSource('audio/invalide.wav'));
      } else {
        responseMessage.value = "NUMÉRIQUE";
        colorTag.value = true;

        // Play the audio file for 'true'
        await audioPlayer.play(AssetSource('audio/valide.wav'));
      }
    }

    await getTicketInfoByCourse(
      courseId: courseId,
      missionDetailId: missionDetailId,
    ); // Update
  } else {
    Fluttertoast.showToast(msg: "Ticket invalide!");
  }
} else {
  responseMessage.value =
      "Erreur du serveur: ${response.statusCode}. Réessayez.";
}

  } catch (e) {
    responseMessage.value = "Erreur: $e";
  } finally {
    isLoading(false);
  }
}


  /// Récupérer les informations des tickets
  Future<void> getTicketInfoByCourse({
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

    try {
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

          ticketsImprimesValides.value =
              int.parse(valueData['nbTicketImpValides']);
          ticketsNumeriquesValides.value =
              int.parse(valueData['nbTicketNumValides']);
          nbTicketImpControles.value =
              int.parse(valueData['nbTicketImpControles']);
          nbTicketNumControles.value =
              int.parse(valueData['nbTicketNumControles']);
          nbTicketImpFraude.value = int.parse(valueData['nbTicketImpFraude']);
          nbTicketNumFraude.value = int.parse(valueData['nbTicketNumFraude']);

          // responseMessage.value = "";
        } else {
          // responseMessage.value = "Aucune donnée trouvée pour cette mission.";
        }
      } else {
        responseMessage.value =
            "Erreur du serveur: ${response.statusCode}. Réessayez.";
      }
    } catch (e) {
      responseMessage.value = "Erreur: $e";
    }
  }


}
