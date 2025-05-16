import 'package:esotralticket/controllers/control_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/screens/change_etiquette_screen.dart';
import 'package:esotralticket/screens/change_password_screen.dart';
import 'package:esotralticket/screens/controls/check_screen_ticket.dart';
import 'package:esotralticket/screens/rapport_mission.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ActionScreenControl extends StatelessWidget {
  ActionScreenControl({super.key});

  final ControlController controller = Get.put(ControlController(), permanent: true);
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

        if (!controller.isAuthorized.value) {
          return _buildUnauthorizedView();
        }

        if (controller.bus.value == null || controller.firstMissionData.value == null) {
          return _buildNoDataView();
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchBusAndMissionData(busId: storage.read('bus_id') ?? ''),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildHeaderSection(),
              const SizedBox(height: 15),
              _buildMissionDetails(),
              const SizedBox(height: 15),
              _buildCourseDetails(),
              const SizedBox(height: 15),
              _buildActionButtons(context),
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

  Widget _buildNoDataView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.grey, size: 80),
          const SizedBox(height: 20),
          const Text(
            "Les données du bus ou de la mission ne sont pas disponibles.",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              controller.fetchBusAndMissionData(busId: storage.read('bus_id') ?? '');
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

  Widget _buildHeaderSection() {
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

  Widget _buildMissionDetails() {
    final mission = controller.firstMissionData.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Mission", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _DetailItem(title: "Type de mission", value: mission?.typeLigne == "2" ? "Estudiantine" : "Ordinaire"),
        _DetailItem(title: "N° de ligne", value: mission?.numLigne ?? "Non disponible"),
        _DetailItem(title: "Ligne", value: "${mission?.nomPointA} - ${mission?.nomPointB}"),
      ],
    );
  }

  Widget _buildCourseDetails() {
    final course = controller.course.value;
    final mission = controller.firstMissionData.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Course à démarrer", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        _DetailItem(title: "N° de Course", value: course?.numeroCourse ?? "Non disponible"),
        _DetailItem(
          title: "Point de départ",
          value: course?.pointDep == mission?.idPointA ? mission?.nomPointA ?? "" : mission?.nomPointB ?? "",
        ),
        _DetailItem(
          title: "Point d'arrivée",
          value: course?.pointArr == mission?.idPointA ? mission?.nomPointA ?? "" : mission?.nomPointB ?? "",
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {

    return Column(
      children: [
        (!controller.isAuthorized.value)
        ? _buildUnauthorizedView()
        : _buildActionButton(
          label: "Contrôler les tickets",
          onPressed: () => Get.to(() => const CheckScreen()),
        ),
        const SizedBox(height: 15),
        _buildActionButton(
          color: Colors.red,
          label: "Retour",
          onPressed: () => controller.logout(),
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
        child: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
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
                child: Text(userName.isNotEmpty ? userName[0] : "N", style: const TextStyle(fontSize: 40.0)),
              ),
              decoration: const BoxDecoration(color: Coloors.primaryColor),
            );
          }),
          _buildDrawerItem(
            icon: Icons.lock,
            title: 'Changer mon mot de passe',
            onTap: () => Get.to(() => ChangePasswordScreen()),
          ),
          _buildDrawerItem(
            icon: Icons.edit,
            title: 'Changer l\'étiquette de la douchette',
            onTap: () => Get.to(() => const ChangeEtiquetteScreen()),
          ),
          _buildDrawerItem(
            icon: Icons.report,
            title: 'Rapport dernière mission',
            onTap: () => Get.to(() => RapportMissionScreen()),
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
