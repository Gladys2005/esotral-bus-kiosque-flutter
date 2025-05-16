import 'package:esotralticket/controllers/login_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../helpers/coloors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  static const routeNamed = "/login";

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LoginController controller = Get.put(LoginController(), permanent: true);
  final storage = GetStorage();

  @override
  void initState() {
    super.initState();
    controller.clearInfo();
    controller.getBus();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Obx(
                      () => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Title
                      const Text(
                        "E-SOTRAL",
                        style: TextStyle(
                          fontSize: 30,
                          color: Coloors.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        "Entrez vos identifiants pour vous connecter",
                        style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                      ),
                      const SizedBox(height: 30),

                      // Form fields
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Code Agent field
                          TextField(
                            onChanged: controller.setCodeAgent,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              label: const Text("Code Agent SOTRAL"),
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.email),
                              errorText: controller.errorMessage.value.isEmpty
                                  ? null
                                  : controller.errorMessage.value,
                            ),
                          ),
                          const SizedBox(height: 30),
                          // Password field
                          TextField(
                            onChanged: controller.setPassword,
                            obscureText: !controller.isPasswordVisible.value,
                            decoration: InputDecoration(
                              label: const Text("Mot de passe"),
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.lock),
                              suffixIcon: IconButton(
                                icon: Icon(controller.isPasswordVisible.value
                                    ? Icons.visibility
                                    : Icons.visibility_off),
                                onPressed: controller.togglePasswordVisibility,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Login button
                          SizedBox(
                            height: 50,
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: controller.isLoading.value
                                  ? null
                                  : () async {
                                if (controller.validateInput()) {
                                  await controller.login(
                                    login: controller.codeAgent.value,
                                    password: controller.password.value,
                                    numDouchette:
                                    storage.read('num_douchette') ?? '',
                                  );
                                } else {
                                  Get.snackbar(
                                    "Erreur de validation",
                                    controller.errorMessage.value,
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white,
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Coloors.primaryColor,
                                foregroundColor: Colors.white,
                              ),
                              child: controller.isLoading.value
                                  ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                                  : const Text("Se connecter"),
                            ),
                          ),
                          const SizedBox(height: 60),

                          // Display the Douchette number
                          Center(
                            child:
                            (controller.isLoading.value) ?
                              CircularProgressIndicator() :
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: storage.read('centre_type') == '1'
                                    ? [
                                  // Affichage pour centre_type == '1'
                                  Text(
                                    "Modèle : ${storage.read('modele') ?? 'N/A'}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Coloors.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "Marque : ${storage.read('marque') ?? 'N/A'}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Coloors.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "Immatriculation : ${storage.read('immatriculation') ?? 'N/A'}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Coloors.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "Douchette N°: ${storage.read('num_douchette') ?? 'N/A'}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Coloors.primaryColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ]
                                    : [
                                  // Affichage pour centre_type différent de '1'

                                  Text(
                                    "Kiosque : ${storage.read('nom') ?? 'N/A'}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    "Quartier : ${storage.read('quartier') ?? 'N/A'}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  /*
                                  Text(
                                    "Location : ${storage.read('location') ?? 'N/A'}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  */
                                  Text(
                                    "Douchette N°: ${storage.read('num_douchette') ?? 'N/A'}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
