import 'dart:developer';

import 'package:esotralticket/controllers/control_controller.dart';
import 'package:esotralticket/controllers/payment_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/models/mission_controleur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class MissionControleurPage extends StatefulWidget {
  const MissionControleurPage({super.key});
  static const routeNamed = "/mission-controleur";

  @override
  State<MissionControleurPage> createState() => _MissionControleurPageState();
}

class _MissionControleurPageState extends State<MissionControleurPage> {
  final PaymentController paymentController = Get.put(PaymentController());
  final ControlController controlController = Get.put(ControlController());
  final storage = GetStorage();
  final TextEditingController phoneController = TextEditingController();

  MissionControleur? mission;
  bool _isRunningNFC = false;
  String tagId = "";

  @override
  void initState() {
    super.initState();
    mission = Get.arguments as MissionControleur?;
    _startNFCStream();
  }

  @override
  void dispose() {
    _isRunningNFC = false;
    phoneController.dispose();
    super.dispose();
  }

  Future<void> _startNFCStream() async {
    _isRunningNFC = true;

    try {
      var availability = await FlutterNfcKit.nfcAvailability;
      if (availability != NFCAvailability.available) {
        Fluttertoast.showToast(msg: "NFC non disponible sur cet appareil");
        return;
      }

      while (_isRunningNFC) {
        await Future.delayed(Duration.zero);

        try {
          var tag = await FlutterNfcKit.poll(
            timeout: const Duration(seconds: 5),
          );

          if (!_isRunningNFC) return;

          tagId = tag.id;
          Fluttertoast.showToast(msg: "Tag NFC détecté : ${tag.id}");

          // Récupérer les infos du client via la puce
          await _getClientByTag(tag.id);

          await Future.delayed(const Duration(milliseconds: 500));
        } catch (e) {
          if (!_isRunningNFC) return;
          log("Erreur NFC : $e");
        }
      }
    } catch (e) {
      log("Erreur générale NFC : $e");
    }
  }

  Future<void> _getClientByTag(String tagId) async {
    // Utiliser ControlController pour vérifier le ticket NFC
    // Note: En attendant l'API, utiliser des données mockées
    Fluttertoast.showToast(msg: "Vérification du client via NFC...");

    // TODO: Implémenter l'appel API réel avec ControlController
    // controlController.getControlTicketNum(tagId: tagId, courseId: mission?.id ?? '', agentId: storage.read('user_id') ?? '');
  }

  Future<void> _verifyClientByPhone() async {
    final phone = phoneController.text.trim();
    if (phone.isEmpty || phone.length < 5) {
      Get.snackbar(
        'Erreur',
        'Veuillez entrer un numéro de téléphone valide.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    await paymentController.getUserInfoByPhone(numeroPhone: phone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Coloors.backgroundColor,
        title: const Text("Contrôle de Mission"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMissionInfo(),
            const SizedBox(height: 24),
            _buildVerificationSection(),
            const SizedBox(height: 24),
            _buildClientResult(),
          ],
        ),
      ),
    );
  }

  Widget _buildMissionInfo() {
    if (mission == null) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Informations de la mission",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Coloors.primaryColor,
              ),
            ),
            const Divider(thickness: 1, height: 24),
            _buildInfoRow("Conducteur", mission!.nomConducteur ?? 'N/A'),
            _buildInfoRow("Ligne", mission!.ligne ?? 'N/A'),
            _buildInfoRow("Bus", mission!.busImmatriculation ?? 'N/A'),
            _buildInfoRow("Date", mission!.date ?? 'N/A'),
            _buildInfoRow(
              "Horaires",
              "${mission!.heureDepart ?? '--:--'} - ${mission!.heureArrivee ?? '--:--'}",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationSection() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Vérification du client",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Coloors.primaryColor,
              ),
            ),
            const Divider(thickness: 1, height: 24),

            // NFC Scan Indicator
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue),
              ),
              child: Row(
                children: [
                  const Icon(Icons.nfc, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Scan NFC actif",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        Text(
                          "Approchez la puce du client",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (tagId.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        "Détecté",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Divider
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    "OU",
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),

            const SizedBox(height: 16),

            // Phone Input
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: "Numéro de téléphone",
                hintText: "Entrez le numéro de téléphone",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                prefixIcon: const Icon(Icons.phone),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _verifyClientByPhone,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Coloors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "Vérifier par téléphone",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientResult() {
    return Obx(() {
      if (paymentController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (paymentController.client.value == null) {
        return const SizedBox.shrink();
      }

      final client = paymentController.client.value!;
      return Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Informations du client",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Coloors.primaryColor,
                ),
              ),
              const Divider(thickness: 1, height: 24),
              _buildInfoRow("Nom complet", "${client.nom} ${client.prenoms}"),
              _buildInfoRow("Téléphone", client.numeroPhone ?? 'N/A'),
              if (client.numeroCarteEtudiant != null &&
                  client.numeroCarteEtudiant!.isNotEmpty)
                _buildInfoRow("N° Carte", client.numeroCarteEtudiant!),
              _buildInfoRow("Tag ID", client.tagId ?? 'N/A'),
              _buildInfoRow("N° Puce", client.numeroPuce ?? 'N/A'),
              _buildInfoRow(
                "Statut",
                client.status == "1" ? "Actif" : "Inactif",
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.snackbar(
                          "Succès",
                          "Ticket validé avec succès",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.green,
                          colorText: Colors.white,
                        );
                        phoneController.clear();
                        paymentController.client.value = null;
                      },
                      icon: const Icon(Icons.check_circle),
                      label: const Text("Valider"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.snackbar(
                          "Refusé",
                          "Accès refusé",
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.red,
                          colorText: Colors.white,
                        );
                        phoneController.clear();
                        paymentController.client.value = null;
                      },
                      icon: const Icon(Icons.cancel),
                      label: const Text("Refuser"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}
