import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/timer_bloc.dart';
import 'history_screen.dart'; // ضروري جداً للانتقال لشاشة السجل

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // الخلفية السوداء (Dark Mode)
      
      // شريط العنوان العلوي
      appBar: AppBar(
        title: const Text("SANAD | سند"),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        // زر الانتقال لسجل الجلسات (موجود في الزاوية)
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            tooltip: "سجل الجلسات",
            onPressed: () {
              // الكود المسؤول عن فتح الشاشة الثانية
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
        ],
      ),

      // جسم الشاشة مربوط بـ BlocProvider ليتمكن من إنشاء الـ Bloc
      body: BlocProvider(
        create: (context) => TimerBloc(),
        child: const _ResponsiveTimerView(),
      ),
    );
  }
}

// ويدجت مسؤولة عن توزيع العناصر حسب حجم الشاشة
class _ResponsiveTimerView extends StatelessWidget {
  const _ResponsiveTimerView();

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder يعطينا أبعاد الشاشة الحالية
    return LayoutBuilder(
      builder: (context, constraints) {
        // حساب حجم الدائرة بذكاء (65% من العرض أو 50% من الارتفاع)
        final double circleSize = constraints.maxWidth < constraints.maxHeight
            ? constraints.maxWidth * 0.65
            : constraints.maxHeight * 0.50;

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // الجزء العلوي: العداد الدائري
              Expanded(
                flex: 3,
                child: Center(
                  child: _BuildCircularTimer(size: circleSize),
                ),
              ),

              // الجزء السفلي: الأزرار
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: BlocBuilder<TimerBloc, TimerState>(
                      builder: (context, state) {
                        return Wrap(
                          spacing: 20,
                          runSpacing: 20,
                          alignment: WrapAlignment.center,
                          children: _buildActionButtons(context, state),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // دالة لتحديد أي الأزرار تظهر حسب حالة العداد
  List<Widget> _buildActionButtons(BuildContext context, TimerState state) {
    final bloc = context.read<TimerBloc>();
    
    // 1. حالة البداية (زر البدء فقط)
    if (state is TimerInitial) {
      return [
        _ActionButton(
          icon: Icons.play_arrow_rounded,
          label: "بدء التركيز (45 د)",
          color: Colors.blueAccent,
          onPressed: () => bloc.add(const TimerStarted(duration: 45)),
        ),
      ];
    }

    // 2. حالة العمل (زر الإيقاف المؤقت + زر الإنهاء)
    if (state is TimerRunInProgress) {
      return [
        _ActionButton(
          icon: Icons.pause_rounded,
          label: "إيقاف مؤقت",
          color: Colors.amber[800]!,
          onPressed: () => bloc.add(TimerPaused()),
        ),
        _ActionButton(
          icon: Icons.stop_rounded,
          label: "إنهاء وحفظ",
          color: Colors.redAccent,
          onPressed: () => bloc.add(TimerStopped()),
        ),
      ];
    }

    // 3. حالة التوقف المؤقت (زر الاستئناف)
    if (state is TimerRunPause) {
      return [
        _ActionButton(
          icon: Icons.play_arrow_rounded,
          label: "استئناف",
          color: Colors.green,
          onPressed: () => bloc.add(TimerResumed()),
        ),
      ];
    }

    // 4. حالة الانتهاء (زر جلسة جديدة)
    if (state is TimerRunComplete) {
      return [
        _ActionButton(
          icon: Icons.refresh_rounded,
          label: "جلسة جديدة",
          color: Colors.blueAccent,
          onPressed: () => bloc.add(const TimerStarted(duration: 45)),
        ),
      ];
    }
    return [];
  }
}

// ويدجت رسم العداد والأنيميشن
class _BuildCircularTimer extends StatelessWidget {
  final double size;
  const _BuildCircularTimer({required this.size});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerBloc, TimerState>(
      // تحسين الأداء: إعادة الرسم فقط عند الضرورة
      buildWhen: (previous, current) => 
          previous.duration != current.duration || 
          previous.integrityScore != current.integrityScore,
      builder: (context, state) {
        
        // حساب الدقائق والثواني لتظهر بشكل 00:00
        final minutes = (state.duration / 60).floor().toString().padLeft(2, '0');
        final seconds = (state.duration % 60).toString().padLeft(2, '0');
        
        // حساب نسبة الاكتمال
        final progress = state is TimerInitial ? 1.0 : state.integrityScore / 100;
        
        // تحديد اللون المستهدف (أخضر أو أحمر)
        final targetColor = state.integrityScore > 80 ? Colors.green : Colors.red;

        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            fit: StackFit.expand,
            children: [
              // 1. الدائرة الخلفية الرمادية
              CircularProgressIndicator(
                value: 1.0,
                strokeWidth: size * 0.08,
                color: Colors.grey[900],
              ),
              
              // 2. الدائرة الملونة المتحركة (تم إصلاح الأنيميشن هنا ✅)
              TweenAnimationBuilder<Color?>(
                duration: const Duration(milliseconds: 500),
                tween: ColorTween(
                  begin: Colors.green, 
                  end: targetColor,
                ),
                builder: (context, color, child) {
                  return CircularProgressIndicator(
                    value: progress,
                    strokeWidth: size * 0.08,
                    strokeCap: StrokeCap.round, // حواف ناعمة
                    color: color,
                  );
                },
              ),

              // 3. النصوص الرقمية في الوسط
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "$minutes:$seconds",
                    style: TextStyle(
                      fontSize: size * 0.22, 
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "النزاهة: ${state.integrityScore.toInt()}%",
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: size * 0.06,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// تصميم الزر الموحد
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 150, minHeight: 50),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label, 
          style: const TextStyle(
            color: Colors.white, 
            fontSize: 16, 
            fontWeight: FontWeight.bold
          )
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 5,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }
}