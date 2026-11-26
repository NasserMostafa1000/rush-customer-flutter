# Rush — Delivery App

تطبيق توصيل قابل للتوسع مبني بـ **Flutter** باستخدام **Clean Architecture** وتنظيم **Feature-First**.

> هذه المرحلة: **Architecture & Skeleton فقط** — لا Features منفَّذة ولا UI حقيقي بعد.

---

## الفكرة

**Rush** منصة توصيل (مطاعم / منتجات / طلبات / تتبع) مصممة من اليوم الأول لتكون:

- Modular وقابلة للصيانة
- جاهزة لإضافة Features بشكل مستقل
- بدون الحاجة لإعادة هيكلة المشروع لاحقًا

---

## Architecture

```
Presentation  →  Domain  →  Data
     ↑              ↑
   Riverpod      UseCases / Entities
     ↑
   GoRouter / Theme / L10n
```

| Layer | المسؤولية |
|--------|-----------|
| **Presentation** | UI, Widgets, Riverpod Providers/Notifiers |
| **Domain** | Entities, Repository contracts, UseCases |
| **Data** | Datasources, DTOs/Models, Repository implementations |
| **Core** | Config, Network, Routing, Theme, DI, Errors, Utils |
| **Shared** | Widgets/Models/Enums مشتركة بين أكثر من Feature |

الاعتماديات تتجه للداخل: `Presentation → Domain ← Data`. الـ Domain لا يعرف Flutter UI ولا Dio.

---

## تنظيم المجلدات

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/          # Environments & app config
│   ├── constants/       # App / API / Assets / Storage keys
│   ├── di/              # Dependency injection (Riverpod)
│   ├── errors/          # Failures & Exceptions
│   ├── extensions/
│   ├── helpers/
│   ├── localization/    # ARB + generated l10n
│   ├── network/         # Dio client, interceptors, responses
│   ├── routing/         # GoRouter paths & router
│   ├── services/        # Logger, storage
│   ├── theme/           # Light/Dark, colors, text styles
│   └── utils/           # UseCase base, typedefs
├── shared/
│   ├── enums/
│   ├── mixins/
│   ├── models/
│   └── widgets/
└── features/
    └── <feature_name>/
        ├── data/
        │   ├── datasources/
        │   ├── models/
        │   └── repositories/
        ├── domain/
        │   ├── entities/
        │   ├── repositories/
        │   └── usecases/
        └── presentation/
            ├── pages/
            ├── widgets/
            └── providers/
```

---

## State Management

- **Riverpod** هو الـ State Management و الـ DI معًا.
- Providers الأساسية في `core/` (مثل `dioProvider`, `themeModeProvider`, `localeProvider`).
- كل Feature يضيف Providers داخل `presentation/providers/`.

---

## Navigation

- **GoRouter** مركزي في `core/routing/app_router.dart`.
- المسارات في `route_paths.dart` والأسماء في `route_names.dart`.
- لا تكتب path كـ string داخل الشاشات.

---

## Network

- عميل **Dio** مركزي: `core/network/dio_client.dart`
- Interceptors: Auth / Error / Logging
- لا يوجد ربط بـ Backend حقيقي حاليًا — غيّر `EnvConfig.apiBaseUrl` عند الربط.

---

## Theme & Localization

- Light + Dark عبر `AppTheme`
- ألوان: `AppColors` — خطوط: `AppTextStyles`
- لغات: **English** + **Arabic** مع دعم RTL/LTR عبر `localeProvider`
- ملفات الترجمة: `lib/core/localization/l10n/*.arb`

---

## Environments

```bash
# Development (افتراضي)
flutter run

# Staging
flutter run --dart-define=ENV=staging

# Production
flutter run --dart-define=ENV=production
```

---

## تشغيل المشروع

### المتطلبات

- Flutter SDK (stable) — تم التحقق مع Flutter **3.50.x** / Dart **3.14.x**
- Android Studio / Xcode حسب المنصة المستهدفة

### الخطوات

```bash
cd delivery_app
flutter pub get
flutter gen-l10n
flutter run
```

تحليل الكود:

```bash
flutter analyze
```

---

## إضافة Dependencies

1. أضف الحزمة في `pubspec.yaml` تحت `dependencies:` أو `dev_dependencies:`.
2. نفّذ `flutter pub get`.
3. إن كانت الحزمة تخص Layer معيّن، ضع استخدامها داخل ذلك الـ Layer فقط (مثلًا Dio داخل Data/Core فقط).

أمثلة شائعة موجودة مسبقًا:

| الحزمة | الاستخدام |
|--------|-----------|
| `flutter_riverpod` | State + DI |
| `go_router` | Navigation |
| `dio` | Networking |
| `dartz` | `Either` / Result |
| `equatable` | Value equality |
| `connectivity_plus` | Network info |
| `shared_preferences` / `flutter_secure_storage` | Storage |
| `logger` | Logging |
| `intl` + `flutter_localizations` | Localization |

---

## طريقة إضافة Feature جديدة

1. أنشئ مجلدًا تحت `lib/features/<name>/` بالطبقات الثلاث (`data`, `domain`, `presentation`).
2. Domain أولًا: Entity + Repository interface + UseCase.
3. Data: Model/DTO + Datasource + Repository implementation.
4. Presentation: Provider/Notifier + Page + Widgets.
5. سجّل الـ Providers في Feature، والمسارات في `app_router.dart`.
6. لا تضع Business Logic داخل Widgets.

قالب سريع:

```
features/orders/
  domain/entities/order.dart
  domain/repositories/order_repository.dart
  domain/usecases/get_orders.dart
  data/models/order_model.dart
  data/datasources/order_remote_datasource.dart
  data/repositories/order_repository_impl.dart
  presentation/providers/orders_provider.dart
  presentation/pages/orders_page.dart
  presentation/widgets/order_tile.dart
```

راجع أيضًا [CONTRIBUTING.md](CONTRIBUTING.md).

---

## الحالة الحالية

- هيكل Clean Architecture + Feature-First
- Riverpod / GoRouter / Dio جاهزون
- Theme (Light/Dark) + AR/EN Localization
- Environment config (dev/staging/prod)
- 17 Feature folders جاهزة للتطوير
- **لا** شاشات فعلية ولا Business Logic للـ Features بعد
