/// Arabic text for the few screens that still carry English literals.
/// The app rebuilds on language change, so reading [trLanguage] is enough.
String trLanguage = 'en';

String tr(String en) => trLanguage == 'ar' ? (_ar[en] ?? en) : en;

const Map<String, String> _ar = {
  'Pickup': 'الاستلام',
  'Dropoff': 'التسليم',
  'Type...': 'اكتب...',
  'Order ': 'تم تأكيد ',
  'Confirmed': 'الطلب',
  'AED ': 'د.إ ',
  'Privacy Policy': 'سياسة الخصوصية',
  'Terms of Service & Disclaimer': 'شروط الخدمة وإخلاء المسؤولية',
  'Retry': 'إعادة المحاولة',
  'Location': 'الموقع',
  'Page not found': 'الصفحة غير موجودة',
  'Go home': 'العودة للرئيسية',
  'Google sign-in could not start. The sign-in setup is incomplete.':
      'تعذر فتح تسجيل جوجل. إعداد الدخول غير مكتمل.',
  // Generic errors
  'No internet connection': 'لا يوجد اتصال بالإنترنت',
  'Network error': 'خطأ في الشبكة',
  'Connection timed out': 'انتهت مهلة الاتصال',
  'Server error': 'خطأ في الخادم',
  'Unauthorized': 'انتهت الجلسة، سجّل الدخول مرة أخرى',
  'Authentication failed': 'فشل تسجيل الدخول',
  'An unexpected error occurred': 'حدث خطأ غير متوقع',
  'Failed to parse response': 'تعذر قراءة رد الخادم',
  'Cache error': 'خطأ في التخزين المؤقت',
  'Missing Firebase ID token': 'تعذر التحقق من الرقم، حاول مرة أخرى',
};
