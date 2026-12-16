import 'package:equatable/equatable.dart';

enum UserType { personal, store }

/// Authenticated Rush customer.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.userType = UserType.personal,
    this.isDriver = false,
    this.language = 'en',
    this.loyaltyPoints = 0,
    this.aedPerPoint = 0.1,
    this.ordersCount = 0,
    this.inviteCode,
    this.pushEnabled = true,
    this.profileImageUrl,
    this.hasPassword = false,
    this.walletBalance = 0,
  });

  final String id;
  final String name;
  final String phone;
  final String? email;
  final UserType userType;

  /// True when this session belongs to a driver account.
  final bool isDriver;
  final String language;
  final int loyaltyPoints;

  /// AED value of one loyalty point (from backend `/loyalty`).
  final double aedPerPoint;
  final int ordersCount;
  final String? inviteCode;
  final bool pushEnabled;
  final String? profileImageUrl;

  /// True when the account already has a login password on the backend.
  final bool hasPassword;

  /// AED owed to the user: goods value drivers collected on their behalf.
  final double walletBalance;

  double get loyaltyValue => loyaltyPoints * aedPerPoint;

  AppUser copyWith({
    String? name,
    String? phone,
    String? email,
    String? language,
    int? loyaltyPoints,
    int? ordersCount,
    bool? pushEnabled,
    String? profileImageUrl,
    bool? hasPassword,
    double? walletBalance,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      userType: userType,
      isDriver: isDriver,
      language: language ?? this.language,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      aedPerPoint: aedPerPoint,
      ordersCount: ordersCount ?? this.ordersCount,
      inviteCode: inviteCode,
      pushEnabled: pushEnabled ?? this.pushEnabled,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      hasPassword: hasPassword ?? this.hasPassword,
      walletBalance: walletBalance ?? this.walletBalance,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        email,
        userType,
        isDriver,
        language,
        loyaltyPoints,
        aedPerPoint,
        ordersCount,
        inviteCode,
        pushEnabled,
        profileImageUrl,
        walletBalance,
        hasPassword,
      ];
}

/// Result of login / register.
class AuthSession extends Equatable {
  const AuthSession({required this.token, required this.user});

  final String token;
  final AppUser user;

  @override
  List<Object?> get props => [token, user];
}

/// Supported sign-in providers (backend `login_provider_name`).
enum AuthProvider { phone, google, apple }

/// Result of `POST /auth/phone/check`, including the account role when known.
class PhoneAccountLookup extends Equatable {
  const PhoneAccountLookup({
    required this.exists,
    this.userType,
  });

  final bool exists;
  final String? userType;

  bool get isDriver => userType == 'driver';
  bool get isCustomer =>
      exists && (userType == null || userType == 'personal' || userType == 'store');

  @override
  List<Object?> get props => [exists, userType];
}
