import 'dart:convert';
import 'package:get/get.dart';
import '../connect/bluetoothble.dart';

class MoveController {
  Bluetoothble bluetoothble = Get.put(Bluetoothble());


  Map<String, dynamic> moveVel = {};
  String jsonString = '';



  Future<void> move(String command) async {
    if(command == 'front') {
      moveVel = {"v": 0.2, "w": 0.0};
    }

    else if(command == 'right') {
      moveVel = {"v": 0.0, "w": 0.2};
    }

    else if(command == 'left') {
      moveVel = {"v": 0.0, "w": -0.2};
    }

    else if(command == 'back') {
      moveVel = {"v": -0.2, "w": 0.0};
    }
    else {

    }
    jsonString = jsonEncode(moveVel);
    await bluetoothble.transDataToDevice(jsonString);
    
  }

  Future<void> moveStop() async {
    moveVel = {"v": 0.0, "w": 0.0};
    jsonString = jsonEncode(moveVel);
    await bluetoothble.transDataToDevice(jsonString);
  }
}