// ignore: file_names
import 'dart:async';
import 'dart:developer';

import 'package:esotralticket/controllers/dash_controller.dart';
import 'package:esotralticket/screens/action_screen.dart';
import 'package:esotralticket/screens/vente_screen.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:get/get.dart';

import '../controllers/validate_ticket_controller.dart';
import '../helpers/coloors.dart';

class QRScanScreen extends StatefulWidget {
  const QRScanScreen({super.key});

  @override
  _QRScanScreenState createState() => _QRScanScreenState();
}

class _QRScanScreenState extends State<QRScanScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  final ValidateTicketController validateController =
      Get.put(ValidateTicketController());
  final DashController controller = Get.find<DashController>();
  final StreamController<String> _qrStreamController =
      StreamController<String>();

  String? _lastScannedCode;
  String? _lastScannedTag;
  bool _isDialogOpen = false;


  bool _isRunning = true; // Contrôle pour arrêter la boucle NFC

  @override
  void initState() {
    super.initState();
    _startNFCValidation();
    validateController.getTicketInfoByCourse(
      courseId: controller.course.value!.id.toString(),
      missionDetailId: controller.course.value!.missionBusDetailId.toString(),
    );
  }

  @override
  void dispose() {
    _isRunning = false; // Arrêter la boucle NFC
    _qrStreamController
        .close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Validation de Tickets'),
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Get.off(() => ActionScreen());
          },
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 7,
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
            flex: 8,
            child: _buildBottomSection(context),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection(BuildContext context) {
    return Container(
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
          const Divider(height: 10, thickness: 1),
          _buildCounters(),
          controller.firstMissionData.value!.typeLigne != "2"? _buildVenteButton(): Container(),
        ],
      ),
    );
  }

  Widget _buildVenteButton() {
    return Obx(() {
      if (validateController.isLoading.value) {
        return const CircularProgressIndicator();
      }
      return ElevatedButton(
        onPressed: () {
          Get.off(() => const VenteScreen());
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Coloors.primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          'Vente de tickets',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    });
  }

  Widget _buildResultSection() {
    return Obx(() {
      return Column(
        children: [
          const SizedBox(height: 10),
          ((validateController.responseMessage??"") == "")
          ? Container()
          : Container(
                padding: EdgeInsetsGeometry.symmetric(vertical: 10.0, horizontal: 30.0),
                color: validateController.colorTag.value ? Colors.green.shade400 : Colors.red.shade400,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                  LayoutBuilder(
                    builder: (context, constrants){
                      return Container(
                        width: constrants.maxWidth * 0.9,
                        child: Text(
                            validateController.responseMessage.value,
                            style: TextStyle(
                              fontSize: 24,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          )
                      );
                    }
                  ),
                  LayoutBuilder(
                    builder: (context, constraints){
                      return SizedBox(
                        width: constraints.maxWidth * 0.4,
                        child: Center(
                          child: FaIcon(
                            validateController.colorTag.value
                                ? FontAwesomeIcons.check
                                : FontAwesomeIcons.xmark,
                            size: constraints.maxWidth * 0.4,
                            color: Colors.white,
                          )
                        ),
                      );
                    },
                  ),
                  ],
                )
            )
        ],
      );
    });
  }

  Widget _buildCounters() {
    return Obx(() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildCounter('Imprimés Validés',
              validateController.ticketsImprimesValides.value),
          _buildCounter('Numériques Validés',
              validateController.ticketsNumeriquesValides.value),
        ],
      );
    });
  }

  Widget _buildCounter(String label, int count) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black54,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 5),
        Text(
          count.toString(),
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
      ],
    );
  }

  void _onQRViewCreated_(QRViewController qrController) {
    qrController.scannedDataStream.listen((scanData) async {
      if (scanData.code == null) return;

      await qrController.pauseCamera(); // Stoppe le flux temporairement

      final thePrefix = "http://85.31.239.158:9090/qr_code/";
      final cleanedCode = scanData.code!.replaceAll(thePrefix, "");

      if (scanData.code == _lastScannedCode) {
        if (_isDialogOpen) {
          await qrController.resumeCamera(); // 🔄 Reprend si on ne traite pas
          return;
        }

        _isDialogOpen = true;
        bool rescan = await _askUserForRescan();
        _isDialogOpen = false;

        if (!rescan) {
          await qrController.resumeCamera();
          return;
        }
      }

      _lastScannedCode = scanData.code;
      _qrStreamController.add(scanData.code!);

      try {
        String tagId = await controller.getTagId(numeroPuce: scanData.code!);

        if (tagId != "0") {
          await validateController.validTicketNum(
            tagId: tagId,
            courseId: controller.course.value?.id.toString() ?? '',
            missionDetailId: controller.course.value?.missionBusDetailId.toString() ?? '',
          );
        } else {
          await _validateQRCode(scanData.code!);
        }
      } catch (e, stackTrace) {
        log("Erreur lors de la validation QR : $e", error: e, stackTrace: stackTrace);
      }

      await qrController.resumeCamera(); //  Reprend après traitement
    });
  }


  void _onQRViewCreated(QRViewController qrController) {
    print("_onQRView");
  qrController.scannedDataStream.listen((scanData) async {
    if (scanData.code == null) return;
    final thePrefix = "http://85.31.239.158:9090/qr_code/";
    scanData.code!.replaceAll(thePrefix, "");

    // Évite la répétition du dernier scan
    if (scanData.code == _lastScannedCode) {
      if (_isDialogOpen) return;

      _isDialogOpen = true;
      bool rescan = await _askUserForRescan();
      _isDialogOpen = false;

      if (!rescan) return;
    }

    _lastScannedCode = scanData.code;
    _qrStreamController.add(scanData.code!);

    try {
      String tagId = await controller.getTagId(numeroPuce: scanData.code!);

      // Vérification du tagId
      if (tagId != "0") {
        await validateController.validTicketNum(
          tagId: tagId,
          courseId: controller.course.value?.id.toString() ?? '',
          missionDetailId: controller.course.value?.missionBusDetailId.toString() ?? '',
        );
      } else {
        await _validateQRCode(scanData.code!);
      }
    } catch (e, stackTrace) {
      log("Erreur lors de la validation QR : $e", error: e, stackTrace: stackTrace);
    }
  });
}


  Future<void> _validateQRCode(String codeQR) async {
    validateController.isLoading.value = true;
    try {
      await validateController.validTicket(
        codeQR: codeQR,
        courseId: controller.course.value!.id.toString(),
        missionDetailId: controller.course.value!.missionBusDetailId.toString(),
      );
    } catch (e) {
      Fluttertoast.showToast(msg: "Erreur : $e", backgroundColor: Colors.red);
    } finally {
      validateController.isLoading.value = false;
      // Fluttertoast.showToast(msg: codeQR, backgroundColor: Colors.yellow, textColor: Colors.black);
    }
  }

  Future<void> _startNFCValidation() async {
    _isRunning = true;
    bool isPaused = false;

    try {
      var availability = await FlutterNfcKit.nfcAvailability;
      if (availability != NFCAvailability.available) {
        Fluttertoast.showToast(msg: "NFC non disponible sur cet appareil");
        return;
      }

      while (_isRunning) {
        if (isPaused) {
          await Future.delayed(const Duration(seconds: 1));
          continue;
        }

        try {
          var tag =
              await FlutterNfcKit.poll(timeout: const Duration(seconds: 5));
          if (!_isRunning) return;

          if (tag.id == _lastScannedTag) {
            bool rescan = await _askUserForRescan();
            if (!rescan) continue;
          }

          _lastScannedTag = tag.id;
          log("Tag détecté : ${tag.id}");

          await validateController.validTicketNum(
            tagId: tag.id,
            courseId: controller.course.value!.id.toString(),
            missionDetailId:
                controller.course.value!.missionBusDetailId.toString(),
          );

          isPaused = true;
          await Future.delayed(const Duration(seconds: 1));
          isPaused = false;
        } catch (e) {
          if (!_isRunning) return;
          log("Erreur inattendue : $e");
        }
      }
    } catch (e) {
      log("Erreur lors de la configuration NFC : $e");
    }
  }

  Future<bool> _askUserForRescan() async {
    return await showDialog<bool>(
          context: Get.context!,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text("Rescanner ?"),
            content: const Text(
                "Ce code/tag a déjà été scanné. Voulez-vous le scanner à nouveau ?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text("Non"),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text("Oui"),
              ),
            ],
          ),
        ) ??
        false;
  }
}
