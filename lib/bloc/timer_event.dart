part of 'timer_bloc.dart';

abstract class TimerEvent extends Equatable {
  const TimerEvent();

  @override
  List<Object> get props => [];
}

class TimerStarted extends TimerEvent {
  final int duration; // مدة الجلسة المطلوبة بالدقائق
  const TimerStarted({required this.duration});
}

class TimerTicked extends TimerEvent {
  final int duration; // كم ثانية متبقية؟
  const TimerTicked({required this.duration});
}
class TimerDistractionDetected extends TimerEvent {}
class TimerPaused extends TimerEvent {}

class TimerResumed extends TimerEvent {}

class TimerStopped extends TimerEvent {} // إنهاء وحفظ