import 'package:esotralticket/controllers/changepassword_controller.dart';
import 'package:esotralticket/helpers/coloors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ChangePasswordScreen extends StatelessWidget {
  final ChangePasswordController controller = Get.put(ChangePasswordController());
  final storage = GetStorage();
  ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Coloors.primaryColor,
        foregroundColor: Coloors.backgroundColor,
        title: const Text("Changer le mot de passe"),
        centerTitle: true,
      ),
      body: Obx(
        () => Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              TextField(
                onChanged: controller.setOldPassword,
                obscureText: !controller.isOldPasswordVisible.value,
                decoration: InputDecoration(
                  labelText: "Ancien mot de passe",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(controller.isOldPasswordVisible.value
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: controller.toggleOldPasswordVisibility,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: controller.setNewPassword,
                obscureText: !controller.isNewPasswordVisible.value,
                decoration: InputDecoration(
                  labelText: "Nouveau mot de passe",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(controller.isNewPasswordVisible.value
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: controller.toggleNewPasswordVisibility,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: controller.setConfirmPassword,
                obscureText: !controller.isConfirmPasswordVisible.value,
                decoration: InputDecoration(
                  labelText: "Confirmer le mot de passe",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(controller.isConfirmPasswordVisible.value
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: controller.toggleConfirmPasswordVisibility,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (controller.errorMessage.isNotEmpty)
                Text(
                  controller.errorMessage.value,
                  style: const TextStyle(color: Colors.red),
                ),
              const Spacer(),
              Obx(() {
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Coloors.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: controller.isLoading.value
                        ? null
                        : () {
                            controller.changePassword(
                              id: storage.read("user_id"), // Remplacez par l'identifiant réel de l'utilisateur
                              oldPassword: controller.oldPassword.value,
                              newPassword: controller.newPassword.value,
                            );
                          },
                    child: controller.isLoading.value
                        ? const CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white),
                          )
                        : const Text(
                            "Changer le mot de passe",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
