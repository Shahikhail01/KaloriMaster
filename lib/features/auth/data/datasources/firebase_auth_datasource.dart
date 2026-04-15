import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../domain/entities/user.dart';

abstract class FirebaseAuthDataSource {
  Future<UserEntity> signInWithEmail(String email, String password);
  Future<UserEntity> signInWithGoogle();
  Future<UserEntity> registerWithEmail(String email, String password);
  Future<void> signOut();
  UserEntity? getCurrentUser();
}

class FirebaseAuthDataSourceImpl implements FirebaseAuthDataSource {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  FirebaseAuthDataSourceImpl(this._auth, this._googleSignIn);

  @override
  Future<UserEntity> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _mapUser(credential.user!);
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    // google_sign_in 7.2.0 uses authenticate() instead of signIn()
    final googleUser = await _googleSignIn.attemptLightweightAuthentication() ??
                       await _googleSignIn.authenticate();

    // In 7.2.0, authentication and authorization are separated.
    // accessToken is moved to the authorization client.
    final googleAuth = googleUser.authentication;
    final authorization = await googleUser.authorizationClient.authorizeScopes([]);

    final credential = GoogleAuthProvider.credential(
      accessToken: authorization.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    return _mapUser(userCredential.user!);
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
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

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
