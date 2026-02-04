import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../services/local_database_service.dart';
import '../services/motion_sensor_service.dart';

part 'timer_event.dart';
part 'timer_state.dart';

class TimerBloc extends Bloc<TimerEvent, TimerState> {
  // الخدمات
  final LocalDatabaseService _databaseService = LocalDatabaseService();
  final MotionSensorService _sensorService = MotionSensorService();

  // الاشتراكات (Subscriptions)
  StreamSubscription<int>? _tickerSubscription;
  StreamSubscription<bool>? _motionSubscription;

  // متغيرات الجلسة
  int _initialDuration = 0;
  String _currentStudentId = "student_default"; // مؤقتاً

  TimerBloc() : super(const TimerInitial(0, 100)) {
    
    // 1. عند بدء الجلسة
    on<TimerStarted>((event, emit) {
      _initialDuration = event.duration * 60;
      emit(TimerRunInProgress(_initialDuration, 100)); // نبدأ بنزاهة 100%

      // إلغاء أي اشتراكات سابقة لضمان عدم التكرار
      _tickerSubscription?.cancel();
      _motionSubscription?.cancel();

      // أ) تشغيل عداد الوقت
      _tickerSubscription = Stream.periodic(const Duration(seconds: 1), (x) => x).listen((_) {
        add(TimerTicked(duration: state.duration - 1));
      });

      // ب) تشغيل حساس الحركة (مراقبة التشتت) 🚨
      _motionSubscription = _sensorService.distractionStream.listen((isDistracted) {
        if (isDistracted) {
          // نرسل الحدث فقط إذا كان هناك تشتت
          add(TimerDistractionDetected());
        }
      });
    });

    // 2. عند مرور ثانية (Tick)
    on<TimerTicked>((event, emit) {
      if (event.duration > 0) {
        // الحفاظ على نسبة النزاهة الحالية كما هي عند تحديث الوقت
        emit(TimerRunInProgress(event.duration, state.integrityScore));
      } else {
        add(TimerStopped());
      }
    });

    // 3. عند الإيقاف المؤقت
    on<TimerPaused>((event, emit) {
      _tickerSubscription?.pause();
      _motionSubscription?.pause(); // نوقف الحساس أيضاً لتوفير البطارية
      emit(TimerRunPause(state.duration, state.integrityScore));
    });

    // 4. عند الاستئناف
    on<TimerResumed>((event, emit) {
      _tickerSubscription?.resume();
      _motionSubscription?.resume(); // نعيد تشغيل الحساس
      emit(TimerRunInProgress(state.duration, state.integrityScore));
    });

    // 5. حدث اكتشاف التشتت (الذي كان يسبب المشكلة) ✅
    // مكانه الصحيح هنا، داخل الـ Constructor
    on<TimerDistractionDetected>((event, emit) {
      if (state is TimerRunInProgress) {
        // خصم درجة واحدة (يمكنك تعديل الصرامة من هنا)
        double newScore = state.integrityScore - 1.0;
        if (newScore < 0) newScore = 0;

        // إصدار حالة جديدة بالنتيجة المخفضة
        emit(TimerRunInProgress(state.duration, newScore));
      }
    });

    // 6. عند الإنهاء وحفظ الجلسة
    on<TimerStopped>((event, emit) async {
      _tickerSubscription?.cancel();
      _motionSubscription?.cancel(); // إيقاف الحساس نهائياً

      // حساب المدة الفعلية بالدقائق
      int minutesSpent = (_initialDuration - state.duration) ~/ 60;

      if (minutesSpent > 0) {
        await _databaseService.saveSession(
          studentId: _currentStudentId,
          startTime: DateTime.now().subtract(Duration(minutes: minutesSpent)),
          durationMinutes: minutesSpent,
          integrityScore: state.integrityScore,
        );
      }

      emit(const TimerRunComplete());
    });
  }

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    _motionSubscription?.cancel(); // تنظيف الذاكرة
    return super.close();
  }
}