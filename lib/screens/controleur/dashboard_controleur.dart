import 'package:esotralticket/controllers/controleur/controleur_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/models/mission_controleur.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashboardControleur extends StatelessWidget {
  DashboardControleur({super.key});
  static const routeNamed = "/dashboard-controleur";

  final ControleurController controller = Get.put(ControleurController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      drawer: _buildDrawer(context),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.missions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.assignment_outlined,
                  size: 80,
                  color: Colors.grey,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Aucune mission disponible",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  controller.requestStatus.value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => controller.fetchMissions(),
                  icon: const Icon(Icons.refresh),
                  label: const Text("Actualiser"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Coloors.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchMissions(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: controller.missions.length,
            itemBuilder: (context, index) {
              final mission = controller.missions[index];
              return _buildMissionCard(mission);
            },
          ),
        );
      }),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Coloors.primaryColor,
      foregroundColor: Coloors.backgroundColor,
      title: const Text("E-SOTRAL - Contrôleur"),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () => controller.fetchMissions(),
        ),
      ],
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
              accountName: Text(userName.isNotEmpty ? userName : "Contrôleur"),
              accountEmail: Text(email.isNotEmpty ? email : "Email inconnu"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  userName.isNotEmpty ? userName[0] : "C",
                  style: const TextStyle(fontSize: 40.0),
                ),
              ),
              decoration: const BoxDecoration(
                color: Coloors.primaryColor,
              ),
            );
          }),
          _buildDrawerItem(
            icon: Icons.dashboard,
            title: 'Tableau de bord',
            onTap: () => Navigator.pop(context),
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

  Widget _buildMissionCard(MissionControleur mission) {
    final statusColor = controller.getMissionStatusColor(mission.statut ?? 'inconnu');
    final statusText = controller.getMissionStatusText(mission.statut ?? 'inconnu');

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => controller.showMissionDetails(mission),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nom du conducteur (en gros)
              Text(
                mission.nomConducteur ?? 'Conducteur inconnu',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),
              
              // Statut avec badge coloré
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    mission.date ?? 'N/A',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Heure de départ et d'arrivée
              Row(
                children: [
                  const Icon(Icons.access_time, size: 18, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    "${mission.heureDepart ?? '--:--'} - ${mission.heureArrivee ?? '--:--'}",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Ligne du bus
              Row(
                children: [
                  const Icon(Icons.directions_bus, size: 18, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      mission.ligne ?? 'Ligne inconnue',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Immatriculation du bus
              Row(
                children: [
                  const Icon(Icons.confirmation_number, size: 18, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    mission.busImmatriculation ?? 'N/A',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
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
}
