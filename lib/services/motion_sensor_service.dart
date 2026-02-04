import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

class MotionSensorService {
  StreamSubscription? _subscription;
  
  // هذه القيمة تمثل "العتبة" (Threshold)
  // إذا زادت الحركة عنها، نعتبر الطالب مشتتاً
  final double _distractionThreshold = 1.5; 

  // دالة لبدء المراقبة، تعيد Stream يخبرنا هل الطالب "يغش" أم لا
  Stream<bool> get distractionStream {
    // نستخدم UserAccelerometer لأنه يتجاهل الجاذبية الأرضية ويركز على حركة اليد
    return userAccelerometerEventStream().map((event) {
      // حساب محصلة الحركة في الاتجاهات الثلاثة
      // Magnitude = sqrt(x^2 + y^2 + z^2)
      double magnitude = sqrt(pow(event.x, 2) + pow(event.y, 2) + pow(event.z, 2));
      
      // إذا كانت الحركة أقوى من العتبة، أرجع true (يوجد تشتت)
      return magnitude > _distractionThreshold;
    });
  }
}