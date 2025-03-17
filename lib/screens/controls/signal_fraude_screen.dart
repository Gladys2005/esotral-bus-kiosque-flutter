import 'dart:developer';

import 'package:camera/camera.dart';
import 'package:esotralticket/controllers/control_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/screens/controls/preview_fraude_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TakePhotoScreen extends StatefulWidget {
  const TakePhotoScreen({super.key});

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
      body: Column(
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
      ),
    );
  }
}
