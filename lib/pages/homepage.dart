import 'package:flutter/material.dart';
import 'package:get/get.dart';

// import '../connect/bluetoothble.dart';
// import '../connect/mqtt.dart';
import 'controllerpage.dart';

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => HomePage();
}

class HomePage extends State<Home> {
  // Bluetoothble bluetoothble = Get.put(Bluetoothble());
  // WifiMQTT wifiMQTT = Get.put(WifiMQTT());

  @override
  void initState() {
    super.initState();
    // bluetoothble.scanResults.clear();
    // wifiMQTT.initialMQTT();

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (wifiMQTT.isConnect) {
    //     Get.to(() => const GameControllerPage());
    //   }
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scan Device'),
        centerTitle: true,
        backgroundColor: Colors.green[200],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () async {
                // await bluetoothble.scanDevice();
              },
              child: Text('Scan'),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Obx(
                  () => ListView.separated(
                    itemBuilder: (BuildContext context, int index) {
                      // final device = bluetoothble.scanResults[index];
                      // String deviceName = device.device.platformName;

                      return ListTile(
                        leading: Icon(Icons.bluetooth_audio_outlined),
                        title: Text('Connect Device'),
                        onTap: () async {
                          // await bluetoothble.connectDevice(device.device);
                          Get.to(GameControllerPage());
                        },
                      );
                    },
                    separatorBuilder: (BuildContext context, int index) {
                      return Divider(color: Colors.grey);
                    },
                    // itemCount: bluetoothble.scanResults.length,
                    itemCount: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
