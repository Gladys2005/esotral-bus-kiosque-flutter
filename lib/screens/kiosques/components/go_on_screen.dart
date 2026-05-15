import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:esotralticket/controllers/dash_kiosque_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/screens/kiosques/new_puce.dart';
import 'package:esotralticket/screens/kiosques/puce_manage.dart';
import 'package:esotralticket/screens/kiosques/vente_screen.dart';
import 'package:intl/intl.dart';

class GoOnScreen extends StatefulWidget {
  const GoOnScreen({super.key});

  @override
  State<GoOnScreen> createState() => _GoOnScreenState();
}

class _GoOnScreenState extends State<GoOnScreen> {
  final DashKiosqueController controller = Get.put(DashKiosqueController());

  @override
  void initState() {
    super.initState();
    print("loading");
    Future.delayed(Duration.zero, () {
      controller.fetchAllNigga();
    });
  }

  @override
  Widget build(BuildContext context) {
    final kiosque = controller.kiosque.value;
    final mission = controller.firstMissionData.value;

    return Obx(() =>
    ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildMissionDetails(kiosque?.nom ?? "Kiosque inconnu", mission),
        const SizedBox(height: 20),
        _buildSmallRecap(controller),
        const SizedBox(height: 20),
        _buildActionButton(
          label: "Vente de tickets",
          onPressed: () => Get.to(const VenteKiosqueScreen())?.then((value) => controller.fetchSmallRecap()),
        ),
        const SizedBox(height: 15),
        _buildActionButton(
          label: "Lier une puce à un client",
          onPressed: () => Get.to(const NewPuceKiosqueScreen()),
        ),
        const SizedBox(height: 15),
        _buildActionButton(
          label: "Gérer la puce d'un client",
          onPressed: () => Get.to(ManagePuceScreen()),
        ),
        const SizedBox(height: 15),
        _buildActionButton(
          label: "Fermer la mission",
          onPressed: () => _showEndMissionDialog(context),
          color: Colors.red,
        ),
      ],
    )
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
          title: "Date et heure de début",
          value: formatDateTime(mission?.hrDeb),
        ),
      ],
    );
  }

  Widget _buildSmallRecap(DashKiosqueController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildCard(
            title: 'Nombre de tickets vendus',
            count: '${int.parse(controller.infoNbSold.value?.nbTicketImpEspece??"0")
                + int.parse(controller.infoNbSold.value?.nbTicketImpFlzmny??"0")
                + int.parse(controller.infoNbSold.value?.nbTicketNumEspece??"0")
                + int.parse(controller.infoNbSold.value?.nbTicketNumFlztmny??"0")}',
            color: Coloors.primaryColor,
            icon: Icons.numbers),
        _buildCard(
            title: 'Montants en Espèces',
            count: '${NumberFormat.decimalPattern('fr-FR').format(
                int.parse(controller.infoMtSold.value?.totalMontantTicketImp??"0")
                    + int.parse(controller.infoMtSold.value?.totalMontantTicketNum??"0"))} FCFA',
            color: Coloors.primaryColor,
            icon : Icons.money,
            valueSize: 20.0),
      ],
    );
  }

  Widget _buildCard({
    required String title,
    required String count,
    required Color color,
    required IconData icon,
    double valueSize = 32}) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 10,
        shadowColor: color.withOpacity(0.4),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color.withOpacity(0.9)),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10.0),
              Text(
                count,
                style: TextStyle(
                  fontSize: valueSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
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

  void _showEndMissionDialog(BuildContext context) {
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
              onPressed: () {
                controller.endMissionKiosque(missionKiosqueDetailId: controller.firstMissionData.value!.id!);
              },
              child: const Text("Confirmer", style: TextStyle(color: Colors.white)),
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