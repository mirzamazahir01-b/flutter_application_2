import '../../models/user_model.dart';

abstract class IAuthRepository {
  Stream<UserModel?> get user;
  Future<UserModel?> signUp(String name, String email, String password);
  Future<UserModel?> login(String email, String password);
  Future<UserModel?> loginWithGoogle();
  Future<void> logout();
  Future<void> forgetPassword(String email);
  Future<void> changePassword(String newPassword);
}
