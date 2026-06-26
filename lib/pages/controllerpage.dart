import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controller/move.dart';

class GameControllerPage extends StatefulWidget {
  const GameControllerPage({super.key});

  @override
  State<GameControllerPage> createState() => _GameControllerPageState();
}

class _GameControllerPageState extends State<GameControllerPage> {
  MoveController moveController = Get.put(MoveController());

  String currentAction = 'idle';

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void onButtonPressed(String key) {
    setState(() {
      moveController.move(key);
      currentAction = key;
    });

    // 之後這裡可以傳送控制指令
    // 例如：forward / backward / left / right / stop
  }

  void onButtonReleased() {
    setState(() {
      moveController.moveStop();
    });



    // 車子控制建議：放開按鈕就送 STOP
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff111318),
      body: SafeArea(
        child: Stack(
          children: [
            // 背景裝飾
            Center(
              child: Container(
                width: 280,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.black,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'CAR CONTROLLER',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '目前指令：$currentAction',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 左邊方向控制
            Positioned(
              left: 50,
              bottom: 35,
              child: Direction(
                onPressed: onButtonPressed,
                onReleased: onButtonReleased,
              ),
            ),

            // 右邊 AB 按鍵
            Positioned(
              right: 65,
              bottom: 55,
              child: ActionButtons(
                onPressed: onButtonPressed,
                onReleased: onButtonReleased,
              ),
            ),

            // 上方返回鍵
            Positioned(
              top: 12,
              left: 12,
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Direction extends StatefulWidget {
  // 1. 在這裡定義接收外部傳進來的 function
  final void Function(String key) onPressed;
  final VoidCallback onReleased;

  const Direction({
    super.key,
    required this.onPressed,
    required this.onReleased,
  });
  @override
  State<Direction> createState() => DirectionPad();
}

class DirectionPad extends State<Direction> {
  // final void Function(String key) onPressed;
  // final VoidCallback onReleased;

  // const DirectionPad({
  //   super.key,
  //   required this.onPressed,
  //   required this.onReleased,
  // });

  MoveController moveController = Get.put(MoveController());

  Widget controlButton({
    required IconData icon,
    required String command,
  }) {
    return GestureDetector(
      onTapDown: (_) => moveController.move(command),
      onTapUp: (_) => widget.onReleased(),
      onTapCancel: widget.onReleased,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xff2a2f3a),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.grey,
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(
            color: Colors.black,
          ),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 36,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            child: controlButton(
              icon: Icons.keyboard_arrow_up,
              command: 'front',
            ),
          ),
          Positioned(
            left: 0,
            child: controlButton(
              icon: Icons.keyboard_arrow_left,
              command: 'left',
            ),
          ),
          Positioned(
            right: 0,
            child: controlButton(
              icon: Icons.keyboard_arrow_right,
              command: 'right',
            ),
          ),
          Positioned(
            bottom: 0,
            child: controlButton(
              icon: Icons.keyboard_arrow_down,
              command: 'back',
            ),
          ),

          // 中間停止鍵
          GestureDetector(
            // onTapDown: (_) => onPressed('stop'),
            // onTapUp: (_) => onReleased(),
            // onTapCancel: onReleased,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xffc0392b),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey,
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'stop',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ActionButtons extends StatelessWidget {
  final void Function(String key) onPressed;
  final VoidCallback onReleased;

  const ActionButtons({
    super.key,
    required this.onPressed,
    required this.onReleased,
  });

  Widget actionButton({
    required String label,
    required String command,
    required Color color,
    required double size,
  }) {
    return GestureDetector(
      onTapDown: (_) => onPressed(command),
      onTapUp: (_) => onReleased(),
      onTapCancel: onReleased,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.grey,
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(
            color: Colors.cyan,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      height: 150,
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: actionButton(
              label: 'A',
              command: 'A',
              color: const Color(0xff3498db),
              size: 82,
            ),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: actionButton(
              label: 'B',
              command: 'B',
              color: const Color(0xff27ae60),
              size: 82,
            ),
          ),
        ],
      ),
    );
  }
}