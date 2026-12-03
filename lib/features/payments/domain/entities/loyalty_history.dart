import 'package:equatable/equatable.dart';

import '../../../../core/utils/json_utils.dart';

/// Progress towards the invite reward, e.g. 2 of 3 friends done.
class InviteGoal extends Equatable {
  const InviteGoal({
    required this.current,
    required this.target,
    required this.rewardPoints,
    required this.ordersPerFriend,
    required this.joined,
    this.link,
  });

  factory InviteGoal.fromJson(Map<String, dynamic> json) => InviteGoal(
        current: Json.toInt(json['current']),
        target: Json.toInt(json['target']),
        rewardPoints: Json.toInt(json['reward_points']),
        ordersPerFriend: Json.toInt(json['orders_per_friend']),
        joined: Json.toInt(json['joined']),
        link: Json.toStringOrNull(json['link']),
      );

  final int current;
  final int target;
  final int rewardPoints;

  /// Delivered orders each friend needs before the invite counts.
  final int ordersPerFriend;

  /// Friends who signed up with this customer's link so far.
  final int joined;

  /// Personal invite link to share.
  final String? link;

  /// The admin turns a reward off by setting its points to zero.
  bool get isActive => rewardPoints > 0 && target > 0;

  @override
  List<Object?> get props =>
      [current, target, rewardPoints, ordersPerFriend, joined, link];
}

/// One change to the points balance.
class LoyaltyTransaction extends Equatable {
  const LoyaltyTransaction({
    required this.type,
    required this.points,
    required this.createdAt,
    this.orderId,
  });

  factory LoyaltyTransaction.fromJson(Map<String, dynamic> json) =>
      LoyaltyTransaction(
        type: (json['type'] ?? '').toString(),
        points: Json.toInt(json['points']),
        createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()),
        orderId: Json.toStringOrNull(json['order_id']),
      );

  final String type;
  final int points;
  final DateTime? createdAt;
  final String? orderId;

  @override
  List<Object?> get props => [type, points, createdAt, orderId];
}

/// `GET /loyalty/history`.
class LoyaltyHistory extends Equatable {
  const LoyaltyHistory({
    required this.balance,
    required this.invites,
    required this.transactions,
  });

  factory LoyaltyHistory.fromJson(Map<String, dynamic> json) {
    final summary = Json.asMap(json['summary']);
    return LoyaltyHistory(
      balance: Json.toInt(summary['balance']),
      invites: InviteGoal.fromJson(Json.asMap(summary['invites'])),
      transactions: Json.asMapList(json['transactions'])
          .map(LoyaltyTransaction.fromJson)
          .toList(),
    );
  }

  final int balance;
  final InviteGoal invites;
  final List<LoyaltyTransaction> transactions;

  @override
  List<Object?> get props => [balance, invites, transactions];
}
