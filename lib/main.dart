import 'package:esotralticket/helpers/routers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:volume_controller/volume_controller.dart';


Future<void> main() async {
  await GetStorage.init();
   WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]).then((_) {
    runApp(const MyApp());
  }); 
}
 
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'E-Sotral Ticket',
      debugShowCheckedModeBanner: false,
      getPages: ESotralRouter.pages, 
      initialRoute: ESotralRouter.initialRoute,                                                                                                                                                                 
      theme: ThemeData(
        
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Lato',
      ),
    );
  }
}
