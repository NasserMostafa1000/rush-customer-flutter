# Rush Customer App

Flutter + Riverpod + GoRouter + Dio, feature-first Clean Architecture. Brand green `#6B9608`, AED / UAE, AR/EN with RTL.

## Screens
- **Entry:** Splash, Onboarding (3 slides), Login, Register, OTP (demo code `123456`)
- **Shell (bottom nav):** Home (4 services, rush banner, active order, rewards, saved places), Orders (Active/History + search), Support, Profile
- **Order flow:** Create order wizard (delivery type/vehicle/schedule -> route + map preview -> details -> review/promo/tip/payment), Location picker, Order confirmed, Order detail (timeline, rider, cancel, rate, receipt), Live tracking (polls every 4s)
- **Account:** Addresses (+ add/edit), Payments & wallet (points, invite code, cards, transactions), Add card, Receipt, Notifications, Edit profile, Settings (language, theme, push, logout, delete), About, Terms
- **Support:** Dashboard + FAQ, Create ticket, My tickets (status tabs), Ticket detail

## Run
```powershell
$env:JAVA_HOME='C:\Program Files\Android\Android Studio\jbr'
$env:ANDROID_HOME='C:\Users\DELL\AppData\Local\Android\sdk'
$env:Path = "$env:JAVA_HOME\bin;$env:ANDROID_HOME\platform-tools;E:\flutter\bin;" + $env:Path
cd E:\Rush\delivery_app
flutter pub get
flutter run -d emulator-5554
```

## Mock vs real backend
- Live API is the default (`USE_MOCK=false`). Offline seeds: `--dart-define=USE_MOCK=true`.
- OTP demo still `123456`; promo preview codes `RUSH10` / `WELCOME`.
- **Single API root:** `EnvConfig.apiBaseUrl` ← `ApiConfig` (`lib/core/config/api_config.dart`).
  Paths only in `ApiConstants`. Never hard-code hosts in features.
- Dev defaults: Android emulator → `http://10.0.2.2:8010/api/v1`
- Physical phone on same Wi‑Fi: `--dart-define=API_HOST=192.168.1.107`
  or full `--dart-define=API_BASE_URL=http://192.168.1.107:8010/api/v1`
- Host browser / curl: `http://127.0.0.1:8010/api/v1` (Swagger: `/docs`)

- Dio repositories exist for catalog, auth, orders, addresses, notifications, profile and support tickets. Payments cards are in-memory only.

## Notes
- Figma assets could not be exported; logo, skyline and map are drawn with `CustomPainter` in brand colors. `MapCanvas` can be swapped for `google_maps_flutter`.
- Strings: edit `lib/core/localization/l10n/app_en.arb` and `app_ar.arb`, then run `flutter gen-l10n`.
- Pricing falls back to `PricingDefaults` when the backend returns null prices; totals are computed client-side (`CalculatePrice`).
