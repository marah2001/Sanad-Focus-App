import 'package:hive/hive.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
part 'focus_session.g.dart';


// هذا السطر ضروري لكي يقوم Hive بتوليد الكود تلقائياً
// part 'focus_session.g.dart'; 

@HiveType(typeId: 0) // نعطي هذا الكلاس رقم تعريف 0
class FocusSession extends HiveObject {
  
  @HiveField(0)
  final String id; // UUID فريد

  @HiveField(1)
  final String studentId;

  @HiveField(2)
  final DateTime startTime;

  @HiveField(3)
  final DateTime endTime;

  @HiveField(4)
  final int durationMinutes;

  @HiveField(5)
  final double integrityScore; // نتيجة خوارزمية إثبات الجهد (S)

  @HiveField(6)
  final String dataHash; // التوقيع الأمني لمنع التزوير

  @HiveField(7)
  bool isSynced; // هل تم رفعه للسيرفر؟ (Local-First Sync Flag)

  @HiveField(8)
  List<String> motionLogs; // عينة من سجلات الحركة (للتدقيق اللاحق)

  FocusSession({
    required this.id,
    required this.studentId,
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
    required this.integrityScore,
    required this.dataHash,
    this.isSynced = false,
    this.motionLogs = const [],
  });

  // دالة مساعدة للتحقق من سلامة البيانات (هل تلاعب أحد بالملف؟)
  bool isValid() {
    final computedHash = generateHash(id, studentId, integrityScore, endTime);
    return computedHash == dataHash;
  }

  // دالة ثابتة لتوليد التشفير (نستخدمها عند الإنشاء وعند التحقق)
  static String generateHash(String id, String sid, double score, DateTime end) {
    // ندمج البيانات الحساسة ونشفرها بـ SHA256
    final rawData = '$id-$sid-$score-${end.toIso8601String()}-SANAD_SECRET';
    return sha256.convert(utf8.encode(rawData)).toString();
  }
}