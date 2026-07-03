import 'dart:convert';
import 'package:get/get.dart';
import '../connect/mqtt.dart';

class MoveController {
  // 自動初始化並獲取全局唯一的 WifiMQTT 實例
  WifiMQTT wifiMQTT = Get.put(WifiMQTT());

  Map<String, dynamic> moveJsonMap = {};
  String moveString = '';

  // 統一處理所有的移動指令（包括前、後、左、右、停）
  Future<void> move(String command) async {
    if (command == 'front') {
      moveJsonMap = {"v": 0.3, "w": 0.0};
    } else if (command == 'right') {
      moveJsonMap = {"v": 0.0, "w": -0.3};
    } else if (command == 'left') {
      moveJsonMap = {"v": 0.0, "w": 0.3};
    } else if (command == 'back') {
      moveJsonMap = {"v": -0.3, "w": 0.0};
    } else if (command == 'stop') {
      moveJsonMap = {"v": 0.0, "w": 0.0};
    } else {
      // 處理 AB 鍵或其他不屬於移動的指令
      moveJsonMap = {"action": command};
    }

    moveString = jsonEncode(moveJsonMap);
    
    // 透過 MQTT 發送
    // print("App 發送移動封包: $moveString");
    await wifiMQTT.transDataTest(moveString);
  }

  // 🔴 修正：當手指放開按鍵時，必須確實發送 stop 指令給機器人！
  Future<void> moveStop() async {
    // print("按鍵放開：觸發停止");
    // 直接呼叫 move('stop') 確保發出 {"v": 0.0, "w": 0.0}
    Map<String, dynamic> moveJsonMap = {};
    String moveString = '';
    moveJsonMap = {"v": 0.0, "w": 0.0};
    moveString = jsonEncode(moveJsonMap);
    await wifiMQTT.transDataTest(moveString);
    await move('stop');
  }
}