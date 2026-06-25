// import 'dart:convert';

class MoveController {
  
  Map<String, dynamic> moveVel = {};
  String jsonString = '';



  Future<void> moveFront(String command) async {
    moveVel = {"v": 0.2, "w": 0.0};
  }

  Future<void> moveStop() async {
    moveVel = {"v": 0.0, "w": 0.0};
  }
}