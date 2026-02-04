import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/focus_session.dart'; 

class LocalDatabaseService {
  static const String _boxName = 'sanad_sessions_box';
  
  static final LocalDatabaseService _instance = LocalDatabaseService._internal();
  factory LocalDatabaseService() => _instance;
  LocalDatabaseService._internal();

  Box<FocusSession>? _box;

  Future<void> init() async {
    await Hive.initFlutter();
    
    // سيبقى هذا السطر أحمر اللون حتى تنتهي الخطوة رقم 3.. لا تقلقي
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(FocusSessionAdapter());
    }
    
    _box = await Hive.openBox<FocusSession>(_boxName);
    print("✅ SANAD Database Initialized");
  }

  // الدالة التي كانت ناقصة وتسبب خطأ في Repository
  List<FocusSession> getAllSessions() {
    if (_box == null) return [];
    return _box!.values.toList();
  }

  Future<void> saveSession({
    required String studentId,
    required DateTime startTime,
    required int durationMinutes,
    required double integrityScore,
  }) async {
    if (_box == null) await init();

    final id = const Uuid().v4();
    final endTime = DateTime.now();
    final hash = FocusSession.generateHash(id, studentId, integrityScore, endTime);

    final session = FocusSession(
      id: id,
      studentId: studentId,
      startTime: startTime,
      endTime: endTime,
      durationMinutes: durationMinutes,
      integrityScore: integrityScore,
      dataHash: hash,
    );

    await _box!.put(id, session);
    print("💾 Session Saved: $id");
  }
}