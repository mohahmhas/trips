import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/user.dart';

abstract class AuthRepository {
  Future<AppUser?> signInWithEmail(String email, String password);
  Future<AppUser?> signUpWithEmail(String email, String password,
      {String? name, String? phone, String? photoUrl});
  Future<void> signOut();
  Stream<AppUser?> get user;
}

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<AppUser?> signInWithEmail(String email, String password) async {
    final userCredential =
    await _auth.signInWithEmailAndPassword(email: email, password: password);

    //get user data from fireStore
    final doc =
    await _firestore.collection('users').doc(userCredential.user!.uid).get();

    final data = doc.data() ?? {};

    return AppUser(
      uid: userCredential.user!.uid,
      email: userCredential.user!.email ?? '',
      name: data['name'] ?? '',
      phone: data['phone'],
      photoUrl: data['photoUrl'],
    );
  }

  @override
  Future<AppUser?> signUpWithEmail(String email, String password,
      {String? name, String? phone, String? photoUrl}) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = userCredential.user!.uid;

    final user = AppUser(
      uid: uid,
      email: email,
      name: name ?? '',
      phone: phone,
      photoUrl: photoUrl,
    );

    //save user data in fire store
    await _firestore.collection('users').doc(uid).set(user.toMap());

    return user;
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Stream<AppUser?> get user => _auth.authStateChanges().asyncMap((user) async {
    if (user == null) return null;
    final doc =
    await _firestore.collection('users').doc(user.uid).get();
    final data = doc.data() ?? {};
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      name: data['name'] ?? '',
      phone: data['phone'],
      photoUrl: data['photoUrl'],
    );
  });
}
