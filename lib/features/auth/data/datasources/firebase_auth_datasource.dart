import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user.dart';

abstract class FirebaseAuthDataSource {
  Future<UserEntity> signInWithEmail(String email, String password);
  Future<UserEntity> registerWithEmail(String email, String password);
  Future<void> signOut();
  UserEntity? getCurrentUser();
}

class FirebaseAuthDataSourceImpl implements FirebaseAuthDataSource {
  final FirebaseAuth _auth;

  FirebaseAuthDataSourceImpl(this._auth);

  @override
  Future<UserEntity> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _mapUser(credential.user!);
  }

  @override
  Future<UserEntity> registerWithEmail(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _mapUser(credential.user!);
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  UserEntity? getCurrentUser() {
    final user = _auth.currentUser;
    return user != null ? _mapUser(user) : null;
  }

  UserEntity _mapUser(User user) {
    return UserEntity(
      uid: user.uid,
      email: user.email!,
      displayName: user.displayName,
    );
  }
}
