import 'package:flutter_test/flutter_test.dart';
import 'package:rush/features/payments/domain/entities/loyalty_history.dart';

void main() {
  test('parses GET /loyalty/history', () {
    final history = LoyaltyHistory.fromJson({
      'summary': {
        'balance': 25,
        'invites': {
          'current': 2,
          'target': 3,
          'reward_points': 50,
          'orders_per_friend': 3,
          'joined': 4,
          'link': 'http://example.com/i/SHAREME1',
        },
      },
      'transactions': [
        {
          'id': '01H',
          'type': 'redeemed',
          'points': -15,
          'balance_after': 25,
          'order_id': 'RSH-AB12CD',
          'created_at': '2026-12-03T10:00:00+00:00',
        },
      ],
    });

    expect(history.balance, 25);
    expect(history.invites.current, 2);
    expect(history.invites.isActive, isTrue);
    expect(history.invites.ordersPerFriend, 3);
    expect(history.invites.joined, 4);
    expect(history.invites.link, 'http://example.com/i/SHAREME1');
    expect(history.transactions.single.points, -15);
    expect(history.transactions.single.orderId, 'RSH-AB12CD');
    expect(history.transactions.single.createdAt, isNotNull);
  });
}
