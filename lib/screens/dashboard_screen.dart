import 'dart:developer';

import 'package:esotralticket/screens/change_etiquette_screen.dart';
import 'package:esotralticket/screens/change_password_screen.dart';
import 'package:esotralticket/screens/rapport_mission.dart';
import 'package:esotralticket/screens/ticket_validated.dart';
import 'package:esotralticket/screens/vente_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../helpers/coloors.dart';
import '../controllers/dash_controller.dart';

class DashboardScreen extends StatelessWidget {
  final DashController controller = Get.put(DashController(), permanent: true);
  DashboardScreen({super.key}){
    controller.onInit();
  }


  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onRefresh();
    });
    return Builder(builder: (context) {
      return Scaffold(
        appBar: _buildAppBar(),
        drawer: _buildDrawer(context),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.bus.value == null ||
              controller.firstMissionData.value == null) {

            log("controller.firstMissionData.value  ${controller.firstMissionData.value}");
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.grey,
                    size: 80,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Aucune mission ou course ",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Text(
                    "disponible pour le moment.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      // Action pour recharger ou récupérer les données
                      controller.fetchBusAndMissionData(
                          busId: controller.storage.read('bus_id') ?? '');
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text("Réessayer"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      Get.to(() => RapportMissionScreen());
                    },
                    icon: const Icon(Icons.document_scanner_outlined),
                    label: const Text("Rapport Dernière Mission"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Coloors.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      textStyle: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildHeaderSection(),
                const SizedBox(height: 15),
                _buildMissionDetails(),
                const SizedBox(height: 15),
                _buildCourseDetails(),
                const SizedBox(height: 15),
                _buildKilometerInput(),
                const SizedBox(height: 15),
                _buildStartButton(context),
                _buildNotAuthorized(),
              ],
            ),
          );
        }),
      );
    });
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Coloors.primaryColor,
      foregroundColor: Coloors.backgroundColor,
      title: const Text("E-SOTRAL"),
      centerTitle: true,
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Obx(() {
            final userName =
                "${controller.nom.value} ${controller.prenoms.value}".trim();
            final email = controller.login.value;
            return UserAccountsDrawerHeader(
              accountName:
                  Text(userName.isNotEmpty ? userName : "Nom Utilisateur"),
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
            onTap: () => Get.to(TicketValidated()),
          ),
          _buildDrawerItem(
            icon: Icons.clear_all,
            title: 'Réinitialiser',
            onTap: () => _showFullLogoutConfirmationDialog(context),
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

  Widget _buildHeaderSection() {
    return Obx(() {
      if (controller.bus.value == null) {
        return const Text("Aucune information sur le bus disponible.");
      }

      final bus = controller.bus.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            bus!.marque ?? "Non disponible",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text("N° Imm: ${bus.immatriculation ?? 'Non disponible'}",
              style: const TextStyle(fontSize: 16, color: Colors.grey)),
          const Divider(height: 20, thickness: 1),
        ],
      );
    });
  }

  Widget _buildMissionDetails() {
    return Obx(() {
      if (controller.firstMissionData.value == null) {
        //Get.to(() => RapportMissionScreen());
        return const Text("Aucune mission disponible.");
      }

      final mission = controller.firstMissionData.value!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DetailItem(
              title: "Type de mission",
              value: mission.typeLigne == "2" ? "Estudiantine" : "Ordinaire"),
          _DetailItem(
              title: "N° de ligne",
              value: mission.numLigne ?? "Non disponible",
              valueColor: Colors.blueAccent),
          _DetailItem(
              title: "Ligne",
              value: "${mission.nomPointA} - ${mission.nomPointB}" ??
                  "Non disponible"),
        ],
      );
    });
  }

  Widget _buildCourseDetails() {
    return Obx(() {
      if (controller.course.value == null) {
        return const Text("Aucune course à démarrer.");
      }

      final course = controller.course.value!;
      final mission = controller.firstMissionData.value!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Course à démarrer",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _DetailItem(
              title: "N° de Course",
              value: course.numeroCourse ?? "Non disponible"),
          _DetailItem(
              title: "Point de départ",
              value: course.pointDep == mission.idPointA
                  ? "${mission.nomPointA}"
                  : "${mission.nomPointB}"),
          _DetailItem(
              title: "Point d'arrivée",
              value: course.pointArr == mission.idPointA
                  ? "${mission.nomPointA}"
                  : "${mission.nomPointB}"),
        ],
      );
    });
  }

  Widget _buildKilometerInput() {
    if (controller.course.value == null) {
        return Container();
      }
    return TextField(
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        label: const Text("Kilométrage", style: TextStyle(fontSize: 14)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        prefixIcon: const Icon(Icons.speed),
      ),
      onChanged: (value) {
        if(value.isEmpty){
          controller.updateKilometer("0");
        }
        controller
            .updateKilometer(value); // Met à jour la valeur dans le contrôleur
      },
    );
  }

  Widget _buildNotAuthorized(){
    if (controller.isAuthorized.value == false) {
      return const Center(
        child: Text(
          "Vous n'êtes pas autorisé à avoir accès à cette mission.",
          style: TextStyle(fontSize: 18, color: Colors.red),
          textAlign: TextAlign.center,
        ),
      );
    }
    return Container();
  }

  Widget _buildStartButton(BuildContext context) {
    if (controller.course.value == null) {
      return Container();
    }
    if (!controller.isAuthorized.value) {
      return Container();
    }
    return SizedBox(
      height: 45,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _showStartCourseDialog(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Coloors.primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text("Démarrer la course",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Future<void> _onRefresh() async {
    await controller.fetchBusAndMissionData(
        busId: controller.storage.read('bus_id') ?? '');

    if (controller.firstMissionData.value == null)
      Get.to(() => RapportMissionScreen());
  }

  void _showStartCourseDialog(BuildContext context) {
    final course = controller.course.value;
    final missionDetailId = controller.firstMissionData.value?.id;
    var kilometer = controller.enteredKilometer.value;
    if (kilometer.isEmpty) {
      kilometer = "0";
    }

    // Vérifiez que toutes les informations nécessaires sont disponibles
    if (course == null || missionDetailId == null || kilometer.isEmpty) {
      Get.snackbar(
        "Erreur",
        "Veuillez entrer un kilométrage et vous assurer que les données de la mission et de la course sont disponibles.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Affiche la boîte de dialogue de confirmation
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirmer le démarrage"),
          content: Text(
            "Confirmez-vous le démarrage de la course avec un kilométrage de $kilometer ?",
          ),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();

                // Appelle startCourse du contrôleur
                controller.startCourse(
                  courseId: course.id ?? '',
                  missionDetailId: missionDetailId,
                  km: kilometer,
                );
              },
              child: const Text("Démarrer"),
            ),
          ],
        );
      },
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

  void _showFullLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("Recommencer"),
          content: const Text(
              "Êtes-vous sûr de vouloir réinitialiser les données ?"),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Coloors.primaryColor),
              onPressed: () {
                Navigator.of(context).pop();
                controller.fullLogout();
              },
              child: const Text(
                "Procéder",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String title;
  final String value;
  final Color? valueColor;

  const _DetailItem(
      {required this.title, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          Text(value,
              style:
                  TextStyle(fontSize: 16, color: valueColor ?? Colors.black87)),
        ],
      ),
    );
  }
}
