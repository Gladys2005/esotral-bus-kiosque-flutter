import 'package:esotralticket/controllers/rapport_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RapportMissionScreen extends StatelessWidget {
  final controller = Get.put(RapportController());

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
        if (controller.hasRapport.value == false) {
          return const Center(child: Text("Aucun rapport à afficher"));
        }
        return RefreshIndicator(
          onRefresh: () => controller.refreshData(),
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
          _DetailItem(title: "Type de mission", value: mission.typeLigne == "2" ? "Estudiantine" : "Ordinaire"),
          _DetailItem(title: "N° de ligne", value: mission.numLigne ?? "Non disponible", valueColor: Colors.blueAccent),
          _DetailItem(title: "Ligne", value: "${mission.nomPointA} - ${mission.nomPointB}" ?? "Non disponible"),
        ],
      );
    });
  }

  Widget _buildRapportDetails(RapportController controller) {
    
    var mission = controller.lastMission.value;
    var courses = controller.courses;
    var recapBus = controller.recapBus; 
    var recapBusSum = controller.recapBusSum;
    var recapBusEspece = controller.recapBusEspece;
    var infoVenteTicket = controller.infoVenteTicket;
    
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
/*
          for (int i = 0; i < recapBus.length; i++) ...[
            Text(
              "Course: N° ${courses[i].numeroCourse}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _DetailItem(title: "N° de Course", value: courses[i].numeroCourse ?? "Non disponible"),
            _DetailItem(
                title: "Nb Ticket Imp. Val",
                value: recapBus[i].nbTicketImpValides ?? ""),
            _DetailItem(
                title: "Nb Ticket Num. Val",
                value: recapBus[i].nbTicketNumValides ?? ""),
            _DetailItem(
                title: "Nb Ticket Imp. Contr",
                value: recapBus[i].nbTicketImpControles ?? ""),
            _DetailItem(
                title: "Nb Ticket Num. Contr",
                value: recapBus[i].nbTicketNumControles ?? ""),
            _DetailItem(
                title: "Nb Ticket Imp. Fraude",
                value: recapBus[i].nbTicketImpFraude ?? ""),
            _DetailItem(
                title: "Nb Ticket Num. Fraude",
                value: recapBus[i].nbTicketNumFraude ?? ""),
            const SizedBox(height: 10),
          ],
*/
          _DetailItem(
              title: "Nb Ticket Imp. Val",
              value: recapBusSum.value.nbTicketImpValides ?? ""),
          _DetailItem(
              title: "Nb Ticket Num. Val",
              value: recapBusSum.value.nbTicketNumValides ?? ""),
          _DetailItem(
              title: "Nb Ticket Imp. Contr",
              value: recapBusSum.value.nbTicketImpControles ?? ""),
          _DetailItem(
              title: "Nb Ticket Num. Contr",
              value: recapBusSum.value.nbTicketNumControles ?? ""),
          _DetailItem(
              title: "Nb Ticket Imp. Fraude",
              value: recapBusSum.value.nbTicketImpFraude ?? ""),
          _DetailItem(
              title: "Nb Ticket Num. Fraude",
              value: recapBusSum.value.nbTicketNumFraude ?? ""),
          const SizedBox(height: 10),
          _DetailItem(
              title: "Total Mt Ticket Imp.",
              value: recapBusEspece.value.totalMontantTicketImp ?? ""),
          _DetailItem(
              title: "Total Mt Ticket Num.",
              value: recapBusEspece.value.totalMontantTicketNum ?? ""),
          _DetailItem(
              title: "Total Mt Paiement Fraude.",
              value: recapBusEspece.value.totalMontantPaiementFraude ?? ""),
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

  Widget _buildNoDataView(RapportController controller) {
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
              controller.recupLastMission();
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

  Widget _buildHeaderSection(RapportController controller) {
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