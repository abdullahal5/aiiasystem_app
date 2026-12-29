import '../models/user_profile.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  /// Safe to show to the user.
  final String message;
}

/// Accounts. Screens depend on this, so a real backend can replace the demo.
abstract interface class AuthService {
  /// Creates the account. The email still has to be verified.
  Future<UserProfile> signUp({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.patient,
  });

  Future<UserProfile> signIn({required String email, required String password});

  Future<void> sendCode(String email);

  /// Throws [AuthException] when the code is wrong.
  Future<void> verifyCode({required String email, required String code});

  Future<void> resetPassword({required String email, required String password});

  /// The code that always works. Null for a real backend.
  String? get demoCode;
}

/// Stand-in without a server. It sends no email, keeps accounts in memory and
/// lets unknown emails sign in. Never ship this.
class DemoAuthService implements AuthService {
  /// Known from the start, so the doctor side can be opened from Login.
  static const demoDoctor = UserProfile(
    name: 'Sarah Chen',
    email: 'sarah.chen@example.com',
    role: UserRole.doctor,
  );
  static const demoPassword = 'Sample123';

  final _accounts = <String, ({UserProfile profile, String password})>{
    demoDoctor.email: (profile: demoDoctor, password: demoPassword),
  };

  static const code = '1234';

  String _key(String email) => email.trim().toLowerCase();

  @override
  String get demoCode => code;

  @override
  Future<UserProfile> signUp({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.patient,
  }) async {
    final profile = UserProfile(
      name: name.trim(),
      email: _key(email),
      role: role,
    );
    _accounts[profile.email] = (profile: profile, password: password);
    return profile;
  }

  @override
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final account = _accounts[_key(email)];
    if (account == null) {
      return UserProfile(name: 'Demo Patient', email: _key(email));
    }
    if (account.password != password) {
      throw const AuthException('That email or password is not correct.');
    }
    return account.profile;
  }

  @override
  Future<void> sendCode(String email) async {}

  @override
  Future<void> verifyCode({required String email, required String code}) async {
    if (code != DemoAuthService.code) {
      throw const AuthException('That code is not correct. Try again.');
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String password,
  }) async {
    final account = _accounts[_key(email)];
    if (account != null) {
      _accounts[_key(email)] = (profile: account.profile, password: password);
    }
  }
}
