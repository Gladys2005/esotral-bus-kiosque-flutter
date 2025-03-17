import 'dart:developer';

import 'package:esotralticket/controllers/dash_kiosque_controller.dart';
import 'package:esotralticket/controllers/puce_manage_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class TagScreen extends StatefulWidget {
  const TagScreen({super.key});

  @override
  State<TagScreen> createState() => _TagScreenState();
}

class _TagScreenState extends State<TagScreen> {
  final PuceManageController controller = Get.find<PuceManageController>();
  final DashKiosqueController dashController = Get.find<DashKiosqueController>();
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? qrController;
  final GetStorage storage = GetStorage();
  bool _isRunning = true;

  @override
  void initState() {
    super.initState();
    _startNFCStream();
  }

@override
void dispose() {
  qrController?.dispose();
  _isRunning = false;
  controller.tagId.value = ""; // Réinitialisation du Tag ID
super.dispose();
}


  /// 📷 Gestion du scanner QR
  void onQRViewCreated(QRViewController myController) {
    qrController = myController;
    controller.onQRViewCreated(myController);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gérer la puce d'un Client"),
        centerTitle: true,
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "TAG ID Puce :",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey),
              ),
              child: Center(
                child: Obx(() {
                  if(controller.tagId.value.isNotEmpty && controller.tagId.value != "0"){
                    if(!controller.tagId.value.contains(" ")){
                      return Text(dashController.formatStringWithSpaces(controller.tagId.value, 2), style: const TextStyle(fontSize: 16, color: Colors.black87));
                    } else {
                      return Text(controller.tagId.value, style: const TextStyle(fontSize: 16, color: Colors.black87));
                    }
                  } else if(controller.tagStatus.value == 1){
                    return Text("Puce deja utilise", style: const TextStyle(fontSize: 16, color: Colors.black87));
                  } else if(controller.tagStatus.value == 2){
                    return Text("Tag non pris en compte", style: const TextStyle(fontSize: 16, color: Colors.black87));
                  }

                  return Text("Tag non pris en compte");
                }
                
                
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: QRView(
                  key: qrKey,
                  onQRViewCreated: onQRViewCreated,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: controller.tagId.value.isNotEmpty || controller.tagId.value != "0"?_savePuce:null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Coloors.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text("Terminer", style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  void _savePuce() {
    final client = controller.client.value;
    final tagId = controller.tagId.value;
    
    if (client != null && tagId.isNotEmpty) {
      controller.savePuce(
        tagId: tagId.contains(" ")?tagId: dashController.formatStringWithSpaces(controller.tagId.value, 2),
        phone: client.numeroPhone!,
        nom: client.nom!,
        prenoms: client.prenoms!,
        numeroCarteEtudiant: client.numeroCarteEtudiant!,
        anneeAcademique: client.anneeAcademique!,
        dateExpiration: client.dateExpiration!,
        agentId: storage.read("bt_user_id") ?? "",
        missionKiosqueDetailId: dashController.firstMissionData.value?.id ?? "",
      ).then((value){
        Get.back();
      });
    } else {
      Fluttertoast.showToast(msg: "Aucun client sélectionné ou tag NFC invalide !");
    }
  }



  void _startNFCStream() async {
    _isRunning = true; // ✅ Active la boucle de scan

    try {
      var availability = await FlutterNfcKit.nfcAvailability;
      if (availability != NFCAvailability.available) {
        Fluttertoast.showToast(msg: "NFC non disponible sur cet appareil");
        return;
      }

      while (_isRunning) {
        await Future.delayed(Duration.zero);

        try {
          var tag =
              await FlutterNfcKit.poll(timeout: const Duration(seconds: 5));

          if (!_isRunning) return;

          controller.getPuceByTagId(tagId: dashController.formatStringWithSpaces(tag.id, 2)).then((value){
            if(value == true){
              controller.tagId.value = "0";
              return;
            }
          });


          if (controller.tagId.value == tag.id) {
            Fluttertoast.showToast(msg: "Puce déjà scannée !");
            await Future.delayed(const Duration(seconds: 1));
            continue;
          }

          controller.tagId.value = tag.id;
          String formattedTagId = dashController.formatStringWithSpaces(tag.id, 2);
          controller.tagId.value = formattedTagId;
          // controller.checkUserDetails(formattedTagId).then((value){
            
          // // });


          await Future.delayed(
              const Duration(milliseconds: 500)); // 🔄 Pause rapide
        } catch (e) {
          if (!_isRunning) return; // 🛑 Stop immédiat si on quitte la page
          log("Erreur NFC : $e");
        } 
      }
    } catch (e) {
      log("Erreur générale NFC : $e");
    }
  }

}
