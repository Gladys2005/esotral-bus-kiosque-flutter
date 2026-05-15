import 'dart:async';
import 'dart:developer';
import 'package:esotralticket/controllers/dash_kiosque_controller.dart';
import 'package:esotralticket/controllers/vente_kiosque_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/models/client.dart';
import 'package:esotralticket/models/typeLigne.dart';
import 'package:esotralticket/screens/general/check_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class VenteKiosqueScreen extends StatefulWidget {
  const VenteKiosqueScreen({super.key});

  @override
  _VenteKiosqueScreenState createState() => _VenteKiosqueScreenState();
}

class _VenteKiosqueScreenState extends State<VenteKiosqueScreen> {
  final VenteKiosqueController venteController = Get.put(VenteKiosqueController());
  final DashKiosqueController dashController = Get.find<DashKiosqueController>();
  final StreamController<String> _nfcStreamController =
      StreamController<String>.broadcast();
  final storage = GetStorage();
  final qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? qrController;
   bool useQRScanner = false;
  bool isCameraPaused = false;
  bool _isRunning = true; 

  @override
  void initState() {
    super.initState();
    _startNFCStream();
    venteController.nbreUtiliser.value = 0;
  }

  @override
  void dispose() {
    _isRunning = false;
    _nfcStreamController.close(); // Fermer le xstream pour éviter les fuites
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Controllers for TextFields to manage their states
    final nombreTicketsController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Vente de Tickets"),
        centerTitle: true,
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Coloors.backgroundColor,
        actions: [
          IconButton(onPressed: () => Get.to(const CheckClientScreen()), icon: const Icon(Icons.search)),
        ],
      ),
      body: Obx(() {
        if (venteController.isLoading.value &&
            venteController.availableLignes.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // NFC Tag Display
                  venteController.tagId.value != ""
                      ? const Text(
                          "Tag NFC détecté",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        )
                      : const Text(""),
                  // ignore: unnecessary_null_comparison
                  venteController.tagId.value != "" 
    ? (venteController.client.value.id != null 
        ? Text(
            "Client : ${venteController.client.value.nom} ${venteController.client.value.prenoms}",
            style: const TextStyle(
              fontSize: 16,
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          )
        : (venteController.isLoading.value 
            ? const Text(
                "Chargement des données du client...",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              )
            : const Text(
                "Client non identifié",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              )))
    : const Text(""),


                  // Type de ligne
                  const Text(
                    "Type de ligne",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  DropdownButtonFormField<TypeLigne>(
                    value: venteController.selectedLigne.value,
                    hint: const Text('Sélectionner une ligne'),
                    items:
                        venteController.availableLignes.map((TypeLigne ligne) {
                      return DropdownMenuItem<TypeLigne>(
                        value: ligne,
                        child: Text(ligne.libelle),
                      );
                    }).toList(),
                    onChanged: (TypeLigne? value) {
                      venteController.selectedLigne.value = value;
                      venteController.requestStatus.value = '';
                    },
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Montant du ticket
                  Obx(() {
                    final tarifCourse =
                        venteController.selectedLigne.value?.tarifCourse ?? "0";
                    return Text(
                      "Montant du ticket: $tarifCourse F",
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    );
                  }),
                  const SizedBox(height: 20),

                  // Type de ticket
                  const Text(
                    "Type de ticket",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Obx(() {
                    return Row(
                      children: ['Imprimé', 'Numérique'].map((String type) {
                        return Expanded(
                          child: RadioListTile<String>(
                            title: Text(type),
                            value: type,
                            groupValue:
                                venteController.selectedTypeTicket.value,
                            onChanged: (value) {
                              if (value != null) {
                                venteController.updateSelectedTypeTicket(value);
                                if (value == "Imprimé") {
                                  venteController.tagId.value = "";
                                  venteController.client.value = Client();
                                  venteController.numeroTelephone.value = "";
                                }
                              }
                            },
                          ),
                        );
                      }).toList(),
                    );
                  }),

                  const SizedBox(height: 20),

                  // Nombre de tickets
                  const Text(
                    "Nombre de tickets",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextField(
                    controller: nombreTicketsController
                      ..text = venteController.nombreTickets.value.toString(),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Nombre de tickets',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    ),
                    onChanged: (value) {
                      final parsedValue = int.tryParse(value) ?? 0;
                      venteController.updateNombreTickets(parsedValue);
                    },
                  ),
                  const SizedBox(height: 10),

                  // Montant total
                  Obx(() {
                    final tarifCourse = double.tryParse(
                            venteController.selectedLigne.value?.tarifCourse ??
                                "0") ??
                        0.0;
                    final total =
                        tarifCourse * venteController.nombreTickets.value;
                    return Text(
                      "Montant total: ${total.toInt()} F",
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    );
                  }),
                  const SizedBox(height: 20),

                  // Moyen de paiement
                  const Text(
                    "Moyen de paiement",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: ['Flooz/TMoney', 'Espèces'].map((String moyen) {
                      return Expanded(
                        child: RadioListTile<String>(
                          title: Text(moyen),
                          value: moyen,
                          groupValue:
                              venteController.selectedMoyenPaiement.value,
                          onChanged:
                              venteController.updateSelectedMoyenPaiement,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Numéro de téléphone (conditional)
                  if (venteController.selectedMoyenPaiement.value != 'Espèces')
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Numéro de téléphone",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        TextField(
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            hintText: 'Numéro de téléphone',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                          ),
                          onChanged: (value){
                            venteController.numeroTelephone.value = value;
                          }
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),

                  // Nombre à utiliser
                  const SizedBox(height: 20),

                  // Status messages
                  Obx(() {
                    if (venteController.requestStatus.value.isNotEmpty) {
                      return Text(
                        venteController.requestStatus.value,
                        style: TextStyle(
                          color: venteController.requestStatus.value
                                  .contains("succès")
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                  const SizedBox(height: 10),

                  Switch(
                    value: venteController.useScan.value,
                    activeColor: Colors.red,
                    onChanged: (bool value) {
                      venteController.useScan.value = value;
                    },
                  ),

                  Obx(() {
                    if(venteController.useScan.value){
                      return _buildQRScanner();
                    }
                    return Container();
                  }),

                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: <Widget>[
                      ElevatedButton(
                        onPressed: venteController.nouvelleVente,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Coloors.primaryColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 15),
                        ),
                        child: const Text(
                          "Nouvelle vente",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: venteController.isLoading.value ||
                                !venteController.statusForm()
                            ? null
                            : () {
                                
                                venteController.vendreTicket(
                                  context: context,
                                  agentId: storage.read('bt_user_id') ?? '',
                                  missionDetailId:
                                      dashController.firstMissionData.value?.id ??
                                          '',
                                  courseId: '',
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: venteController.isLoading.value
                              ? Colors.grey
                              : Coloors.primaryColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 15),
                        ),
                        child: venteController.isLoading.value
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text(
                                "Valider",
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                      ElevatedButton(
                        onPressed:(){
                          if(venteController.lastPrintedUUIDs.isNotEmpty){
                            venteController.reimprimerTicket();
                          } else {
                            return;
                          }},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Coloors.primaryColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 15),
                        ),
                        child: const Text(
                          "Réimprimer",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildQRScanner() {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: 300,
      child: GestureDetector(
        onTap: () => setState(() => isCameraPaused = false),
        child: Stack(
          children: [
            QRView(key: qrKey, onQRViewCreated: _onQRViewCreated),
            if (isCameraPaused)
              const Center(
                  child: Text("Toucher pour reprendre",
                      style: TextStyle(color: Colors.white))),
          ],
        ),
      ),
    );
  }

  void _onQRViewCreated(QRViewController qrController) {
    this.qrController = qrController;
    qrController.scannedDataStream.listen((scanData) {
      if (scanData.code != null) {
        if (!mounted) return;
        final thePrefix = "http://85.31.239.158:9090/qr_code/";
        scanData.code!.replaceAll(thePrefix, "");
        setState(() => isCameraPaused = true);
        
        // Vérifier si le code QR correspond à une puce déjà connue
        if (venteController.tagId.value == scanData.code) {
          Fluttertoast.showToast(msg: "Puce déjà scannée !");
          return;
        }

        Fluttertoast.showToast(msg: "QR Code détecté : ${scanData.code}");
        dashController.checkUserDetailsByQr(scanData.code!);
      }
    });
  }


Future<void> _startNFCStream() async {
  _isRunning = true;

  try {
    var availability = await FlutterNfcKit.nfcAvailability;
    if (availability != NFCAvailability.available) {
      Fluttertoast.showToast(msg: "NFC non disponible sur cet appareil");
      return;
    }

    while (_isRunning) { 
      await Future.delayed(Duration.zero);

      try {
        var tag = await FlutterNfcKit.poll(
          timeout: const Duration(seconds: 5), 
        );

        if (!_isRunning) return; 

        // 🛑 Éviter le double scan immédiat
        if (venteController.tagId.value == tag.id) {
          Fluttertoast.showToast(msg: "Puce déjà scannée !");
          await Future.delayed(const Duration(seconds: 1)); // ⏳ Petite pause
          continue; 
        }

        // ✅ Stocker et traiter le tag scanné
        venteController.tagId.value = tag.id;
        venteController.selectedTypeTicket.value = "Numérique";

        String formattedTagId = venteController.formatStringWithSpaces(tag.id, 2);
        await venteController.checkUserDetails(formattedTagId);

        await Future.delayed(const Duration(milliseconds: 500)); 
      } catch (e) {
        if (!_isRunning) return; 
        log("Erreur NFC : $e");
      }
    }
  } catch (e) {
    log("Erreur NFC générale : $e");
  }
}

}
