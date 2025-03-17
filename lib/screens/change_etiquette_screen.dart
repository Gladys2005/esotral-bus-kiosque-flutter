import 'package:esotralticket/controllers/change_etiquette_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChangeEtiquetteScreen extends StatelessWidget {
  const ChangeEtiquetteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ChangeEtiquetteController controller =
        Get.put(ChangeEtiquetteController());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Coloors.backgroundColor,
        title: const Text("Changer l'étiquette de la douchette"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Nouvelle étiquette de la douchette",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Obx(() => TextField(
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    hintText: "Entrez le numéro de la douchette",
                    errorText: controller.errorMessage.value.isEmpty
                        ? null
                        : controller.errorMessage.value,
                  ),
                  onChanged: (value) {
                    controller.numDouchette.value = value;
                  },
                )),
            const SizedBox(height: 30),
            Obx(() => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Coloors.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: controller.isLoading.value
                        ? null
                        : () => _handleChangeEtiquette(controller),
                    child: controller.isLoading.value
                        ? const CircularProgressIndicator(
                            color: Coloors.backgroundColor,
                          )
                        : const Text(
                            "Enregistrer",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Coloors.backgroundColor,
                            ),
                          ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _handleChangeEtiquette(ChangeEtiquetteController controller) {
    if (controller.numDouchette.value.isEmpty) {
      controller.errorMessage.value =
          "Veuillez entrer un numéro d'étiquette valide.";
    } else {
      controller.getDouchette(
        numDouchette: controller.numDouchette.value
      );
    }
  }
}
