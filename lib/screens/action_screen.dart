import 'package:esotralticket/controllers/control_controller.dart';
import 'package:esotralticket/screens/change_etiquette_screen.dart';
import 'package:esotralticket/screens/change_password_screen.dart';
import 'package:esotralticket/screens/rapport_mission.dart';
import 'package:esotralticket/screens/ticket_validated.dart';
import 'package:esotralticket/screens/vente_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../controllers/dash_controller.dart';
import '../helpers/coloors.dart';
import 'validateTicket.dart';

class ActionScreen extends StatelessWidget {
  ActionScreen({super.key});
  final DashController controller = Get.put(DashController());
  final ControlController controlController = Get.put(ControlController());
  final storage = GetStorage();

  @override
  Widget build(BuildContext context) {
    

    return Scaffold(
      appBar: _buildAppBar(),
      drawer: _buildDrawer(context),
      
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
/*
        if (!controller.isAuthorized.value) {
          return _buildUnauthorizedView();
        }
*/
        if (controller.bus.value == null || controller.firstMissionData.value == null) {
          return _buildNoDataView(controller);
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchBusAndMissionData(busId: controller.storage.read('bus_id') ?? ''),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildHeaderSection(controller),
              const SizedBox(height: 15),
              _buildMissionDetails(controller),
              const SizedBox(height: 15),
              _buildCourseDetails(controller),
              const SizedBox(height: 15),
              _buildActionButtons(context, controller)
            ],
          ),
        );
      }),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Coloors.primaryColor,
      foregroundColor: Colors.white,
      title: const Text("E-SOTRAL"),
      centerTitle: true,
    );
  }

  Widget _buildUnauthorizedView() {
    return const Center(
      child: Text(
        "Vous n'êtes pas autorisé à accéder à cette mission.",
        style: TextStyle(fontSize: 18, color: Colors.red),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildNoDataView(DashController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.grey,
            size: 80,
          ),
          const SizedBox(height: 20),
          const Text(
            "Les données du bus ou de la mission",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            textAlign: TextAlign.center,
          ),
          const Text(
            "ne sont pas disponibles.",
            style: TextStyle(fontSize: 16, color: Colors.black54),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              controller.fetchBusAndMissionData(busId: controller.storage.read('bus_id') ?? '');
            },
            icon: const Icon(Icons.refresh),
            label: const Text("Réessayer"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              textStyle: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(DashController controller) {
    final bus = controller.bus.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          bus?.marque ?? "Non disponible",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          "N° Imm: ${bus?.immatriculation ?? 'Non disponible'}",
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const Divider(height: 20, thickness: 1),
      ],
    );
  }

  Widget _buildMissionDetails(DashController controller) {
  return Obx(() {
    if (controller.firstMissionData.value == null) {
      return const Center(child: Text("Aucune mission disponible."));
    }

    final mission = controller.firstMissionData.value!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DetailItem(title: "Type de mission", value: mission.typeLigne == "2" ? "Estudiantine" : "Ordinaire"),
        _DetailItem(title: "N° de ligne", value: mission.numLigne ?? "Non disponible"),
        _DetailItem(title: "Ligne", value: "${mission.nomPointA} - ${mission.nomPointB}" ?? "Non disponible"),
      ],
    );
  });
}


    Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Obx(() {
            final userName = "${controller.nom.value} ${controller.prenoms.value}".trim();
            final email = controller.login.value;
            return UserAccountsDrawerHeader(
              accountName: Text(userName.isNotEmpty ? userName : "Nom Utilisateur"),
              accountEmail: Text(email.isNotEmpty ? email : "Email inconnu"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  userName.isNotEmpty ? userName[0] : "N",
                  style: const TextStyle(fontSize: 40.0),
                ),
              ),
              decoration: const BoxDecoration(
                color: Coloors.primaryColor,
              ),
            );
          }),
          _buildDrawerItem(
            icon: Icons.lock,
            title: 'Changer mon mot de passe',
            onTap: () => Get.to(ChangePasswordScreen()),
          ),
          _buildDrawerItem(
            icon: Icons.edit,
            title: 'Changer l\'étiquette de la douchette',
            onTap: () => Get.to(const ChangeEtiquetteScreen()),
          ),
          _buildDrawerItem(
            icon: Icons.report,
            title: 'Rapport dernière mission',
            onTap: () => Get.to(RapportMissionScreen()),
          ),
          _buildDrawerItem(
            icon: Icons.report,
            title: 'Historique des ventes',
            onTap: () => Get.to(ListeVenteScreen()),
          ),
          _buildDrawerItem(
            icon: Icons.report,
            title: 'Historique des tickets validés',
            onTap: () => Get.to( TicketValidated()),
          ),
          const Divider(),
          _buildDrawerItem(
            icon: Icons.logout,
            title: 'Déconnexion',
            onTap: () => _showLogoutConfirmationDialog(context),
          ),
        ],
      ),
    );
  }


  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("Déconnexion"),
          content: const Text("Êtes-vous sûr de vouloir vous déconnecter ?"),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.of(context).pop();
                controller.logout();
              },
              child: const Text("Déconnexion"),
            ),
          ],
        );
      },
    );
  }


    Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: onTap,
    );
  }



  Widget _buildCourseDetails(DashController controller) {
    final course = controller.course.value;
    final mission = controller.firstMissionData.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Course à démarrer",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _DetailItem(title: "N° de Course", value: course?.numeroCourse ?? "Non disponible"),
        _DetailItem(
            title: "Point de départ",
            value: course?.pointDep == mission?.idPointA ? mission?.nomPointA ?? "" : mission?.nomPointB ?? ""),
        _DetailItem(
            title: "Point d'arrivée",
            value: course?.pointArr == mission?.idPointA ? mission?.nomPointA ?? "" : mission?.nomPointB ?? ""),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, DashController controller) {

    if (!controller.isAuthorized.value) {
      return _buildUnauthorizedView();
    }
    return Column(
      children: [
        _buildActionButton(
          label: "Valider les tickets",
          onPressed: () => Get.to(const QRScanScreen()),
        ),
        const SizedBox(height: 15),
        _buildActionButton(
          label: "Passer au contrôle",
          onPressed: () => _showControlDialog(context, controller),
        ),
        const SizedBox(height: 15),
        _buildActionButton(
          label: "Finir la course",
          onPressed: () => _showEndCourseDialog(context, controller),
          color: Colors.red,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback onPressed,
    Color color = Coloors.primaryColor,
  }) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showControlDialog(BuildContext context, DashController controller) {

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Passer au contrôle"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: "Code de l'agent",
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  controlController.codeAgent.value = value;
                },
              ),
              const SizedBox(height: 10),
              TextField(
                decoration: const InputDecoration(
                  labelText: "Mot de passe",
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                onChanged: (value) {
                  controlController.password.value = value;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              onPressed: () {
                controlController.loginControl(login: controlController.codeAgent.value, password: controlController.password.value, numDouchette: storage.read("num_douchette") ?? "");
              },
              child: const Text("Valider"),
            ),
          ],
        );
      },
    );
  }

void _showEndCourseDialog(BuildContext context, DashController controller) {
  TextEditingController kilometerController = TextEditingController();

  final course = controller.course.value;
  final missionDetailId = controller.firstMissionData.value?.id;

  if (course == null || missionDetailId == null) {
    Get.snackbar(
      "Erreur",
      "Les données de la course ou de la mission sont indisponibles.",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
    return;
  }

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        title: const Text("Finir la course"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Veuillez entrer le kilométrage final pour cette course.",
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: kilometerController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Kilométrage final",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.of(context).pop(),
          ),
          ElevatedButton(
            onPressed: () async {
              final kilometer = kilometerController.text;

              final enteredKilometer = int.tryParse(controller.enteredKilometer.value) ?? 0;
              final endingKilometer = int.tryParse(kilometer) ?? 0;

              // If enteredKilometer is empty or 0, kilometer can be empty
              if (enteredKilometer == 0 && kilometer.isEmpty) {
                kilometerController.text = "0";
              }

              // If enteredKilometer has a value, ensure kilometer is greater
              if (enteredKilometer > 0) {
                if (kilometer.isEmpty || endingKilometer <= enteredKilometer) {
                  Get.snackbar(
                    "Erreur",
                    "Le kilométrage de fin de mission doit être supérieur à celui de départ.",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                  );
                  return;
                }
              }

              Navigator.of(context).pop();

              // Appelle la requête pour finir la course
              await controller.endCourse(
                controller: controller,
                courseId: course.id!,
                km: endingKilometer.toString(),
              );

              controller.firstMissionData.value = null;
              controller.course.value = null;
              controller.update();

            },
            child: const Text("Confirmer"),
          ),
        ],
      );
    },
  );
}

// Méthode pour appeler l'API endcourse


}

class _DetailItem extends StatelessWidget {
  final String title;
  final String value;

  const _DetailItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(fontSize: 16, color: Colors.grey)),
        ],
      ),
    );
  }
}
