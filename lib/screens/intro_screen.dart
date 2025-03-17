
import 'package:esotralticket/controllers/intro_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../helpers/coloors.dart';

class IntroScreen extends StatelessWidget {
  IntroScreen({super.key});
  static const routeNamed = "/intro";
  var controller = Get.put(IntroController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
          child: const Center(
            child:
            Text(
              "E-SOTRAL TICKET",
              style: TextStyle(color: Coloors.primaryColor, fontSize: 30, fontWeight: FontWeight.bold),
            ),
          ),
        )
    );
  }
}
