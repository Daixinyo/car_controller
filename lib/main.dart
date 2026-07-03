import 'package:flutter/material.dart';
import 'package:get/get.dart';

// import 'pages/homepage.dart';
import 'pages/controllerpage.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => MyAppPage();
}

class MyAppPage extends State<MyApp> {
  
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      // home: Home(),
      home: GameControllerPage(),
    );
  } 
}
