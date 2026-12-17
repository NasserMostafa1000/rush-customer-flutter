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
  'Something went wrong. Please try again.': 'حدث خطأ. حاول مرة أخرى.',
  'Update required': 'التحديث مطلوب',
  'This version is no longer supported. Please update the app to continue.':
      'هذا الإصدار لم يعد مدعومًا. يرجى تحديث التطبيق للمتابعة.',
  'Your version': 'إصدارك',
  'Update now': 'حدّث الآن',
  'A new version is available': 'يتوفر إصدار جديد',
  'Update for the latest features and fixes.':
      'حدّث التطبيق للحصول على أحدث المزايا والإصلاحات.',
  'Later': 'لاحقًا',
  'Update': 'تحديث',
  'Lost access to your account?': 'فقدت الوصول إلى حسابك؟',
  'Recover your account': 'استرجاع الحساب',
  'We emailed you a 6-digit code': 'أرسلنا لك كودًا من 6 أرقام على البريد',
  'Code sent by SMS': 'تم إرسال الكود برسالة SMS',
  'Lost access to your number?': 'فقدت رقم هاتفك؟',
  'Enter the phone number your account is registered with.':
      'أدخل رقم الهاتف المسجّل به حسابك.',
  'Old phone number': 'رقم الهاتف القديم',
  'Continue': 'متابعة',
  'How do you want to verify?': 'كيف تريد التحقق؟',
  'Choose one way to prove the account is yours.':
      'اختر طريقة لإثبات أن الحساب لك.',
  'This account has no password or email. Contact support to recover it.':
      'هذا الحساب ليس له كلمة مرور أو بريد. تواصل مع الدعم لاسترجاعه.',
  'By password': 'بكلمة المرور',
  'The password you set on your account': 'كلمة المرور التي وضعتها لحسابك',
  'By email': 'عن طريق البريد',
  'Code to': 'كود إلى',
  'Verify by password': 'التحقق بكلمة المرور',
  'Enter the password of your account.': 'أدخل كلمة مرور حسابك.',
  'Password': 'كلمة المرور',
  'Verify by email': 'التحقق بالبريد',
  'We will send a code to': 'سنرسل كودًا إلى',
  'Send code': 'إرسال الكود',
  'Email code': 'كود البريد',
  'Your new phone number': 'رقم هاتفك الجديد',
  'Your account moves to this number once the code is confirmed.':
      'سينتقل حسابك إلى هذا الرقم بعد تأكيد الكود.',
  'New phone number': 'رقم الهاتف الجديد',
  'SMS code': 'كود الرسالة',
  'Change my number': 'تغيير رقمي',
  'Your number was changed': 'تم تغيير رقمك',
  'Sign in now with your new number.': 'سجّل الدخول الآن برقمك الجديد.',
  'Back to sign in': 'العودة لتسجيل الدخول',
};
