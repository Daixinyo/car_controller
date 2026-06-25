import 'package:get/get.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:async';
import 'package:flutter/material.dart';

class Bluetoothble extends GetxController {
  RxList<ScanResult> scanResults = <ScanResult>[].obs;
  StreamSubscription? streamSubscription;
  List<String> deviceList = <String>[].obs;
  BluetoothDevice? bluetoothDevice;

  @override
  void onInit() {
    super.onInit();
    // 把名稱為UnKnown的拿掉
    streamSubscription = FlutterBluePlus.onScanResults.listen((result) {
      scanResults.value = result.where((r) {
        return r.advertisementData.advName.isNotEmpty ||
            r.device.platformName.isNotEmpty;
      }).toList();
    });
  }

  Future<void> scanDevice() async {
    try {
      scanResults.clear();
      await FlutterBluePlus.startScan(
        timeout: Duration(seconds: 15),
        androidUsesFineLocation: true,
      );
    } catch (e) {
      Get.snackbar(
        'Scan ERROR',
        '$e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
  }

  Future<void> connectDevice(BluetoothDevice device) async {
    try {
      stopScan();

      await device.connect(license: License.nonprofit, autoConnect: false);
      bluetoothDevice = device;

      // 判斷連線狀態
      device.connectionState.listen((BluetoothConnectionState state) async {
        // 連線成功後
        // 加入到車隊
        if (state == BluetoothConnectionState.connected) {
          Get.snackbar('BLE Connect', 'success!', backgroundColor: Colors.green, colorText: Colors.white);
        }

        // 斷線後要做什麼事情
        if (state == BluetoothConnectionState.disconnected) {
          bluetoothDevice = null;
          Get.snackbar('BLE Disconnect', 'fail connect', backgroundColor: Colors.red, colorText: Colors.white);
        }
      });
    } catch (e) {
      Get.snackbar('Error', '$e');
    }
  }

  Future<void> disconnectDevice() async {
    bluetoothDevice!.disconnect();
  }

  Future<void> transDataToDevice(String message) async {
    try {

    } catch(e) {
      Get.snackbar('Error', '$e', backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // Future<void> receiveDataFromDevice() async {
  //   try {
  //     await bluetoothCharacteristic!.setNotifyValue(true);
  //     if (bluetoothCharacteristic != null) {
  //       bluetoothCharacteristic?.onValueReceived.listen((value) {
  //       });
  //     }
  //   } catch (e) {
  //     Get.snackbar('ERROR BLE Receive', '$e');
  //   }
  // }
}
