import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // لتنسيق التاريخ
import '../services/local_database_service.dart';
import '../models/focus_session.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final LocalDatabaseService _dbService = LocalDatabaseService();
  
  // FutureBuilder: أداة رائعة لجلب البيانات وعرضها (loading -> data)
  late Future<List<FocusSession>> _sessionsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      // هنا نطلب البيانات من السيرفس التي بنيناها سابقاً
      _sessionsFuture = Future.value(_dbService.getAllSessions());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("سجل الجلسات"),
        backgroundColor: Colors.black,
        actions: [
          // زر تحديث لتنشيط القائمة
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          )
        ],
      ),
      body: FutureBuilder<List<FocusSession>>(
        future: _sessionsFuture,
        builder: (context, snapshot) {
          // 1. حالة التحميل
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          // 2. حالة الخطأ
          if (snapshot.hasError) {
            return Center(child: Text("خطأ: ${snapshot.error}", style: const TextStyle(color: Colors.white)));
          }

          // 3. حالة البيانات فارغة
          final sessions = snapshot.data ?? [];
          if (sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_toggle_off, size: 80, color: Colors.grey[800]),
                  const SizedBox(height: 10),
                  const Text("لا يوجد جلسات مسجلة بعد", style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          // 4. عرض القائمة
          return ListView.builder(
            itemCount: sessions.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final session = sessions[index];
              return _buildSessionCard(session);
            },
          );
        },
      ),
    );
  }

  Widget _buildSessionCard(FocusSession session) {
    // تحديد لون البطاقة حسب النزاهة
    final isGood = session.integrityScore > 80;
    final color = isGood ? Colors.green : Colors.red;

    return Card(
      color: Colors.grey[900],
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.5), width: 1), // إطار ملون
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        // الأيقونة اليسرى: توضح الحالة (ممتاز / غش)
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(
            isGood ? Icons.check : Icons.warning_amber_rounded,
            color: color,
          ),
        ),
        // العنوان: التاريخ والوقت
        title: Text(
          DateFormat('yyyy-MM-dd | hh:mm a').format(session.startTime),
          style: const TextStyle(
            color: Colors.white, 
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        // العنوان الفرعي: المدة والنتيجة
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Row(
            children: [
              Icon(Icons.timer, size: 14, color: Colors.grey[400]),
              const SizedBox(width: 4),
              Text("${session.durationMinutes} دقيقة", style: TextStyle(color: Colors.grey[400])),
              const Spacer(),
              Text(
                "النزاهة: ${session.integrityScore.toInt()}%",
                style: TextStyle(
                  color: color, 
                  fontWeight: FontWeight.bold
                ),
              ),
            ],
          ),
        ),
        // الأيقونة اليمنى: حالة المزامنة (Offline/Online)
        trailing: Tooltip(
          message: session.isSynced ? "تم الرفع للسيرفر" : "محفوظ محلياً فقط",
          child: Icon(
            session.isSynced ? Icons.cloud_done : Icons.cloud_off,
            color: session.isSynced ? Colors.blue : Colors.grey,
            size: 20,
          ),
        ),
      ),
    );
  }
}