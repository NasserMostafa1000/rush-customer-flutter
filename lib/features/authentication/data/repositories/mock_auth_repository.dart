import 'package:dartz/dartz.dart';

import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// In-memory [AuthRepository] used when `USE_MOCK=true` (default).
class MockAuthRepository implements AuthRepository {
  const MockAuthRepository();

  static const AppUser _demoUser = AppUser(
    id: 'USR-DEMO01',
    name: 'Mohamed Ahmed',
    phone: '+971501234567',
    email: 'mohamed@rush.ae',
    loyaltyPoints: 240,
    ordersCount: 12,
    inviteCode: 'MOHAMED7',
  );

  static String _digits(String phone) =>
      phone.replaceAll(RegExp(r'[^0-9]'), '');

  @override
  ResultFuture<AuthSession> login({
    required AuthProvider provider,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? userType,
    String? inviteCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return Right(
      AuthSession(
        token: 'mock-token',
        user: phone == null ? _demoUser : _demoUser.copyWith(phone: phone),
      ),
    );
  }

  @override
  ResultFuture<bool> phoneExists({
    required String phone,
    String? userType,
  }) async {
    final lookup = await lookupPhone(phone);
    return lookup.map((value) {
      if (!value.exists) return false;
      if (userType == null) return true;
      return value.userType == userType;
    });
  }

  @override
  ResultFuture<PhoneAccountLookup> lookupPhone(String phone) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    // Demo customer only — any other number must create an account.
    final exists = _digits(phone) == _digits(_demoUser.phone);
    return Right(
      PhoneAccountLookup(
        exists: exists,
        userType: exists ? UserType.personal.name : null,
      ),
    );
  }

  @override
  ResultFuture<AuthSession> register({
    required AuthProvider provider,
    required String name,
    String? phone,
    String? socialToken,
    String? otpToken,
    UserType userType = UserType.personal,
    String? inviteCode,
    String? preferredLanguage,
    String? licenseNumber,
    String? licensePhotoPath,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return Right(
      AuthSession(
        token: 'mock-token',
        user: AppUser(
          id: 'USR-NEW001',
          name: name,
          phone: phone ?? '',
          userType: userType,
          language: preferredLanguage ?? 'en',
          loyaltyPoints: inviteCode == null || inviteCode.isEmpty ? 0 : 50,
          inviteCode: 'RUSH${name.hashCode.abs() % 9000 + 1000}',
        ),
      ),
    );
  }

  @override
  ResultFuture<AppUser> me() async => const Right(_demoUser);

  @override
  ResultVoid logout() async => const Right(null);
}
