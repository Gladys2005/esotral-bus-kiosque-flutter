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

/// Écran de contrôle des tickets via QR Code et NFC
class CheckScreen extends StatefulWidget {
  const CheckScreen({super.key});

  @override
  State<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<CheckScreen> {
  // ==================== PROPRIÉTÉS ====================
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  final ControlController _controlController = Get.find<ControlController>();
  final GetStorage _storage = GetStorage();

  QRViewController? _qrController;
  StreamSubscription<NFCTag>? _nfcStreamSubscription;

  // Sets pour éviter les scans en double
  final Set<String> _scannedQrCodes = {};
  final Set<String> _scannedNfcTags = {};

  // État de scanning
  bool _isProcessing = false;
  Timer? _debounceTimer;

  // ==================== CONSTANTES ====================
  static const String _qrPrefix = "http://85.31.239.158:9090/qr_code/";
  static const Duration _debounceDuration = Duration(milliseconds: 500);
  static const Duration _nfcPollTimeout = Duration(seconds: 10);
  static const Duration _nfcCooldown = Duration(seconds: 1);

  // ==================== LIFECYCLE ====================
  @override
  void initState() {
    super.initState();
    _initializeScreen();
  }

  @override
  void dispose() {
    _cleanupResources();
    super.dispose();
  }

  /// Initialisation de l'écran
  Future<void> _initializeScreen() async {
    await _loadTicketInfo();
    await _initializeNFC();
  }

  /// Nettoyage des ressources
  void _cleanupResources() {
    _qrController?.dispose();
    _nfcStreamSubscription?.cancel();
    _debounceTimer?.cancel();
  }

  /// Chargement des informations de tickets
  Future<void> _loadTicketInfo() async {
    final courseId = _controlController.course.value?.id ?? '';
    final missionDetailId = _controlController.firstMissionData.value?.id ?? '';

    if (courseId.isNotEmpty && missionDetailId.isNotEmpty) {
      await _controlController.getTicketInfoByCourse(
        courseId: courseId,
        missionDetailId: missionDetailId,
      );
    }
  }

  // ==================== BUILD ====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            flex: 1,
            child: _buildValidationMessage(),
          ),
          Expanded(
            flex: 4,
            child: _buildQRScanner(context),
          ),
          Expanded(
            flex: 4,
            child: _buildBottomPanel(),
          ),
        ],
      ),
    );
  }

  /// AppBar personnalisé
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Contrôle de Tickets'),
      backgroundColor: Coloors.primaryColor,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 2,
    );
  }

  /// Message de validation avec bouton de signalement
  Widget _buildValidationMessage() {
    return Obx(() {
      return Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(8.0),
        child: _controlController.badColor.value
            ? ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Coloors.primaryColor,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () => Get.to(() =>   () => TakePhotoScreen(
            typeTicket: _controlController.toolScanned.value == 1
                ? 'imprimé'
                : 'numérique',
            codeQr: _scannedQrCodes.last ?? '',
            tagId: _scannedNfcTags.last ?? '',
          ),),
          icon: const Icon(Icons.warning, color: Colors.white),
          label: const Text(
            "Signaler fraude",
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        )
            : const SizedBox.shrink(),
      );
    });
  }

  /// Scanner QR Code
  Widget _buildQRScanner(BuildContext context) {
    return QRView(
      key: qrKey,
      onQRViewCreated: _onQRViewCreated,
      overlay: QrScannerOverlayShape(
        borderColor: Coloors.primaryColor,
        borderRadius: 12,
        borderLength: 24,
        borderWidth: 8,
        cutOutSize: MediaQuery.of(context).size.width * 0.8,
      ),
    );
  }

  /// Panneau inférieur avec résultats et compteurs
  Widget _buildBottomPanel() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 8.0,
            offset: const Offset(0, -2),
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
    );
  }

  /// Section des résultats de scan
  Widget _buildResultSection() {
    return Obx(() {
      final isBad = _controlController.badColor.value;
      final message = _controlController.responseMessage.value;

      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isBad ? Icons.cancel : Icons.check_circle,
                color: isBad ? Colors.red : Colors.green,
                size: 24,
              ),
              const SizedBox(width: 8),
              const Text(
                'Résultat du scan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isBad ? Colors.red : Colors.green,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    });
  }

  /// Compteurs de tickets
  Widget _buildCounters() {
    return Obx(() {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildCounter(
                'Tickets Imp.\nControlés',
                _controlController.nbTicketImpControles.value,
              ),
              _buildCounter(
                'Tickets Num.\nControlés',
                _controlController.nbTicketNumControles.value,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildCounter(
                'Fraudes Imp.',
                _controlController.nbTicketImpFraude.value,
                color: Colors.red,
                icon: Icons.warning_amber,
              ),
              _buildCounter(
                'Fraudes Num.',
                _controlController.nbTicketNumFraude.value,
                color: Colors.red,
                icon: Icons.warning_amber,
              ),
            ],
          ),
        ],
      );
    });
  }

  /// Widget de compteur individuel
  Widget _buildCounter(
      String label,
      int count, {
        Color color = Colors.blueAccent,
        IconData? icon,
      }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.black54,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 4),
            ],
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==================== QR CODE HANDLING ====================

  /// Callback lors de la création de la vue QR
  void _onQRViewCreated(QRViewController controller) {
    _qrController = controller;
    _qrController?.scannedDataStream.listen(_handleQRScan);
  }

  /// Gestion du scan QR Code avec debounce
  Future<void> _handleQRScan(Barcode scanData) async {
    if (_isProcessing) return;

    final qrCode = _cleanQRCode(scanData.code);
    if (qrCode == null || !_validateQRCode(qrCode)) return;

    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      _processQRCode(qrCode);
    });
  }

  /// Nettoyage du code QR
  String? _cleanQRCode(String? code) {
    if (code == null || code.isEmpty) return null;
    return code.replaceAll(_qrPrefix, '').trim();
  }

  /// Validation du code QR
  bool _validateQRCode(String qrCode) {
    if (_scannedQrCodes.contains(qrCode)) {
      _showToast("QR code déjà scanné");
      return false;
    }
    return true;
  }

  /// Traitement du code QR
  Future<void> _processQRCode(String qrCode) async {
    if (_isProcessing) return;

    _isProcessing = true;
    _scannedQrCodes.add(qrCode);
    _controlController.isLoading.value = true;
    _controlController.toolScanned.value = 1;

    try {
      final tagId = await _controlController.getTagId(numeroPuce: qrCode);

      if (tagId != "0") {
        await _processNumericTicket(tagId);
      } else {
        await _processPrintedTicket(qrCode);
      }

      await _loadTicketInfo();
    } catch (e) {
      _handleError("Erreur lors de la validation du QR", e);
    } finally {
      _controlController.isLoading.value = false;
      _isProcessing = false;
    }
  }

  // ==================== NFC HANDLING ====================

  /// Initialisation du NFC
  Future<void> _initializeNFC() async {
    try {
      final availability = await FlutterNfcKit.nfcAvailability;

      if (availability != NFCAvailability.available) {
        _showToast("NFC non disponible sur cet appareil");
        return;
      }

      _startNFCPolling();
    } catch (e) {
      log("Erreur d'initialisation NFC : $e");
    }
  }

  /// Démarrage du polling NFC
  void _startNFCPolling() async {
    bool isPaused = false;

    while (mounted) {
      if (isPaused || _isProcessing) {
        await Future.delayed(_nfcCooldown);
        continue;
      }

      try {
        final tag = await FlutterNfcKit.poll(
          timeout: _nfcPollTimeout,
          iosMultipleTagMessage: "Plusieurs tags détectés. Veuillez en scanner un seul.",
          iosAlertMessage: "Approchez votre carte NFC",
        );

        if (_validateNFCTag(tag.id)) {
          await _processNFCTag(tag.id);
          isPaused = true;
          await Future.delayed(_nfcCooldown);
          isPaused = false;
        }
      } catch (e) {
        // Timeout normal ou erreur de polling
        if (!e.toString().contains('timeout')) {
          log("Erreur NFC : $e");
        }
        await Future.delayed(_nfcCooldown);
      }
    }
  }

  /// Validation du tag NFC
  bool _validateNFCTag(String tagId) {
    if (tagId.isEmpty) return false;
    /*
    if (_scannedNfcTags.contains(tagId)) {
      _showToast("Tag NFC déjà scanné");
      return false;
    }
    */
    return true;
  }

  /// Traitement du tag NFC
  Future<void> _processNFCTag(String tagId) async {
    if (_isProcessing) return;

    _isProcessing = true;
    _scannedNfcTags.add(tagId);
    _showToast("Tag NFC détecté");

    _controlController.isLoading.value = true;
    _controlController.toolScanned.value = 2;

    try {
      await _processNumericTicket(tagId);
      await _loadTicketInfo();
    } catch (e) {
      _handleError("Erreur lors de la validation NFC", e);
    } finally {
      _controlController.isLoading.value = false;
      _isProcessing = false;
    }
  }

  // ==================== TICKET PROCESSING ====================

  /// Traitement d'un ticket numérique
  Future<void> _processNumericTicket(String tagId) async {
    await _controlController.getControlTicketNum(
      tagId: tagId,
      courseId: _controlController.course.value?.id ?? '',
      agentId: _storage.read('controller_id') ?? '',
    );
  }

  /// Traitement d'un ticket imprimé
  Future<void> _processPrintedTicket(String qrCode) async {
    await _controlController.getControlTicketImp(
      codeQr: qrCode,
      courseId: _controlController.course.value?.id ?? '',
      agentId: _storage.read('controller_id') ?? '',
    );
  }

  // ==================== HELPER METHODS ====================

  /// Affichage d'un toast
  void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  /// Gestion des erreurs
  void _handleError(String context, dynamic error) {
    log("$context : $error");
    _controlController.responseMessage.value = "$context : ${error.toString()}";
    _controlController.badColor.value = true;
  }
}