import 'dart:convert';

class MoveController {
  
  Map<String, dynamic> moveVel = {};
  String jsonString = '';



  Future<void> move(String command) async {
    if(command == 'front') {
      moveVel = {"v": 0.3, "w": 0.0};
      jsonString = jsonEncode(moveVel);
      // 再來要傳送
    }
    else if(command == 'right') {
      moveVel = {"v": 0.0, "w": 0.2};
      jsonString = jsonEncode(moveVel);
      // 再來要傳送
    }
    else if(command == 'left') {
      moveVel = {"v": 0.0, "w": -0.2};
      jsonString = jsonEncode(moveVel);
      // 再來要傳送
    }
    else if(command == 'back') {
      moveVel = {"v": -0.3, "w": 0.0};
      jsonString = jsonEncode(moveVel);
      // 再來要傳送
    }
    else if(command == 'stop') {
      moveVel = {"v": 0.0, "w": 0.0};
      jsonString = jsonEncode(moveVel);
      // 再來要傳送
    }
    else {
      
    }
  }
}