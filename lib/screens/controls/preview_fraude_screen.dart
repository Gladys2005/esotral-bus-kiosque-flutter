import 'dart:io';
import 'package:esotralticket/controllers/control_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/models/typeLigne.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';



class PreviewFraudScreen extends StatelessWidget {
  final String imagePath;

  PreviewFraudScreen({super.key, required this.imagePath});
  final ControlController controller = Get.find<ControlController>();  

  TypeLigne? myLine() {
    if (controller.availableLignes.isEmpty || 
        controller.firstMissionData.value == null || 
        controller.firstMissionData.value!.idLigne == null) {
      return null;
    }
    return controller.availableLignes.firstWhere(
      (element) => element.id == controller.firstMissionData.value!.idLigne,
    );
  }

  String amountLine(TypeLigne? line) {
    if (line == null) return "0";
    return (int.parse(line.tarifCourse) * int.parse(line.tauxAmende)).toString();
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldLeave = await _showExitConfirmation(context);
        return shouldLeave ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Signaler une fraude"),
          centerTitle: true,
          backgroundColor: Coloors.primaryColor,
        foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Fraude de ticket imprimé (2/2)",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Text(
                "Photo de pièce d'identité du passager",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.file(File(imagePath), fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Contravention Sotral\nPour puce non identifiée",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildDetailRow("Heure",  _setCurrentTime()),
              _buildDetailRow("Course", controller.course.value!.numeroCourse!),
              _buildDetailRow("Ligne", "${controller.course.value!.pointDep} - ${controller.course.value!.pointArr}"),
              _buildDetailRow("Montant à payer", "${amountLine(myLine()!)} FCFA"),
              const Divider(height: 30, color: Colors.grey),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Coloors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                onPressed: () => _confirmFraud(context),
                child: const Text("SIGNALER LA FRAUDE"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.black54)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _confirmFraud(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text("Confirmation"),
        content: const Text("Le passager veut-il payer en même temps ?"),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Ferme la boîte de dialogue
              Get.snackbar("Fraude signalée", "Signalement enregistré avec succès.");
            },
            child: const Text("NON"),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // Ferme la boîte de dialogue
              _selectPaymentMode(context);
            },
            child: const Text("OUI"),
          ),
        ],
      ),
    );
  }

  String _setCurrentTime() {
    final now = DateTime.now();
    return "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
  }

  void _selectPaymentMode(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text("Mode de Paiement"),
        content: const Text("Choisissez le mode de paiement :"),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Ferme la boîte de dialogue
              Get.snackbar("Paiement effectué", "Paiement en espèces confirmé.");
            },
            child: const Text("Espèces"),
          ),
          TextButton(
            onPressed: () {
              Get.back(); // Ferme la boîte de dialogue
              Get.snackbar("Paiement effectué", "Paiement par carte confirmé.");
            },
            child: const Text("Carte"),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showExitConfirmation(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirmation"),
          content: const Text(
              "La fraude n'a pas été encore enregistrée. Appuyez encore sur SIGNALER LA FRAUDE."),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false), // Ne pas quitter
              child: const Text("NON"),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true), // Quitter
              child: const Text("OUI"),
            ),
          ],
        );
      },
    );
  }
}
