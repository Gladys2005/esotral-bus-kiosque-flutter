import 'package:esotralticket/controllers/payment_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/models/reclamation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ReclamationListScreen extends StatelessWidget {
  final String clientId; // ID du client à utiliser pour la requête
  final PaymentController reclamationController = Get.find<PaymentController>();

  ReclamationListScreen({super.key, required this.clientId});

  @override
  Widget build(BuildContext context) {
    reclamationController.fetchReclamations(clientId: clientId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste des Réclamations'),
        centerTitle: true,
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Coloors.backgroundColor,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          if (reclamationController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          if (reclamationController.reclamations.isEmpty) {
            return const Center(child: Text("Aucune réclamation trouvée."));
          }
          return ListView.builder(
            itemCount: reclamationController.reclamations.length,
            itemBuilder: (context, index) {
              final reclamation = reclamationController.reclamations[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: ListTile(
                  leading: const Icon(Icons.report, color: Coloors.primaryColor),
                  title: Text('Réclamation: ${reclamation.identifier ?? 'N/A'}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Montant: ${reclamation.montant?.toStringAsFixed(2) ?? 'N/A'} FCFA'),
                      Text('Téléphone: ${reclamation.numeroPhone ?? 'N/A'}'),
                      Text('Date: ${reclamation.dateheure != null ? DateFormat('yyyy-MM-dd HH:mm:ss').format(reclamation.dateheure!) : 'N/A'}'),
                      Text('Action: ${reclamation.typeAction ?? 'N/A'}'),
                      Text('Ligne: ${reclamation.typeLigne ?? 'N/A'}'),
                      Text('Nombre de Tickets: ${reclamation.nombreTickets ?? 0}'),
                    ],
                  ),
                  trailing: _buildStatusChip(reclamation),
                ),
              );
            },
          );
        }),
      ),
    );
  }

  Widget _buildStatusChip(Reclamation reclamation) {
    String status = determineStatus(reclamation);
    Color statusColor;

    switch (status) {
      case 'En Attente':
        statusColor = Colors.orange;
        break;
      case 'Traitée':
        statusColor = Colors.green;
        break;
      case 'Rejetée':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Chip(
      label: Text(status, style: const TextStyle(color: Colors.white)),
      backgroundColor: statusColor,
    );
  }

  String determineStatus(Reclamation reclamation) {
    if (reclamation.dateHeureVerification != null) {
      return 'Traitée';
    } else if (reclamation.dateheureSOS != null) {
      return 'En Attente';
    } else {
      return 'Rejetée';
    }
  }
}
