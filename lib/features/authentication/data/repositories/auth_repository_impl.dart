import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

/// Backend-backed [AuthRepository].
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  ResultFuture<AuthSession> login({
    required AuthProvider provider,
    String? phone,
    String? socialToken,
    String? otpToken,
    String? userType,
    String? inviteCode,
  }) {
    return ResultMapper.guard(
      () => _remote.login(
        provider: provider,
        phone: phone,
        socialToken: socialToken,
        otpToken: otpToken,
        userType: userType,
        inviteCode: inviteCode,
      ),
    );
  }

  @override
  ResultFuture<bool> phoneExists({
    required String phone,
    String? userType,
  }) {
    return ResultMapper.guard(
      () => _remote.phoneExists(phone: phone, userType: userType),
    );
  }

  @override
  ResultFuture<PhoneAccountLookup> lookupPhone(String phone) {
    return ResultMapper.guard(() => _remote.lookupPhone(phone));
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
  }) {
    return ResultMapper.guard(
      () => _remote.register(
        provider: provider,
        name: name,
        phone: phone,
        socialToken: socialToken,
        otpToken: otpToken,
        userType: userType,
        inviteCode: inviteCode,
        preferredLanguage: preferredLanguage,
        licenseNumber: licenseNumber,
        licensePhotoPath: licensePhotoPath,
      ),
    );
  }

  @override
  ResultFuture<AppUser> me() => ResultMapper.guard(_remote.me);

  @override
  ResultVoid logout() => ResultMapper.guard(_remote.logout);
}
