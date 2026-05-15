import 'package:esotralticket/controllers/dash_kiosque_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:esotralticket/controllers/liste_vente_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/models/liste_vente.dart';
import 'package:get_storage/get_storage.dart';

class ListeVenteKiosqueScreen extends StatelessWidget {
  final ListeVenteController controller = Get.put(ListeVenteController());
  final DashKiosqueController dashController =
      Get.find<DashKiosqueController>();
  final storage = GetStorage();

   ListeVenteKiosqueScreen({
    super.key,
  }) {
    _fetchVentes();
  }

  void _fetchVentes() {
    controller.getVenteByCourse(
      agentId: storage.read("bt_user_id"),
      courseId: "",
      missionDetailId: "",
      missionKiosqueDetailId:
          dashController.firstMissionData.value!.id.toString(),
    );
  }

  Future<void> _onRefresh() async {
    _fetchVentes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Coloors.primaryColor,
        title: const Text('Liste des Ventes'),
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.ventes.isEmpty) {
          return const Center(
            child: Text(
              "Aucune vente trouvée.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _onRefresh,
          child: ListView.builder(
            itemCount: controller.ventes.length,
            padding: const EdgeInsets.all(16.0),
            itemBuilder: (context, index) {
              final vente = controller.ventes[index];
              return VenteCard(vente: vente);
            },
          ),
        );
      }),
    );
  }
}

class VenteCard extends StatelessWidget {
  const VenteCard({
    super.key,
    required this.vente,
  });

  final ListeVente vente;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (vente.tagId?.isNotEmpty ??
                false) // Affiche les infos client seulement si tagId n'est pas vide
              Text(
                "Client : ${vente.nomClient ?? 'N/A'} ${vente.prenomsClient ?? ''}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            if (vente.tagId?.isNotEmpty ?? false)
              const Divider(height: 20, color: Colors.grey),
            _buildRow("Date Vente",
                formatDateTime(vente.dateheureVente).split("|")[0]),
            _buildRow("Heure Vente",
                formatDateTime(vente.dateheureVente).split("|")[1]),
            if (vente.tagId?.isNotEmpty ?? false)
              _buildRow("Tag ID", vente.tagId ?? 'N/A'),
            if (vente.tagId?.isNotEmpty ?? false)
              _buildRow("N° Puce", vente.numeroPuce ?? 'N/A'),
            if (vente.tagId?.isNotEmpty ?? false)
              _buildRow("Téléphone", vente.numPhoneClient ?? 'N/A'),
            _buildRow("Nombre", vente.nombre ?? 'N/A'),
            _buildRow("Ligne", vente.typeLigneLibelle ?? 'N/A'),
            _buildRow("Paiement", vente.modePaiement ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Text(
            "$label : ",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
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
