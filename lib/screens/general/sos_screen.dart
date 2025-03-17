import 'package:esotralticket/controllers/payment_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class SosScreen extends StatelessWidget {
  SosScreen({super.key, required this.clientId});
  final String clientId;

  final PaymentController paymentController = Get.find<PaymentController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        centerTitle: true,
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Coloors.backgroundColor,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          if (paymentController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (paymentController.payments.isEmpty) {
            return const Center(child: Text("Aucune transaction trouvée."));
          }

          return ListView.builder(
            itemCount: paymentController.payments.length,
            itemBuilder: (context, index) {
              final payment = paymentController.payments[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: ListTile(
                  leading: const Icon(Icons.receipt_long, color: Coloors.primaryColor),
                  title: Text('Transaction: ${payment.identifier ?? 'N/A'}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Montant: ${payment.montant?.toStringAsFixed(2) ?? 'N/A'} FCFA'),
                      Text('Téléphone: ${payment.numeroPhone ?? 'N/A'}'),
                      Text('Date: ${payment.dateHeure != null ? DateFormat('yyyy-MM-dd HH:mm:ss').format(payment.dateHeure!) : 'N/A'}'),
                      Text('Action: ${payment.typeAction ?? 'N/A'}'),
                      Text('Ligne: ${payment.typeLigne ?? 'N/A'}'),
                      Text('Nombre de Tickets: ${payment.nombreTickets ?? 0}'),
                    ],
                  ),
                  trailing: ElevatedButton(
                    onPressed: () {
                      paymentController.sendSos(identifier: payment.identifier!, amount: payment.montant!.toString(), numeroTelephone: payment.numeroPhone!);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                    ),
                    child: const Text('Réclamer'),
                  ),
                ),
              );
            },
          );
        }),
      ),

    );
  }
}