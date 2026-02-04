import 'package:flutter/material.dart';
import 'services/local_database_service.dart';
// استيراد ملف الشاشة التي صممناها
import 'screens/timer_screen.dart'; 

void main() async {
  // 1. ضمان تهيئة محرك الفلاتر
  WidgetsFlutterBinding.ensureInitialized();

  // 2. تهيئة قاعدة البيانات قبل تشغيل الواجهة
  try {
    await LocalDatabaseService().init();
  } catch (e) {
    print("Error initializing DB: $e");
  }

  // 3. تشغيل التطبيق
  runApp(const SanadApp());
}

class SanadApp extends StatelessWidget {
  const SanadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // إخفاء شريط Debug المزعج
      title: 'SANAD Project',
      
      // ثيم التطبيق (Dark Mode)
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Arial',
      ),
      
      // هنا التغيير الجوهري: استبدلنا النص بـ TimerScreen
      home: const TimerScreen(), 
    );
  }
}