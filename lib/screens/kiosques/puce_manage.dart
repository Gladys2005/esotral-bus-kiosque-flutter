import 'package:esotralticket/controllers/puce_manage_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/screens/kiosques/tag_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ManagePuceScreen extends StatelessWidget {
  ManagePuceScreen({super.key});

  PuceManageController controller = Get.put(PuceManageController());
  TextEditingController phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
    if (controller.phoneNumber.value.isNotEmpty) {
      controller.getUserInfoByPhone(numeroPhone: controller.phoneNumber.value);
    }
  });
    return WillPopScope(
      onWillPop: () async {
        _resetClientData();
        return true;
      },
        child : Scaffold(
          appBar: AppBar(
            title: const Text("Gérer la puce d'un Client"),
            centerTitle: true,
            backgroundColor: Coloors.primaryColor,
            foregroundColor: Colors.white,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPhoneInput(),
                const SizedBox(height: 20),
                _buildClientDetails(),
                const SizedBox(height: 15),
                _buildActionButtons(context),
              ],
            ))));
      
  }

  void _resetClientData() {
    phoneController.clear();
    controller.client.value = null;
    controller.phoneNumber.value = "";
  }

  /// 🏷️ Champ de saisie du numéro de téléphone
  Widget _buildPhoneInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "N° Phone",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: "Entrez le numéro de téléphone",
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              controller.phoneNumber.value = value;
              controller.getUserInfoByPhone(numeroPhone: value);
            } else {
              Get.snackbar(
                "Erreur",
                "Veuillez entrer un numéro de téléphone valide.",
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
              );
            }
          },
        ),
      ],
    );
  }

  /// 🆔 Affichage des détails du client
  Widget _buildClientDetails() {
    return Obx(() {
      var client = controller.client.value;
      if (client == null) {
        return const Center(
          child: Text(
            "Aucun client trouvé.",
            style: TextStyle(fontSize: 14, color: Colors.red),
          ),
        );
      }

      final fieldsToShow = {
        "N° Téléphone": client.numeroPhone,
        "Nom": client.nom,
        "Prénoms": client.prenoms,
        "Tag ID": client.tagId,
        "N° Puce": client.numeroPuce,
      };

      return Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Informations du client",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Coloors.primaryColor,
                ),
              ),
              const Divider(thickness: 1, height: 20),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 10,
                childAspectRatio: 2.5,
                children: fieldsToShow.entries.map((entry) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.key,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        entry.value ?? "N/A",
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      );
    });
  }

  /// 🎯 Boutons d'actions
  Widget _buildActionButtons(BuildContext context) {
    return Obx(() {
        return Column(
          children: [
            controller.client.value !=null? _buildActionButton(
              label: controller.client.value!.status == "0"?"Activer la puce":"Désactiver la puce",
              color: controller.client.value!.status == "0"?Coloors.primaryColor:Colors.red,
              width: double.infinity,
              onPressed: () {
                final client = controller.client.value;
                if (client != null && client.id != null) {
                  _confirmAction(
                    context,
                    controller.client.value!.status == "0"?"Voulez-vous vraiment activer cette puce ?":"Voulez-vous vraiment désactiver cette puce ?",
                    () {
                      if(controller.client.value!.status == "0") {
                        controller.puceActivate(
                      numeroPhone: controller.phoneNumber.value,
                      numeroPuce: controller.client.value?.numeroPuce ?? '',
                      tagId: controller.client.value?.tagId ?? '',
                      newStatus: '1',
                    ).then((data){
                      controller.client.refresh();
                    });
        
                      } else {
                        controller.puceActivate(
                      numeroPhone: controller.phoneNumber.value,
                      numeroPuce: controller.client.value?.numeroPuce ?? '',
                      tagId: controller.client.value?.tagId ?? '',
                      newStatus: '0',
                    ).then((data){
                      controller.client.refresh();
                    });
                      }
                    },
                  );
                }
              },
            ):Container(),
            const SizedBox(height: 15),
            controller.client.value !=null? _buildActionButton(
              label: "Changer de puce",
              color: Coloors.primaryColor,
              width: double.infinity,
              onPressed: () {
              var client = controller.client.value;
                if (client != null && client.id != null) {
                  _confirmAction(
                    context,
                    "Voulez-vous vraiment changer la puce de ce client ?",
                    () => Get.to(() => const TagScreen()),
                  );
                }
              },
            ):Container(),
          ],
        );
      }
    );
  }

  /// 🛠️ Bouton d'action générique
  Widget _buildActionButton({
    required String label,
    required VoidCallback? onPressed,
    required Color color,
    double width = 150,
  }) {
    return SizedBox(
      width: width,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  /// ✅ Boîte de confirmation avant action
  void _confirmAction(BuildContext context, String message, VoidCallback action) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirmation"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Non"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                action();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Coloors.primaryColor,
              ),
              child: const Text("Oui", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
