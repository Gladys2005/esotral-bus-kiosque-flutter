import 'dart:async';
import 'dart:developer';

import 'package:esotralticket/controllers/control_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/screens/controls/signal_fraude_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class CheckScreen extends StatefulWidget {
  const CheckScreen({super.key});

  @override
  State<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<CheckScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  final ControlController controlController = Get.find<ControlController>();
  final GetStorage storage = GetStorage();

  QRViewController? qrController;
  late StreamSubscription _nfcStreamSubscription;

  String validationMessage = 'Aucun ticket scanné';
  Color validationMessageColor = Colors.black;
  final Set<String> scannedQrCodes = {}; // Stocker les QR codes scannés
  final Set<String> scannedTagIds = {}; // Stocker les tags NFC scannés

  @override
  void initState() {
    super.initState();
    controlController.getTicketInfoByCourse(
      courseId: controlController.course.value?.id ?? '',
      missionDetailId: controlController.firstMissionData.value?.id ?? '',
    );
    _startNFCStream();
  }

  @override
  void dispose() {
    qrController?.dispose();
    _nfcStreamSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contrôle de Tickets'),
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: const [],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 1,
            child: _buildValidationMessage(),
          ),
          Expanded(
            flex: 5,
            child: QRView(
              key: qrKey,
              onQRViewCreated: _onQRViewCreated,
              overlay: QrScannerOverlayShape(
                borderColor: Colors.blueAccent,
                borderRadius: 12,
                borderLength: 24,
                borderWidth: 8,
                cutOutSize: MediaQuery.of(context).size.width * 0.8,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade400,
                    blurRadius: 8.0,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildResultSection(),
                  const Divider(height: 20, thickness: 1),
                  _buildCounters(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidationMessage() {
    return Obx(() {
      return Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            controlController.badColor.value
                ? ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Coloors.primaryColor),
                    onPressed: () => Get.to(const TakePhotoScreen()),
                    child: const Text(
                      "Signaler fraude",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ))
                : Container()
          ],
        ),
      );
    });
  }

  Widget _buildResultSection() {
    return Obx(() {
      return Column(
        children: [
          const Text(
            'Résultat du scan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            controlController.responseMessage.value,
            style: TextStyle(
              fontSize: 22,
              color: controlController.badColor.value == true
                  ? Colors.red
                  : Colors.green,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildCounters() {
    return Obx(() {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCounter('Tickets Imp. Controlés',
                    controlController.nbTicketImpControles.value),
                _buildCounter('Tickets Num. Controlés',
                    controlController.nbTicketNumControles.value),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildCounter(
                    'Fraudes Imp.', controlController.nbTicketImpFraude.value,
                    color: Colors.red),
                _buildCounter(
                    'Fraudes Num.', controlController.nbTicketNumFraude.value,
                    color: Colors.red),
              ],
            ),
          ],
        );
      }
    );
  }

  Widget _buildCounter(String label, int count,
      {Color color = Colors.blueAccent}) {
    return Column(
      children: [
        Text(
          "$label:",
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black54,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  void _onQRViewCreated(QRViewController qrController) {
    this.qrController = qrController;

    qrController.scannedDataStream.listen((scanData) async {
      final qrCode = scanData.code;

      if (qrCode == null || scannedQrCodes.contains(qrCode)) {
        Fluttertoast.showToast(msg: "QR code déjà scanné ou invalide.");
        return;
      }

      scannedQrCodes.add(qrCode);
      controlController.isLoading.value = true;

      try {
        controlController.toolScanned.value = 1;
        var tagId = await controlController.getTagId(numeroPuce: qrCode);

        if (tagId != "0") {
          await controlController.getControlTicketNum(
            tagId: tagId,
            courseId: controlController.course.value?.id ?? '',
            agentId: storage.read('controller_id') ?? '',
          );
        } else {
          await controlController.getControlTicketImp(
            codeQr: qrCode,
            courseId: controlController.course.value?.id ?? '',
            agentId: storage.read('controller_id') ?? '',
          );
        }

        await controlController.getTicketInfoByCourse(
          courseId: controlController.course.value?.id ?? '',
          missionDetailId: controlController.firstMissionData.value?.id ?? '',
        );
      } catch (e) {
        controlController.responseMessage.value =
            "Erreur lors de la validation : $e";
      } finally {
        controlController.isLoading.value = false;
      }
    });
  }

  // Méthode pour gérer les tags NFC scannés
  void _startNFCStream() async {
    bool isPaused = false;
    bool isRunning = true;

    try {
      var availability = await FlutterNfcKit.nfcAvailability;
      if (availability != NFCAvailability.available) {
        Fluttertoast.showToast(msg: "NFC non disponible sur cet appareil");
        return;
      }

      while (isRunning) {
        if (isPaused) {
          await Future.delayed(const Duration(seconds: 1));
          continue;
        }

        var tag = await FlutterNfcKit.poll(
          timeout: const Duration(seconds: 10),
          iosMultipleTagMessage:
              "Plusieurs tags détectés. Veuillez en scanner un seul.",
          iosAlertMessage: "Veuillez scanner un tag NFC.",
        );

        // if (scannedTagIds.contains(tag.id)) {
        //   Fluttertoast.showToast(msg: "Tag NFC déjà scanné.");
        //   continue;
        // }

        scannedTagIds.add(tag.id);
        Fluttertoast.showToast(msg: "Tag NFC détecté : ${tag.id}");

        controlController.isLoading.value = true;
        controlController.toolScanned.value = 2;
        await controlController.getControlTicketNum(
          tagId: tag.id,
          courseId: controlController.course.value?.id ?? '',
          agentId: storage.read('controller_id') ?? '',
        );

        isPaused = true;
        await Future.delayed(const Duration(seconds: 1));
        isPaused = false;
      }
    } catch (e) {
      log("Erreur NFC : $e");
      // Fluttertoast.showToast(msg: "Erreur NFC : $e");
    }
  }
}
