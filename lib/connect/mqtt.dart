import 'dart:async';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class WifiMQTT {
  // 監聽器
  StreamSubscription? streamSubscription;
  MqttServerClient? car;
  bool isConnect = false;

  Future<void> initialMQTT() async {
    car = MqttServerClient('10.1.7.82', 'User');
    car!.autoReconnect = true;
    car!.resubscribeOnAutoReconnect = true;
    if (car!.connectionStatus!.state != MqttConnectionState.connected) {
      car!.onConnected = () {
        Get.snackbar(
          '已連線',
          'connected!',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      };
      isConnect = true;
    } else {
      Get.snackbar(
        'Disconnected',
        'no mqtt',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }

    try {
      // print('正在連線至 MQTT Broker...');
      await car!.connect();
    } catch (e) {
      // print('MQTT 連線異常: $e');
      isConnect = false;
      car!.disconnect();
      Get.snackbar(
        '連線失敗',
        '無法連線至 10.1.7.82:1883',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> transDataTest(String message) async {
    final messageBuilder = MqttClientPayloadBuilder();
    messageBuilder.addString(message);
    car!.publishMessage(
      'amr/command',
      MqttQos.atLeastOnce,
      messageBuilder.payload!,
    );
  }
}
