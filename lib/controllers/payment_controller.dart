import 'dart:convert';
import 'dart:developer';

import 'package:esotralticket/models/client.dart';
import 'package:esotralticket/models/reclamation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../helpers/urls.dart';
import '../models/payment.dart';

class PaymentController extends GetxController {
  var payments = <Payment>[].obs;
  var isLoading = false.obs;
  var storage = GetStorage();
  var requestStatus = "".obs;
  var client = Rxn<Client>();
  var reclamations = <Reclamation>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchPayments(clientId: storage.read('id'));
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
        Fluttertoast.showToast(msg: 'Erreur serveur : ${response.statusCode}');
      }
    } catch (e) {
      requestStatus.value = 'Erreur : $e';
      Fluttertoast.showToast(msg: 'Erreur : $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> getUserInfoByPhone({required String numeroPhone}) async {
    client.value = null;
    await _makeHttpRequest(
      uri: Uri.parse(Urls.getuserinfobyphone).replace(
        queryParameters: {"numero_phone": numeroPhone},
      ),
      onSuccess: (data) {
        if (data['Data'] is List && data['Data'].isNotEmpty && data['Data'][0]['id'] != null) {
          client.value = Client.fromJson(data['Data'][0]);
          Fluttertoast.showToast(msg: 'Client récupéré avec succès.');
        } else {
          Fluttertoast.showToast(msg: 'Aucune donnée valide pour le numéro de téléphone.');
        }
        log(requestStatus.value);
      },
    );
  }

  Future<void> fetchPayments({required String clientId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(
        '${Urls.paymentNV}?client_id=$clientId&course_id=&agent_id=&mission_kiosque_detail_id=',
      ),
      onSuccess: (data) {
        if (data.containsKey('Data') && data['Data'] is List) {
          final List<dynamic> paymentsData = data['Data'];
          payments.value = paymentsData.map((json) => Payment.fromJson(json)).toList();
        } else {
          Fluttertoast.showToast(msg: 'Format de données inattendu : vérifiez la structure JSON');
        }
      },
    );
  }

  Future<void> fetchReclamations({required String clientId}) async {
    await _makeHttpRequest(
      uri: Uri.parse(
        '${Urls.reclamations}?client_id=$clientId&course_id=&agent_id=&mission_kiosque_detail_id=',
      ),
      onSuccess: (data) {
        if (data.containsKey('Data') && data['Data'] is List) {
          final List<dynamic> paymentsData = data['Data'];
          payments.value = paymentsData.map((json) => Payment.fromJson(json)).toList();
        } else {
          Fluttertoast.showToast(msg: 'Format de données inattendu : vérifiez la structure JSON');
        }
      },
    );
  }

  Future<void> sendSos({
    required String identifier,
    required String amount,
    required String numeroTelephone,
  }) async {
    await _makeHttpRequest(
      uri: Uri.parse(
        '${Urls.sosRequest}?identifier=$identifier&montant=$amount&numero_phone=$numeroTelephone',
      ),
      onSuccess: (data) {
        if (data.containsKey('StatusCode') && data.containsKey('StatusMessage')) {
          final int statusCode = data['StatusCode'];
          final String statusMessage = data['StatusMessage'];

          if (statusCode == 200) {
            Fluttertoast.showToast(msg: "SOS envoyé avec succès.");
          } else {
            Fluttertoast.showToast(msg: statusMessage, backgroundColor: Colors.red);
          }
        } else {
          Fluttertoast.showToast(msg: 'Format de données inattendu : vérifiez la structure JSON');
        }
      },
    );
  }
}
