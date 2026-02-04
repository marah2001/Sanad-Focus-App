part of 'timer_bloc.dart';

abstract class TimerState extends Equatable {
  final int duration; // الوقت المتبقي بالثواني
  final double integrityScore; // نتيجة التركيز الحالية (S)

  const TimerState(this.duration, this.integrityScore);

  @override
  List<Object> get props => [duration, integrityScore];
}

class TimerInitial extends TimerState {
  const TimerInitial(super.duration, super.integrityScore);
}

class TimerRunInProgress extends TimerState {
  const TimerRunInProgress(super.duration, super.integrityScore);
}

class TimerRunPause extends TimerState {
  const TimerRunPause(super.duration, super.integrityScore);
}

class TimerRunComplete extends TimerState {
  const TimerRunComplete() : super(0, 100);
}