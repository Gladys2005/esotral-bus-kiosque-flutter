import 'package:flutter/services.dart';

class PrinterService {
  static const platform = MethodChannel('esotralticket/print');

  static Future<void> printTicket(
      List<String> tCodes,
      String nomAgent,
      String nomClient,
      String typeTicket,
      String laDate,
      String modePmt) async {
    try {
      await platform.invokeMethod("printTicket", {
        "tCodes": tCodes,
        "nomAgent": nomAgent,
        "nomClient": nomClient,
        "typeTicket": typeTicket,
        "laDate": laDate,
        "modePmt": modePmt
      });
    } on PlatformException catch (e) {
      print("Erreur d'impression : ${e.message}");
    }
  }
}
