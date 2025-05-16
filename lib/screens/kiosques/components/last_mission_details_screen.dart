import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:esotralticket/controllers/rapport_controller_kiosque.dart';
import 'package:esotralticket/helpers/coloors.dart';

class LastMissionDetailsScreen extends StatelessWidget {
  final RapportControllerKiosque controller = Get.put(RapportControllerKiosque());

  LastMissionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: () => controller.recupLastKiosqueMissions(),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildHeaderSection(),
              const SizedBox(height: 15),
              _buildMissionDetails(),
              const SizedBox(height: 15),
              _buildRapportDetails(),
              const SizedBox(height: 20),
              _buildPrintButton(),
            ],
          ),
        );
      });
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Coloors.primaryColor,
      foregroundColor: Colors.white,
      title: const Text("Détails de la Dernière Mission"),
      centerTitle: true,
    );
  }

  Widget _buildHeaderSection() {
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
          "Type de ligne: ${kiosque?.typeLigne ?? 'Non disponible'}",
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const Divider(height: 20, thickness: 1),
      ],
    );
  }

  Widget _buildMissionDetails() {
    final mission = controller.lastMission.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Détails de la mission",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _DetailItem(title: "Date de début prévue", value: _formatDateTime(mission.dateDebutPrevue)),
        _DetailItem(title: "Date de début", value: _formatDateTime(mission.hrDeb)),
        _DetailItem(title: "Date de fin", value: _formatDateTime(mission.hrFin)),
      ],
    );
  }

  Widget _buildRapportDetails() {
    var recapBusEspece = controller.recapKiosqueEspece;
    var infoVenteTicket = controller.infoVenteTicket;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Rapport de la Mission",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        _DetailItem(title: "Total Mt Ticket Imp.", value: recapBusEspece.value.totalMontantTicketImp ?? "0"),
        _DetailItem(title: "Total Mt Ticket Num.", value: recapBusEspece.value.totalMontantTicketNum ?? "0"),
        _DetailItem(title: "Total Mt Paiement Fraude.", value: recapBusEspece.value.totalMontantPaiementFraude ?? "0"),
        _DetailItem(title: "Nb Ticket Imp Espece", value: infoVenteTicket.value.nbTicketImpEspece ?? "0"),
        _DetailItem(title: "Nb Ticket Imp Tmoney/Flooz", value: infoVenteTicket.value.nbTicketImpFlzmny ?? "0"),
        _DetailItem(title: "Nb Ticket Num. Espece", value: infoVenteTicket.value.nbTicketNumEspece ?? "0"),
        _DetailItem(title: "Nb Ticket Num. Tmoney/Flooz.", value: infoVenteTicket.value.nbTicketNumFlztmny ?? "0"),
        _DetailItem(title: "Nb Puces liées", value: controller.nbrePucesLiees.toString()),
      ],
    );
  }

  Widget _buildRefreshButton() {
    return Center(
      child: ElevatedButton.icon(
        onPressed: () => controller.recupLastKiosqueMissions(),
        icon: const Icon(Icons.refresh),
        label: const Text("Rafraîchir les données"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Coloors.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildPrintButton() {
    return Center(
      child: ElevatedButton.icon(
        onPressed: () => controller.imprimerRapport(),
        icon: const Icon(Icons.picture_as_pdf_outlined),
        label: const Text("Générer PDF"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Coloors.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }


  String _formatDateTime(String? dateTime) {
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
