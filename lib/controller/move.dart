// import 'dart:convert';

class MoveController {
  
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
    
  }

  Future<void> moveStop() async {
    moveVel = {"v": 0.0, "w": 0.0};
  }
}