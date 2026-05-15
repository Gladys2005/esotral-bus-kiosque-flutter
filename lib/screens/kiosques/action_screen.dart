import 'package:esotralticket/controllers/dash_kiosque_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/screens/change_etiquette_screen.dart';
import 'package:esotralticket/screens/change_password_screen.dart';
import 'package:esotralticket/screens/kiosques/new_puce.dart';
import 'package:esotralticket/screens/kiosques/puce_manage.dart';
import 'package:esotralticket/screens/kiosques/rapport_mission.dart';
import 'package:esotralticket/screens/kiosques/vente_list.dart';
import 'package:esotralticket/screens/kiosques/vente_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ActionScreenKiosque extends StatefulWidget {
  const ActionScreenKiosque({super.key});

  @override
  State<ActionScreenKiosque> createState() => _ActionScreenKiosqueState();
}

class _ActionScreenKiosqueState extends State<ActionScreenKiosque> {
  
  final DashKiosqueController controller = Get.find<DashKiosqueController>();

  @override
  void initState() {
    super.initState();
    controller.fetchKiosqueAndMissionData(kiosqueId: controller.storage.read('kiosque_id') ?? '');
  }

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: _buildAppBar(),
      drawer: _buildDrawer(context),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!controller.isAuthorized.value) {
          return _buildUnauthorizedView();
        }

        if (controller.kiosque.value == null || controller.firstMissionData.value == null) {
          return _buildNoDataView(controller);
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchKiosqueAndMissionData(kiosqueId: controller.storage.read('kiosque_id') ?? ''),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildHeaderSection(controller),
              const SizedBox(height: 15),
              _buildMissionDetails(controller),
              const SizedBox(height: 15),
              _buildActionButtons(context, controller),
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
      title: const Text("E-SOTRAL Kiosque"),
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

  Widget _buildNoDataView(DashKiosqueController controller) {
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
            "Les données du kiosque ou de la mission",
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
              controller.fetchKiosqueAndMissionData(kiosqueId: controller.storage.read('kiosque_id') ?? '');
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

  Widget _buildHeaderSection(DashKiosqueController controller) {
    final kiosque = controller.kiosque.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          kiosque?.nom ?? "Non disponible",
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          "Quartier: ${kiosque?.quartier ?? 'Non disponible'}",
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const SizedBox(height: 5),
        Text(
          "Localisation: ${kiosque?.quartier ?? 'Non disponible'}",
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const SizedBox(height: 5),
        Text(
          "Type de ligne: ${kiosque?.typeLigne}",
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const Divider(height: 20, thickness: 1),
      ],
    );
  }

  Widget _buildMissionDetails(DashKiosqueController controller) {
    final mission = controller.firstMissionData.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Mission",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _DetailItem(title: "Date de début prévue", value: formatDateTime(mission?.dateDebutPrevue).split("|")[0]),
        _DetailItem(title: "Date et de début", value: formatDateTime(mission?.hrDeb).split("|")[0]),

        _DetailItem(title: "Heure de début", value: formatDateTime(mission?.hrDeb).split("|")[1] ),
      ],
    );
  }


  Widget _buildActionButtons(BuildContext context, DashKiosqueController controller) {
    return Column(
      children: [
        _buildActionButton(
          label: "Vente de tickets",
          onPressed: () => Get.to(const VenteKiosqueScreen()),
        ),
        const SizedBox(height: 15),
        _buildActionButton(
          label: "Lier une puce à un client",
          onPressed: () {
            Get.to(const NewPuceKiosqueScreen());
          },
        ),
        const SizedBox(height: 15),
        _buildActionButton(
          label: "Gérer la puce d'un client",
          onPressed: () {
            Get.to(ManagePuceScreen());
          },
        ),
        const SizedBox(height: 15),
        _buildActionButton(
          label: "Historique des ventes",
          onPressed: () {
            Get.to(ListeVenteKiosqueScreen());
          },
        ),
        const SizedBox(height: 15),
        _buildActionButton(
          label: "Finir la mission",
          onPressed: () => _showEndMissionDialog(context, controller),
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

  void _showEndMissionDialog(BuildContext context, DashKiosqueController controller) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("Finir la mission"),
          content: const Text("Êtes-vous sûr de vouloir terminer la mission ?"),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Coloors.primaryColor),
              onPressed: () async {
                controller.endMissionKiosque(missionKiosqueDetailId: controller.firstMissionData.value!.id!);
              },
              child: const Text("Confirmer", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
    Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Obx(() {
        final userName = "${controller.nom.value} ${controller.prenoms.value}".trim();
        final email = controller.login.value;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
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
            ),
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
              onTap: () => Get.to(RapportMissionKiosque()),
            ),
            _buildDrawerItem(
              icon: Icons.report,
              title: 'Historique des ventes',
              onTap: () => Get.to(ListeVenteKiosqueScreen()),
            ),
            const Divider(),
            _buildDrawerItem(
              icon: Icons.logout,
              title: 'Déconnexion',
              onTap: () => _showLogoutConfirmationDialog(context),
            ),
          ],
        );
      }),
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
  String formatDateTime(String? dateTime) {
    if (dateTime == null || dateTime.length != 14) {
      return "-";
    }

    // Extraire les parties de la date et de l'heure
    final year = dateTime.substring(0, 4);
    final month = dateTime.substring(4, 6);
    final day = dateTime.substring(6, 8);
    final hour = dateTime.substring(8, 10);
    final minute = dateTime.substring(10, 12);
    final second = dateTime.substring(12, 14);

    // Formatter la date et l'heure
    final formattedDate = "$year-$month-$day";
    final formattedTime = "$hour:$minute:$second";

    return "$formattedDate|$formattedTime"; // Retourne les deux en une seule chaîne séparée par |
  }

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
