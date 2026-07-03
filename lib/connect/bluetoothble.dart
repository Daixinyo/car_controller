import 'package:get/get.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:convert'; // 🔴 修正 1：必須引入這個才能使用 utf8.encode

class Bluetoothble extends GetxController {
  RxList<ScanResult> scanResults = <ScanResult>[].obs;
  StreamSubscription? streamSubscription;
  List<String> deviceList = <String>[].obs;
  BluetoothDevice? bluetoothDevice;
  
  // 🔴 修正 2：用來存取發現的所有藍牙服務（改為 List）
  List<BluetoothService> services = []; 
  
  // 🔴 修正 3：宣告你後面有用到、但之前漏掉的特徵值全域變數
  BluetoothCharacteristic? bluetoothCharacteristic;

  @override
  void onInit() {
    super.onInit();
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
        timeout: const Duration(seconds: 15),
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

      device.connectionState.listen((BluetoothConnectionState state) async {
        if (state == BluetoothConnectionState.connected) {
          Get.snackbar(
            'BLE Connect',
            'success!',
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );

          try {
            if (GetPlatform.isAndroid) { // MTU 請求主要針對 Android，iOS 會自動協商
              await Future.delayed(const Duration(milliseconds: 500));
              await device.requestMtu(512);
              Get.snackbar('Success 512', 'Nice', backgroundColor: Colors.green, colorText: Colors.white);
            }
          } catch (e) {
            Get.snackbar('ERROR', '$e', backgroundColor: Colors.red, colorText: Colors.white);
          }
        }

        

        if (state == BluetoothConnectionState.disconnected) {
          bluetoothDevice = null;
          Get.snackbar(
            'BLE Disconnect',
            'fail connect',
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      });
    } catch (e) {
      Get.snackbar('Error', '$e');
    }
  }

  Future<void> disconnectDevice() async {
    if (bluetoothDevice != null) {
      await bluetoothDevice!.disconnect();
    }
  }

  Future<void> transDataToDevice(String message) async {
    if (bluetoothDevice == null) {
      Get.snackbar('Error', '藍牙裝置未連接');
      return;
    }

    List<int>? transMessage; // 💡 修正 4：flutter_blue_plus 的 write 接收的是 List<int>
    
    try {
      // 🔴 修正 5：將返回結果賦值給正確型態的 services 變數
      services = await bluetoothDevice!.discoverServices();
      
      BluetoothCharacteristic? targetChar; // 🔴 修正 6：在區域內宣告 targetChar

      // 尋找目標特徵值
      for (var service in services) {
        for (var characteristic in service.characteristics) {
          // 檢查這個特徵值是否支援「寫入」
          if (characteristic.properties.write ||
              characteristic.properties.writeWithoutResponse) {
            targetChar = characteristic;
            bluetoothCharacteristic = characteristic; // 存入全域變數供後續使用
            break;
          }
        }
        if (targetChar != null) break; // 找到就跳出，不用繼續找了
      }

      // 找到後才傳輸資料
      if (bluetoothCharacteristic != null) {
        transMessage = utf8.encode(message);
        
        await bluetoothCharacteristic!.write(transMessage, withoutResponse: false);
        
      } else {
        Get.snackbar('Error', '找不到可寫入的服務特徵');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        '$e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}