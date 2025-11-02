import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/auth_wrapper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Initialize Firebase properly for Flutter web/Android
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyBB7cNDK20RmgO42XirSZDGwDEaYVU1pGk",
      authDomain: "university-attendance-9f139.firebaseapp.com",
      projectId: "university-attendance-9f139",
      storageBucket: "university-attendance-9f139.firebasestorage.app",
      messagingSenderId: "94101412507",
      appId: "1:94101412507:web:3910741fb5648e3b7dc43e",
      measurementId: "G-FVRZCQWSDP",
    ),
  );

  runApp(const AttendanceApp());
}

class AttendanceApp extends StatelessWidget {
  const AttendanceApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'University Attendance',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}
  