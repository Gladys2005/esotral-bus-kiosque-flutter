import 'dart:developer';

import 'package:esotralticket/screens/controls/action_screen.dart';
import 'package:esotralticket/screens/dashboard_screen.dart';
import 'package:esotralticket/screens/kiosques/dash_screen_kiosque.dart';
import 'package:esotralticket/screens/register_device.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../screens/login_screen.dart';

class IntroController extends GetxController{
  var storage = GetStorage();

  @override
  void onInit() {
    super.onInit();
    var busUser = storage.read("user_id");
    var btUser = storage.read("bt_user_id");

    var user = "";
    if(btUser == null && busUser != null){
      user = busUser;
    } else if(btUser != null && busUser == null){
      user = btUser;
    }

    var numDouchette = storage.read('num_douchette');
    var type = storage.read('type');
    log(user.toString());
    log(numDouchette.toString());
    log(type.toString());
    
    Future.delayed(const Duration(seconds: 1), () {

      if(numDouchette == null && user == ""){
        Get.offAll(() => RegisterDevice());
      } else if(numDouchette != null && user == ""){
        Get.offAll(() => const LoginScreen());
      } else if(numDouchette != null && user != ""){
        if(type == '1'){
          Get.offAll(() => DashboardScreen());
        } else if(type == '2'){ 
          Get.offAll(() => ActionScreenControl());
        } else if(type == '4'){
          Get.offAll(() => DashScreenKiosque());
        }
      }
    });
  }
}