import 'dart:developer';
import 'package:esotralticket/controllers/kiosque/liaison_puce_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:esotralticket/controllers/dash_kiosque_controller.dart';
import 'package:esotralticket/models/typeLigne.dart';
import 'package:intl/intl.dart';


class NewPuceKiosqueScreen extends StatefulWidget {
  const NewPuceKiosqueScreen({super.key});

  @override
  _NewPuceKiosqueScreenState createState() => _NewPuceKiosqueScreenState();
}


class _NewPuceKiosqueScreenState extends State<NewPuceKiosqueScreen> {
  final DashKiosqueController controller = Get.find<DashKiosqueController>();
  final LiaisonPuceController puceController = Get.put(LiaisonPuceController());
  final qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? qrController;
  bool _isRunning = true;

  final phoneController = TextEditingController();
  final nameController = TextEditingController();
  final surnameController = TextEditingController();
  final paymentIdController = TextEditingController();
  final expiryDateController = TextEditingController();
  final storage = GetStorage();
  DateTime? minExpiryDate;
  DateTime? maxExpiryDate;

  bool useQRScanner = false;
  bool isCameraPaused = false;
  bool isFormValid = false;

  @override
  void initState() {
    super.initState();
    _observeClientChanges();
    _addFormListeners();
    _startNFCStream();
  }

  void _observeClientChanges() {
    ever(controller.client, (client) {
      if (client != null) {
        if (!mounted) return;
        setState(() {
          phoneController.text = client.numeroPhone ?? '';
          nameController.text = client.nom ?? '';
          surnameController.text = client.prenoms ?? '';
          paymentIdController.text = client.numeroCarteEtudiant ?? '';
          expiryDateController.text = client.dateExpiration ?? '';
        });
      }
    });
  }

  void _addFormListeners() {
    for (var controller in [
      phoneController,
      nameController,
      surnameController,
      paymentIdController,
      expiryDateController
    ]) {
      controller.addListener(_validateForm);
    }

    phoneController.addListener(() async {
      if (phoneController.text.length == 8) {
        bool isPhoneAvailable = await puceController.getUserInfoByPhone(numeroPhone: phoneController.text, tagId: controller.tagId.value);
        log("${controller.fromQr.value}");
        if (isPhoneAvailable == true && controller.fromQr.value == false) {
          _showPhoneExistsDialog();
        }
      }
    });
  }

  void _validateForm() {
    if (!mounted) return;
    setState(() {
      isFormValid = phoneController.text.isNotEmpty &&
          nameController.text.isNotEmpty &&
          surnameController.text.isNotEmpty &&
          controller.tagId.value.isNotEmpty &&
          (!_isEstudiantine() ||
              (paymentIdController.text.isNotEmpty &&
                  expiryDateController.text.isNotEmpty));
    });
  }

  void _showPhoneExistsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Numéro de téléphone existant"),
          content: Text("Le numéro de téléphone appartient à un autre utilisateur."),
          actions: [
            
            TextButton(
              child: const Text("OK"),
              onPressed: () {
                phoneController.text = "";
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Coloors.primaryColor,
        title: const Text('Nouveau Client Puce SOTRAL'),
        centerTitle: true,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        return SingleChildScrollView(
          child: SizedBox(
            width: double.infinity,
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() {
                      if(controller.newTag.value == "0"){
                        return Text("Puce non activée", style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red));
                      }
                        return Text("TAG ID Puce : ${controller.newTag}",
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87));
                      }
                    ),
                    _buildDropdownField(
                      label: "Profil",
                      value: controller.selectedLigne.value,
                      items: controller.availableLignes,
                      onChanged: (value) {
                        controller.selectedLigne.value = value!;
                        if (!_isEstudiantine()) {
                          paymentIdController.clear();
                          expiryDateController.clear();
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField("N° Phone", phoneController, keyboardType: TextInputType.phone),
                    _buildTextField("Nom", nameController, capitalization: TextCapitalization.sentences),
                    _buildTextField("Prénoms", surnameController, capitalization: TextCapitalization.sentences),
                    if (_isEstudiantine()) _buildStudentFields(),
                    const SizedBox(height: 16),
                    if (useQRScanner) _buildQRScanner(),
                    const SizedBox(height: 16),
                    _buildActionButtons(),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  void _resetForm() {
    if (!mounted) return;
    setState(() {
      phoneController.clear();
      nameController.clear();
      surnameController.clear();
      paymentIdController.clear();
      expiryDateController.clear();
      controller.tagId.value = "";
      controller.newTag.value = "";
      controller.client.value = null;
      isFormValid = false;
    });
  }

  Widget _buildActionButtons() {
    return Obx(() {
      final isEditMode = controller.client.value?.id != null;
      final isValid = phoneController.text.isNotEmpty &&
          nameController.text.isNotEmpty &&
          surnameController.text.isNotEmpty &&
          controller.tagId.value.isNotEmpty &&
          (!_isEstudiantine() ||
              (paymentIdController.text.isNotEmpty &&
                  expiryDateController.text.isNotEmpty));

      return Row(
        children: [
          _buildButton(
            label: "Annuler",
            onPressed: () => Navigator.pop(context),
            backgroundColor: Colors.white,
            textColor: Coloors.primaryColor,
          ),
          const SizedBox(width: 8),
          _buildButton(
            label: isEditMode ? "Modifier" : "Enregistrer",
            onPressed: isValid
                ? () => isEditMode ? updateClient() : saveClient()
                : null,
            backgroundColor:
                isValid ? Coloors.primaryColor : Colors.grey.shade400,
          ),
          const SizedBox(width: 8),
          _buildButton(
            label: "Scanner QR",
            onPressed: () => setState(() => useQRScanner = !useQRScanner),
          ),
        ],
      );
    });
  }

  void updateClient() {
    puceController.setInfosClientByPuce(
      kiosqueId: controller.kiosque.value?.id ?? '',
      phone: phoneController.text,
      nom: nameController.text,
      prenoms: surnameController.text,
      tagId: controller.tagId.value,
      numeroCarteEtudiant: paymentIdController.text,
      dateExpiration: expiryDateController.text,
      anneeAcademique:
          "${_getCurrentAcademicYear()} - ${_getCurrentAcademicYear() + 1}",
      agentId: storage.read('bt_user_id'),
      missionKiosqueDetailId: controller.firstMissionData.value?.id ?? '',
    ).then((value) {
      if(value == true){
        controller.newTag.value = "";
        _resetForm();
      } else {
        Fluttertoast.showToast(msg: "Erreur lors de la modification des informations du client.");
      }
    });
  }

  String formatDate(String date) {
  List<String> parts = date.split('/');
  if (parts.length == 3) {
    return '${parts[2]}-${parts[1]}-${parts[0]}';
  } else {
    throw FormatException("Invalid date format");
  }
}

  void saveClient() {
    puceController.saveClient(
      kiosqueId: controller.kiosque.value?.id ?? '',
      phone: phoneController.text,
      nom: nameController.text,
      prenoms: surnameController.text,
      tagId: controller.tagId.value,
      numeroCarteEtudiant: paymentIdController.text,
      dateExpiration: formatDate(expiryDateController.text),
      anneeAcademique:
          "${_getCurrentAcademicYear()} - ${_getCurrentAcademicYear() + 1}",
      agentId: storage.read('bt_user_id'),
      missionKiosqueDetailId: controller.firstMissionData.value?.id ?? '',
    ).then((value) {
      if(value == true){
        controller.newTag.value = "";
        _resetForm();
      } else {
        Fluttertoast.showToast(msg: "Erreur lors de l'enregistrement des informations du client.");
      }
    });
  }

  Widget _buildButton({
    required String label,
    required VoidCallback? onPressed,
    Color backgroundColor = Coloors.primaryColor,
    Color textColor = Colors.white,
  }) {
    return Expanded(
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
        child: Text(label),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required TypeLigne? value,
    required List<TypeLigne> items,
    required ValueChanged<TypeLigne?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<TypeLigne>(
        value: value,
        items: items
            .map((ligne) =>
                DropdownMenuItem(value: ligne, child: Text(ligne.libelle)))
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        ),
      ),
    );
  }

  bool _isEstudiantine() =>
      controller.selectedLigne.value?.libelle == "Estudiantine";

  Widget _buildStudentFields() {
    final currentAcademicYear = _getCurrentAcademicYear();

    return Column(
      children: [
        _buildTextField("N° Identifiant de Paiement", paymentIdController),
        DropdownButtonFormField<int>(
  value: currentAcademicYear,
  items: _buildAcademicYearItems(),
  onChanged: (value) {
    if (value != null) {
      // Définir la date d'expiration minimale et maximale
      final minDate = DateTime(value, 9, 30); // 30/09/YYYY
      final maxDate = DateTime(value + 1, 9, 30); // 30/09/YYYY+1

      // Initialiser avec la date maximale par défaut
      expiryDateController.text =
          "${maxDate.day.toString().padLeft(2, '0')}/"
          "${maxDate.month.toString().padLeft(2, '0')}/"
          "${maxDate.year}";

      // Mettre à jour les limites pour le sélecteur de date
      setState(() {
        minExpiryDate = minDate;
        maxExpiryDate = maxDate;
      });
    }
  },
  decoration: InputDecoration(
    labelText: "Année Académique",
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
  ),
),
        const SizedBox(height: 16),
        TextFormField(
  controller: expiryDateController,
  readOnly: true, // Empêche l'entrée manuelle
  decoration: InputDecoration(
    labelText: "Date d'expiration",
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
    suffixIcon: Icon(Icons.calendar_today),
  ),
  onTap: () async {
    if (minExpiryDate != null && maxExpiryDate != null) {
      DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: maxExpiryDate!, // Par défaut la date max
        firstDate: minExpiryDate!, // Minimum : 30/09/YYYY
        lastDate: maxExpiryDate!, // Maximum : 30/09/YYYY+1
      );

      if (pickedDate != null) {
        expiryDateController.text =
            "${pickedDate.day.toString().padLeft(2, '0')}/"
            "${pickedDate.month.toString().padLeft(2, '0')}/"
            "${pickedDate.year}";
      }
    }
  },
),
        
      ],
    );
  }

  Widget _buildDateField(String label, TextEditingController controller) {
    return GestureDetector(
      onTap: () async {
        final selectedDate = await _selectDate(context, controller.text);
        if (selectedDate != null) {
          final formattedDate = DateFormat('yyyy/MM/dd').format(selectedDate);
          controller.text = formattedDate;
        }
      },
      child: AbsorbPointer(
        child: TextField(
          controller: controller,
          readOnly: true,
          decoration: InputDecoration(
            labelText: label,
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
            suffixIcon: const Icon(Icons.calendar_today),
          ),
        ),
      ),
    );
  }

  Future<DateTime?> _selectDate(
      BuildContext context, String initialDateText) async {
    DateTime initialDate = DateTime.now();
    if (initialDateText.isNotEmpty) {
      try {
        initialDate = DateFormat('yyyy-MM-dd').parse(initialDateText);
      } catch (e) {
        log("Invalid date format: $e");
      }
    }

    return showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
  }

  int _getCurrentAcademicYear() {
    final now = DateTime.now();
    return now.month < 8 ? now.year - 1 : now.year;
  }

  List<DropdownMenuItem<int>> _buildAcademicYearItems() {
    const startYear = 2024; // Année de début
    final currentYear = DateTime.now().year + 1; // Année actuelle +1

    return List.generate(
      currentYear -
          startYear +
          1, // Génère des années entre startYear et currentYear
      (index) {
        final year = startYear + index;
        return DropdownMenuItem(
          value: year,
          child: Text('$year - ${year + 1}'), // Format académique
        );
      },
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text,
      bool readOnly = false, TextCapitalization capitalization = TextCapitalization.none}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: capitalization,
        readOnly: readOnly,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        ),
      ),
    );
  }

  Widget _buildQRScanner() {
    return Container(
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
        setState(() => isCameraPaused = true);
        
        // Vérifier si le code QR correspond à une puce déjà connue
        if (controller.tagId.value == scanData.code) {
          Fluttertoast.showToast(msg: "Puce déjà scannée !");
          return;
        }

        Fluttertoast.showToast(msg: "QR Code détecté : ${scanData.code}");
        controller.checkUserDetailsByQr(scanData.code!);
      }
    });
  }

  void _startNFCStream() async {
    _isRunning = true; // ✅ Active la boucle de scan

    try {
      var availability = await FlutterNfcKit.nfcAvailability;
      if (availability != NFCAvailability.available) {
        Fluttertoast.showToast(msg: "NFC non disponible sur cet appareil");
        return;
      }

      while (_isRunning) {
        await Future.delayed(Duration.zero);

        try {
          var tag =
              await FlutterNfcKit.poll(timeout: const Duration(seconds: 5));

          if (!_isRunning) return;

          puceController.getPuceByTagId(tagId: controller.formatStringWithSpaces(tag.id, 2)).then((value){
            if(value == false){
              controller.newTag.value = "0";
              return;
        }});

          if (controller.tagId.value == tag.id) {
            Fluttertoast.showToast(msg: "Puce déjà scannée !");
            await Future.delayed(const Duration(seconds: 1));
            continue;
          }

          controller.tagId.value = tag.id;
          String formattedTagId = controller.formatStringWithSpaces(tag.id, 2);
          controller.newTag.value = formattedTagId;
          controller.checkUserDetails(formattedTagId);

          await Future.delayed(
              const Duration(milliseconds: 500)); 
        } catch (e) {
          if (!_isRunning) return; // 🛑 Stop immédiat si on quitte la page
          log("Erreur NFC : $e");
        }
      }
    } catch (e) {
      log("Erreur générale NFC : $e");
    }
  }

  @override
  void dispose() {
    qrController?.dispose();
    _isRunning = false; // Arrête la boucle de scan NFC
    controller.tagId.value = "";
    controller.client.value = null;
    controller.newTag.value = "";
    super.dispose();
  }

  
}
