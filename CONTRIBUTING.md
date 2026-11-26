# Contributing — Rush

قواعد كتابة الكود وتنظيم المشروع. التزم بها قبل أي PR أو Feature جديدة.

---

## المبادئ

1. **Clean Architecture** — افصل Presentation / Domain / Data بصرامة.
2. **Feature-First** — كل Feature مستقل داخل `lib/features/<name>/`.
3. **SOLID** — مسؤولية واحدة لكل class؛ اعتمد على abstractions.
4. **Clean Code** — أسماء واضحة، دوال قصيرة، لا تكرار (DRY).
5. **Testability** — Business Logic خارج Widgets وقابلة للحقن عبر Riverpod.

---

## الطبقات — ماذا يُسمح أين؟

| Layer | مسموح | ممنوع |
|--------|--------|--------|
| **Domain** | Entities, UseCases, Repository interfaces | Flutter widgets, Dio, SharedPreferences |
| **Data** | Models/DTOs, Datasources, Repository impl | UI, Riverpod UI widgets |
| **Presentation** | Pages, Widgets, Providers/Notifiers | استدعاء Dio مباشرة، Business rules معقدة |
| **Core** | Infra مشتركة (network, theme, routing…) | منطق خاص بـ Feature واحد |
| **Shared** | ما يُستخدم في أكثر من Feature | كود خاص بـ Feature |

اتجاه الاعتماديات: `Presentation → Domain ← Data`. Domain لا يعتمد على الطبقات الأخرى.

---

## التسمية

| النوع | القاعدة | مثال |
|--------|---------|------|
| ملفات Dart | `snake_case.dart` | `order_repository_impl.dart` |
| Classes | `PascalCase` | `GetOrders` |
| Providers | `camelCase` + `Provider` | `ordersProvider` |
| UseCases | فعل + اسم | `GetOrders`, `PlaceOrder` |
| Models (Data) | Entity + `Model` | `OrderModel` |
| Pages | اسم + `Page` | `OrdersPage` |

---

## State Management (Riverpod)

- استخدم `Notifier` / `AsyncNotifier` للمنطق والحالة.
- لا تستخدم `setState` للمنطق العابر للشاشة.
- Providers الخاصة بـ Feature تُعرَّف داخل `presentation/providers/`.
- Providers المشتركة في `core/di` أو `core/services`.
- لا تضع Business Logic داخل `build()` للـ Widget.

```dart
// جيد
final ordersProvider = AsyncNotifierProvider<OrdersNotifier, List<Order>>(...);

// سيئ — Dio داخل الـ Widget
dio.get('/orders');
```

---

## Navigation

- أضف المسار في `route_paths.dart` و `route_names.dart`.
- سجّل الـ route في `app_router.dart`.
- انتقل عبر `context.go` / `context.push` باستخدام الثوابت فقط.

---

## Network & Errors

- كل طلبات الشبكة عبر `dioProvider`.
- Datasources ترمي `Exception`s من `core/errors/exceptions.dart`.
- Repositories تحوّلها إلى `Failure` عبر `ResultMapper` وتُرجع `Either<Failure, T>`.
- Presentation تتعامل مع `Failure` وتعرض رسالة مناسبة.

---

## Localization & Theme

- لا تكتب نصوص المستخدم كـ string ثابتة في الـ UI — أضف مفتاحًا في `app_en.arb` و `app_ar.arb` ثم `flutter gen-l10n`.
- استخدم `context.l10n` من `ContextExtensions`.
- الألوان والخطوط من `AppColors` / `AppTextStyles` / `Theme.of(context)` فقط.

---

## ملفات فارغة و Barrel files

- لا تنشئ ملفات Dart فارغة «للاحتياط».
- استخدم `index.dart` فقط عند تصدير مجموعة واضحة تقلل imports المكررة.
- مجلدات Features الفارغة تُحفظ بـ `.gitkeep` حتى يبدأ التنفيذ.

---

## Checklist قبل إضافة Feature

- [ ] هيكل `data` / `domain` / `presentation` جاهز
- [ ] Domain بدون اعتماديات Flutter/Dio
- [ ] Repository interface في Domain و impl في Data
- [ ] UseCase واحد لكل حالة استخدام واضحة
- [ ] Provider منفصل عن الـ Page
- [ ] Route مسجّل في GoRouter
- [ ] نصوص مترجمة (AR/EN)
- [ ] لا يوجد استدعاء API مباشر من الـ Widget
- [ ] `flutter analyze` بدون أخطاء

---

## تشغيل وفحص

```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```

---

## ما لا يُفعل في هذه المرحلة (Skeleton)

- لا شاشات UI فعلية مكتملة
- لا بيانات وهمية كـ «مصدر حقيقة»
- لا ربط Backend حقيقي
- لا Business Logic غير مطلوب للهندسة الأساسية
