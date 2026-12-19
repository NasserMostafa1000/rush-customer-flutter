import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush/features/orders/presentation/widgets/order_widgets.dart';
import 'package:rush/core/localization/generated/app_localizations.dart';
import 'package:rush/core/theme/app_theme.dart';
import 'package:rush/features/orders/data/models/order_model.dart';
import 'package:rush/features/orders/presentation/pages/tracking_page.dart';
import 'package:rush/features/orders/presentation/providers/orders_providers.dart';
import 'package:rush/shared/widgets/rush_map.dart';

Map<String, dynamic> _order(String speed) => {
      'id': 'RSH-1',
      'status': 'driver_assigned',
      'payment_method': 'cash',
      'details': [
        {
          'pickup_address': 'Pickup street',
          'dropoff_address': 'Dropoff street',
          'pickup_latitude': '25.1',
          'pickup_longitude': '55.2',
          'dropoff_latitude': '25.2',
          'dropoff_longitude': '55.3',
          'delivery_speed': speed,
        },
      ],
    };

/// The driver is busy with other orders, so the order waits in a queue.
final _queuedTracking = {
  'order_id': 'RSH-1',
  'status': 'driver_assigned',
  'driver_location': {'latitude': '25.15', 'longitude': '55.25'},
  'queue': {'position': 2, 'ahead': 1, 'starts_in_minutes': 10},
};

Future<void> _pump(WidgetTester tester, String speed, Locale locale) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        orderProvider('RSH-1')
            .overrideWith((ref) async => OrderModel.fromJson(_order(speed))),
        trackingProvider('RSH-1').overrideWith(
          (ref) => Stream.value(OrderModel.trackingFromJson(_queuedTracking)),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const TrackingPage(orderId: 'RSH-1'),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('Rush Standard shows the order status only, no live tracking',
      (tester) async {
    await _pump(tester, 'standard', const Locale('en'));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    expect(find.byType(RushMap), findsNothing);
    expect(find.text(l10n.queueTitle), findsNothing);
    expect(find.byType(FigmaMilestones), findsOneWidget);
    expect(find.text('Pickup street'), findsOneWidget);
  });

  testWidgets('Rush In Minutes still shows the queue / live view',
      (tester) async {
    await _pump(tester, 'rush', const Locale('en'));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    expect(find.text(l10n.queueTitle), findsOneWidget);
    expect(find.byType(FigmaMilestones), findsNothing);
  });

  testWidgets('status-only view works in Arabic', (tester) async {
    await _pump(tester, 'standard', const Locale('ar'));
    final l10n = await AppLocalizations.delegate.load(const Locale('ar'));

    expect(find.byType(FigmaMilestones), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
