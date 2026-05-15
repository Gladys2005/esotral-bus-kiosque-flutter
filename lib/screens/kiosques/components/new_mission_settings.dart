import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:esotralticket/controllers/dash_kiosque_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';

class NewMissionSetttings extends StatelessWidget {
  final DashKiosqueController controller = Get.find<DashKiosqueController>();

  NewMissionSetttings({super.key});

  @override
  Widget build(BuildContext context) {
    final kiosque = controller.kiosque.value;
    final mission = controller.firstMissionData.value;

    return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMissionDetails(kiosque?.nom ?? "Kiosque inconnu", mission),
            const SizedBox(height: 20),
            _buildActionButton(
              label: "Démarrer la mission",
              onPressed: () => _showStartMissionDialog(context),
              color: Coloors.primaryColor,
            ),
          ],
        ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Coloors.primaryColor,
      foregroundColor: Colors.white,
      title: const Text("Paramètres de la Mission"),
      centerTitle: true,
    );
  }

  Widget _buildMissionDetails(String kiosqueName, dynamic mission) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          kiosqueName,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const Divider(height: 20, thickness: 1),
        const Text(
          "Détails de la mission",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _DetailItem(
          title: "Date de début prévue",
          value: formatDateTime(mission?.dateDebutPrevue),
        ),
        _DetailItem(
          title: "Heure de début",
          value: formatDateTime(mission?.hrDeb),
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

  void _showStartMissionDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("Démarrer la mission"),
          content: const Text("Êtes-vous sûr de vouloir démarrer la mission ?"),
          actions: [
            TextButton(
              child: const Text("Annuler"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                controller.startMissionKiosque(
                  missionKiosqueDetailId: controller.firstMissionData.value!.id!,
                );
              },
              child: const Text("Confirmer"),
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
    final year = dateTime.substring(0, 4);
    final month = dateTime.substring(4, 6);
    final day = dateTime.substring(6, 8);
    final hour = dateTime.substring(8, 10);
    final minute = dateTime.substring(10, 12);
    return "$year-$month-$day | $hour:$minute";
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
