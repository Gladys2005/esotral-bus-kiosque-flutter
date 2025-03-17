import 'package:esotralticket/controllers/payment_controller.dart';
import 'package:esotralticket/screens/general/reclamations.dart';
import 'package:esotralticket/screens/general/sos_screen.dart';
import 'package:flutter/material.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:get/get.dart';

class CheckClientScreen extends StatelessWidget {
  const CheckClientScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PaymentController paymentController = Get.put(PaymentController(), permanent: true);
    final TextEditingController phoneController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Récupérer les infos de l'utilisateur"),
        centerTitle: true,
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Coloors.backgroundColor,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Numéro de téléphone",
                  hintText: "Entrez le numéro de téléphone",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Coloors.primaryColor,
                  foregroundColor: Coloors.backgroundColor,
                ),
                onPressed: () {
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
                  paymentController.getUserInfoByPhone(numeroPhone: phone);
                },
                child: const Text("Rechercher"),
              ),
              const SizedBox(height: 24),
              Obx(() {
                if (paymentController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
        
                if (paymentController.client.value == null) {
                  return const Text(
                    "Aucun utilisateur trouvé.",
                    style: TextStyle(color: Colors.red),
                  );
                }
        
                final client = paymentController.client.value!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Nom complet : ${client.nom} ${client.prenoms}"),
                    Text("Numero de téléphone : ${client.numeroPhone}"),
                    if (client.numeroCarteEtudiant!.isNotEmpty)
                      Text("N° carte : ${client.numeroCarteEtudiant}"),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Get.to(() => ReclamationListScreen(clientId: client.id!));
                          },
                          child: const Text("Liste des réclamations"),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Get.to(() => SosScreen(clientId: client.id!));
                          },
                          child: const Text("Faire une réclamation"),
                        ),
                      ],
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

// Exemple de widget pour la liste des réclamations
class ComplaintsListScreen extends StatelessWidget {
  const ComplaintsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Liste des réclamations"),
      ),
      body: const Center(
        child: Text("Page pour afficher la liste des réclamations."),
      ),
    );
  }
}

// Exemple de widget pour faire une réclamation
class CreateComplaintScreen extends StatelessWidget {
  const CreateComplaintScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Faire une réclamation"),
      ),
      body: const Center(
        child: Text("Page pour créer une nouvelle réclamation."),
      ),
    );
  }
}
