import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:huza/models/app_user.dart';
import 'package:huza/validators.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((_) => FirebaseAuth.instance);
final firestoreProvider = Provider<FirebaseFirestore>((_) => FirebaseFirestore.instance);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(firebaseAuthProvider), ref.watch(firestoreProvider)),
);

final authStateChangesProvider = StreamProvider<User?>(
  (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);

final currentUserDocProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(authStateChangesProvider.select((s) => s.asData?.value?.uid));
  if (uid == null) return Stream.value(null);
  final firestore = ref.watch(firestoreProvider);
  return firestore.collection('users').doc(uid).snapshots().map((snap) {
    if (!snap.exists) return null;
    return AppUser.fromMap(uid, snap.data()!);
  });
});

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);

class AuthRepository {
  AuthRepository(this._auth, this._firestore);
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Future<UserCredential> signIn({required String email, required String password}) {
    return _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  Future<UserCredential> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user!.updateDisplayName(displayName);

    final role = Validators.isAdmin(email) ? UserRole.admin : null;

    await _firestore.collection('users').doc(cred.user!.uid).set({
      'email': email.trim(),
      'displayName': displayName,
      if (role != null) 'role': role.name,
      'skills': <String>[],
      'interests': <String>[],
      'bookmarks': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return cred;
  }

  Future<void> setRole(String uid, UserRole role) {
    return _firestore.collection('users').doc(uid).set({
      'role': role.name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> completeStudentOnboarding(
    String uid, {
    required String location,
    required List<String> skills,
    required List<String> interests,
  }) {
    return _firestore.collection('users').doc(uid).set({
      'location': location,
      'skills': skills,
      'interests': interests,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> signOut() => _auth.signOut();
}

class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> signIn(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).signIn(email: email, password: password);
    });
    if (state.hasError) throw _friendly(state.error!);
  }

  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).register(
            email: email,
            password: password,
            displayName: displayName,
          );
    });
    if (state.hasError) throw _friendly(state.error!);
  }

  Future<void> chooseRole(UserRole role) async {
    final auth = ref.read(firebaseAuthProvider).currentUser;
    if (auth == null) return;
    if (role == UserRole.student) {
      final domain = (auth.email ?? '').trim().split('@').last.toLowerCase();
      if (domain != Validators.aluEmailDomain) {
        throw 'Students must register with an @${Validators.aluEmailDomain} email. '
            'Sign out and register again with your ALU email, or pick "Startup founder".';
      }
    }
    await ref.read(authRepositoryProvider).setRole(auth.uid, role);
  }

  Future<void> completeStudentOnboarding({
    required String location,
    required List<String> skills,
    required List<String> interests,
  }) async {
    final auth = ref.read(firebaseAuthProvider).currentUser;
    if (auth == null) return;
    await ref.read(authRepositoryProvider).completeStudentOnboarding(
          auth.uid,
          location: location,
          skills: skills,
          interests: interests,
        );
  }

  Future<void> signOut() => ref.read(authRepositoryProvider).signOut();

  Object _friendly(Object err) {
    if (err is FirebaseAuthException) {
      switch (err.code) {
        case 'invalid-email':
          return 'That email address is invalid.';
        case 'user-not-found':
          return 'No account found with that email.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account with that email already exists.';
        case 'weak-password':
          return 'Password is too weak.';
        case 'network-request-failed':
          return 'Network error. Check your connection.';
        default:
          return err.message ?? 'Authentication failed.';
      }
    }
    return err.toString();
  }
}
