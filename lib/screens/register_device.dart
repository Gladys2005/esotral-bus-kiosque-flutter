import 'package:esotralticket/controllers/douchette_intro_controller.dart';
import 'package:esotralticket/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../helpers/coloors.dart';

class RegisterDevice extends StatelessWidget {
  RegisterDevice({super.key});

  final DouchetteIntroController controller = Get.put(DouchetteIntroController());
  final TextEditingController deviceLabelController = TextEditingController();
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enregistrer la Douchette'),
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Coloors.backgroundColor,
      ),
      body: Obx(
        () => Padding(
          padding: const EdgeInsets.all(25.0),
          child: controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Title
                    const Text(
                      "E-SOTRAL",
                      style: TextStyle(
                        fontSize: 30,
                        color: Coloors.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      "Entrez le numéro de la douchette avant de continuer.",
                      style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 30),

                    // Device Label Input
                    TextField(
                      controller: deviceLabelController,
                      keyboardType: TextInputType.number,
                      onChanged: (value) => controller.numDouchette.value = value,
                      decoration: InputDecoration(
                        label: const Text("Etiquette de la douchette"),
                        border: const OutlineInputBorder(),
                        
                        
                        prefixIcon: const Icon(Icons.label),
                        errorText: controller.errorMessage.value.isEmpty
                            ? null
                            : controller.errorMessage.value,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Register Button
                    SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (controller.validateInput()) {
                            await controller.getDouchette(
                              numDouchette: deviceLabelController.text.trim(),
                            );

                            if (controller.requestStatus.value
                                .contains('bien enregistrée')) {
                              Fluttertoast.showToast(msg: controller.requestStatus.value, backgroundColor: Colors.green, textColor: Colors.white);
                              
                              Get.offAll(()=>const LoginScreen());
                            } else {
                              Fluttertoast.showToast(msg: controller.requestStatus.value, backgroundColor: Colors.red, textColor: Colors.white);
                            }
                          } else {
                            Fluttertoast.showToast(msg: controller.errorMessage.value, backgroundColor: Colors.red, textColor: Colors.white);
                            
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Coloors.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("Enregistrer"),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
