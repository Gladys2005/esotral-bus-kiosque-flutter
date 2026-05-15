import 'dart:developer';

import 'package:camera/camera.dart';
import 'package:esotralticket/controllers/control_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/screens/controls/preview_fraude_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TakePhotoScreen extends StatefulWidget {
  // Ajout des paramètres
  final String typeTicket;
  final String codeQr;
  final String tagId;

  const TakePhotoScreen({
    super.key,
    required this.typeTicket,
    required this.codeQr,
    required this.tagId,
  });

  @override
  State<TakePhotoScreen> createState() => _TakePhotoScreenState();
}

class _TakePhotoScreenState extends State<TakePhotoScreen> {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  XFile? _capturedImage;
  final ControlController controlController = Get.find<ControlController>();


  @override
  void initState() {
    super.initState();
    _initializeCamera();
    controlController.setFraudeur(widget.codeQr, widget.tagId);
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final backCamera = cameras.firstWhere((camera) => camera.lensDirection == CameraLensDirection.back);

      _cameraController = CameraController(
        backCamera,
        ResolutionPreset.medium,
      );

      await _cameraController?.initialize();
      setState(() {
        _isCameraInitialized = true;
      });
    } catch (e) {
      debugPrint("Error initializing camera: $e");
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Signaler une fraude"),
        centerTitle: true,
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: (widget.typeTicket == 1)? _signImp() : _signNum()
    );
  }
  Widget _signImp(){
    return Column(
      children: [
        const Text(
          "Fraude de ticket imprimé (1/2)",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Text(
          "Prenez une photo de la pièce d'identité",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _isCameraInitialized
                ? CameraPreview(_cameraController!)
                : const Center(child: CircularProgressIndicator()),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Coloors.primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
          onPressed: () async {
            if (_cameraController != null && _cameraController!.value.isInitialized) {
              final image = await _cameraController!.takePicture();
              setState(() {
                _capturedImage = image;
              });
              log("Image captured: ${image.path}");
              Get.to(() => PreviewFraudScreen(imagePath: image.path));
            }
          },
          child: const Text("PRENDRE LA PHOTO"),
        ),
      ],
    );
  }

  Widget _signNum(){
    final leClient = controlController.fraudeClient.value;
    final isEtudiant = (leClient?.numeroCarteEtudiant ?? "") != "";
    return Column(
      children: [
        const Text(
          "Fraude de ticket numérique",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          "TAG ID : ${leClient?.tagId ?? 'inconnu'}",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(
          "N°Client: ${leClient?.numeroPhone ?? 'inconnu'}",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(
          "${leClient?.nom ?? '_'}${leClient?.prenoms ?? '_'}",
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        if (isEtudiant)
          Text(
            "N°Carte Etudiant/Id UE : ${leClient?.numeroCarteEtudiant ?? '_'}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        if (isEtudiant)
          Text(
            "Année Académique : ${leClient?.anneeAcademique ?? '_'}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        if (isEtudiant)
          Text(
            "Date Expiration : ${leClient?.dateExpiration ?? '_'}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),


        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Coloors.primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
          onPressed: () async {
            if (_cameraController != null && _cameraController!.value.isInitialized) {
              final image = await _cameraController!.takePicture();
              setState(() {
                _capturedImage = image;
              });
              log("Image captured: ${image.path}");
              Get.to(() => PreviewFraudScreen(imagePath: image.path));
            }
          },
          child: const Text("PRENDRE LA PHOTO"),
        ),
      ],
    );
  }

}
