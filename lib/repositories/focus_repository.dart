// import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/local_database_service.dart';
import '../models/focus_session.dart';

// هذه الطبقة هي الوسيط في MVVM
class FocusRepository {
  final LocalDatabaseService _localDb;
  
  // نحقن خدمة قاعدة البيانات هنا (Dependency Injection)
  FocusRepository(this._localDb);

  // الوظيفة الأساسية: حفظ الجلسة
  // لاحظي: الـ ViewModel سيستدعي هذه الدالة ولا يهمه أين تذهب البيانات
  Future<void> saveFocusSession({
    required String studentId,
    required int duration,
    required double integrityScore,
  }) async {
    // 1. دائماً وأبداً: الحفظ المحلي أولاً (Local-First Principle)
    // هذا يضمن عدم ضياع البيانات أبداً
    await _localDb.saveSession(
      studentId: studentId,
      startTime: DateTime.now(),
      durationMinutes: duration,
      integrityScore: integrityScore,
    );

    // 2. محاولة المزامنة الخلفية (اختياري في هذه اللحظة)
    // يمكننا استدعاء دالة المزامنة هنا إذا توفر النت
    // await _trySync(); 
  }

  // وظيفة جلب البيانات للواجهة
  List<FocusSession> getHistory() {
    // الـ ViewModel يطلب التاريخ، والريبو يجلبه من المصدر المحلي
    return _localDb.getAllSessions(); 
  }
}