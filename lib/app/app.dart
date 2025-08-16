import 'package:flutter/material.dart';
import 'package:delta_scan/app/router.dart';

class DeltaScanApp extends StatelessWidget {
  const DeltaScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Delta Scan',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
      ),
      routerConfig: createRouter(),
    );
  }
}