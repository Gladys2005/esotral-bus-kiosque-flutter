import 'package:esotralticket/controllers/dash_controller.dart';
import 'package:esotralticket/controllers/ticket_valid_controller.dart';
import 'package:esotralticket/models/liste_ticket.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:esotralticket/helpers/coloors.dart';

class TicketValidated extends StatelessWidget {
  final TicketValidController controller = Get.put(TicketValidController());
  final DashController dashController = Get.find<DashController>();
  final storage = GetStorage();

  TicketValidated({super.key}) {
    controller.getTicketValidatedByCourse(
      agentId: storage.read("user_id"),
      courseId: dashController.course.value!.id.toString(),
      missionDetailId:
          dashController.course.value!.missionBusDetailId.toString(),
    );
  }

  Future<void> _onRefresh() async {
    await controller.getTicketValidatedByCourse(
      agentId: storage.read("user_id"),
      courseId: dashController.course.value!.id.toString(),
      missionDetailId:
          dashController.course.value!.missionBusDetailId.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Coloors.primaryColor,
        title: const Text('Liste des Tickets validés'),
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.scans.isEmpty) {
          return const Center(
            child: Text(
              "Aucun ticket validé trouvé.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _onRefresh,
          child: ListView.builder(
            itemCount: controller.scans.length,
            padding: const EdgeInsets.all(16.0),
            itemBuilder: (context, index) {
              final scanDetail = controller.scans[index];
              return ScanCard(scanDetails: scanDetail);
            },
          ),
        );
      }),
    );
  }
}

class ScanCard extends StatelessWidget {
  const ScanCard({
    super.key,
    required this.scanDetails,
  });

  final ScanDetails scanDetails;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Client : ${scanDetails.nom ?? ''} ${scanDetails.prenoms ?? ''}",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            _buildRow(
                "Date Scan",
                formatDateTime(scanDetails.dateheureScan).split("|")[0] ??
                    "-"),
            _buildRow(
                "Heure Scan",
                formatDateTime(scanDetails.dateheureScan).split("|")[1] ??
                    "-"),
            _buildRow("Code QR", scanDetails.codeQr ?? "-"),
            if (scanDetails.tagId != null)
              _buildRow("Tag ID", scanDetails.tagId!),
            if (scanDetails.numeroPuce != null)
              _buildRow("N° Puce", scanDetails.numeroPuce!),
            if (scanDetails.numeroPhone != null)
              _buildRow("Téléphone", scanDetails.numeroPhone!),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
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

    return "$formattedDate $formattedTime"; // Retourne les deux en une seule chaîne séparée par |
  }
}
