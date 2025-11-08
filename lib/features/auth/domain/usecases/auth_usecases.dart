import '../entities/user.dart';
import '../../data/repositories/auth_repository.dart';

class SignInUseCase {
  final AuthRepository repository;
  SignInUseCase(this.repository);

  Future<AppUser?> call(String email, String password) {
    return repository.signInWithEmail(email, password);
  }
}

class SignUpUseCase {
  final AuthRepository repository;
  SignUpUseCase(this.repository);

  Future<AppUser?> call(String email, String password,
      {String? name, String? phone, String? photoUrl}) {
    return repository.signUpWithEmail(
      email,
      password,
      name: name,
      phone: phone,
      photoUrl: photoUrl,
    );
  }
}

class SignOutUseCase {
  final AuthRepository repository;
  SignOutUseCase(this.repository);

  Future<void> call() => repository.signOut();
}
