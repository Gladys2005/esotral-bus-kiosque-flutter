import 'package:esotralticket/controllers/dash_kiosque_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/screens/change_etiquette_screen.dart';
import 'package:esotralticket/screens/kiosques/components/go_on_screen.dart';
import 'package:esotralticket/screens/kiosques/components/last_mission_details_screen.dart';
import 'package:esotralticket/screens/kiosques/components/new_mission_settings.dart';
import 'package:esotralticket/screens/kiosques/components/no_data_screen.dart';
import 'package:esotralticket/screens/kiosques/rapport_mission.dart';
import 'package:esotralticket/screens/kiosques/vente_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DashScreenKiosque extends StatefulWidget {
   const DashScreenKiosque({super.key});

  @override
  State<DashScreenKiosque> createState() => _DashScreenKiosqueState();
}

class _DashScreenKiosqueState extends State<DashScreenKiosque> {
  final DashKiosqueController controller = Get.put(DashKiosqueController());

  /// 🔹 AppBar pour la page
  AppBar _buildAppBar() => AppBar(
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Colors.white,
        title:  const Text("E-SOTRAL Kiosque"),
        centerTitle: true,
      );

  /// 🔹 Menu latéral (Drawer)
  Widget _buildDrawer(BuildContext context) => Drawer(
        child: Obx(() {
            return ListView(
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
                        style:  const TextStyle(fontSize: 40),
                      ),
                    ),
                    decoration:  const BoxDecoration(
                      color: Coloors.primaryColor,
                    ),
                  );
                }),
            
                _buildDrawerItem(
                  icon: Icons.edit,
                  title: 'Changer l\'étiquette de la douchette',
                  onTap: () => Get.to(const ChangeEtiquetteScreen()),
                ),
            
                if (controller.firstMissionData.value == null && controller.hasRapport.value)
                  _buildDrawerItem(
                    icon: Icons.report,
                    title: 'Rapport dernière mission',
                    onTap: () => Get.to(RapportMissionKiosque()),
                  ),
            
                if (controller.firstMissionData.value?.hrDeb != null && controller.firstMissionData.value?.hrFin != null)
                  _buildDrawerItem(
                    icon: Icons.history,
                    title: 'Historique des ventes',
                    onTap: () => Get.to(ListeVenteKiosqueScreen()),
                  ),
            
                _buildDrawerItem(
                  icon: Icons.logout,
                  title: 'Déconnexion',
                  onTap: () => _showLogoutConfirmationDialog(context),
                ),
              ],
            );
          }
        ),
      );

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
      builder: (context) => AlertDialog(
        title: const Text("Déconnexion"),
        content: const Text("Êtes-vous sûr de vouloir vous déconnecter ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              controller.logout();
            },
            child: const Text("Déconnexion"),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshData() async {
    controller.fetchAllNigga();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      drawer: _buildDrawer(context),
      body: Obx(() {
        return RefreshIndicator(
          onRefresh: _refreshData, // 🔄 Action lors du rafraîchissement
          child: _buildContent(),
        );
      }),
    );
  }

  Widget _buildContent() {
    if (controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.firstMissionData.value == null && !controller.hasRapport.value) {
      return NoDataScreen();
    }

    if (controller.firstMissionData.value == null && controller.hasRapport.value) {
      return LastMissionDetailsScreen();
    }

    if ((controller.firstMissionData.value?.hrDeb ?? "").isEmpty && (controller.firstMissionData.value?.hrFin ?? "").isEmpty) {
      return NewMissionSetttings();
    }

    if ((controller.firstMissionData.value?.hrDeb ?? "").isNotEmpty && (controller.firstMissionData.value?.hrFin ?? "").isEmpty) {
      return const GoOnScreen();
    }

    return const SizedBox();
  }

  
}
