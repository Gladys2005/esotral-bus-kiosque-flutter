import 'package:esotralticket/controllers/rapport_controller.dart';
import 'package:esotralticket/controllers/rapport_controller_kiosque.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RapportMissionKiosque extends StatelessWidget {
  RapportMissionKiosque({super.key});
  final controller = Get.put(RapportControllerKiosque());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      floatingActionButton: Obx((){
        return  (controller.hasRapport.value) ? FloatingActionButton.extended(
          onPressed: () {
            // controller.genererRapport();
            controller.imprimerRapport();
          },
          backgroundColor: Coloors.primaryColor,
          icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
          label: const Text('Générer PDF', style: TextStyle(color: Colors.white)),
        ): FloatingActionButton(backgroundColor: Color(0x00000000), onPressed: () { Get.back(); },);
      }),
      
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: () => controller.recupLastKiosqueMissions(),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              _buildHeaderSection(controller),
              const SizedBox(height: 15),
              _buildMissionDetails(),
              const SizedBox(height: 15),
              _buildRapportDetails(controller),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildMissionDetails() {
    return Obx(() {
      final mission = controller.lastMission.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DetailItem(title: "Date de début prévue", value: formatDateTime(mission.dateDebutPrevue).split("|")[0]),
        _DetailItem(title: "Date de début", value: formatDateTime(mission.hrDeb)),

        ],
      );
    });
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

  Widget _buildRapportDetails(RapportControllerKiosque controller) {
    
    var recapBusEspece = controller.recapKiosqueEspece;
    var infoVenteTicket = controller.infoVenteTicket;
  
    
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DetailItem(
              title: "Total Mt Ticket Imp.",
              value: recapBusEspece.value.totalMontantTicketImp ?? ""),
          _DetailItem(
              title: "Total Mt Ticket Num.",
              value: recapBusEspece.value.totalMontantTicketNum ?? ""),
          
          _DetailItem(
              title: "Nb Ticket Imp Espece",
              value: infoVenteTicket.value.nbTicketImpEspece ?? ""),
          _DetailItem(
              title: "Nb Ticket Imp Tmoney/Flooz",
              value: infoVenteTicket.value.nbTicketImpFlzmny ?? ""),
          _DetailItem(
              title: "Nb Ticket Num. Espece",
              value: infoVenteTicket.value.nbTicketNumEspece ?? ""),
          _DetailItem(
              title: "Nb Ticket Num. Tmoney/flooz.",
              value: infoVenteTicket.value.nbTicketNumFlztmny ?? ""),
          _DetailItem(
              title: "Nb Puces liées",
              value: controller.nbrePucesLiees.toString()),
          _DetailItem(
              title: "Montants espèces",
              value: (int.parse(recapBusEspece.value.totalMontantTicketNum?? "0") + int.parse(recapBusEspece.value.totalMontantTicketImp?? "0") + int.parse(recapBusEspece.value.totalMontantPaiementFraude?? "0")).toString()),
        ],
      );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Coloors.primaryColor,
      foregroundColor: Colors.white,
      title: const Text("Rapport de mission"),
      centerTitle: true,
    );
  }

  Widget _buildNoDataView(RapportControllerKiosque controller) {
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
            "Pas de données disponibles",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              controller.recupLastKiosqueMissions();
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

 Widget _buildHeaderSection(RapportControllerKiosque controller) {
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
}

class _DetailItem extends StatelessWidget {
  final String title;
  final String value;
  final Color? valueColor;

  const _DetailItem({required this.title, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          Text(value, style: TextStyle(fontSize: 16, color: valueColor ?? Colors.black87)),
        ],
      ),
    );
  }
}