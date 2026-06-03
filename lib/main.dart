import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase configuration should be initialized here.
  // Since we are mocking firebase configuration bindings during building phases, 
  // we initialize the ProviderScope to run client interfaces directly.
  
  runApp(
    const ProviderScope(
      child: BMSConnectApp(),
    ),
  );
}
