import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class UserAccount {
  final String email;
  final String firstName;
  final String lastName;
  final String mobile;
  final String gender;
  final String dob;
  final String address;
  final String customerType;

  const UserAccount({
    required this.email,
    this.firstName = '',
    this.lastName = '',
    this.mobile = '',
    this.gender = '',
    this.dob = '',
    this.address = '',
    this.customerType = '',
  });

  String get name => '$firstName $lastName'.trim();

  factory UserAccount.fromMap(Map<String, dynamic> map, String fallbackEmail) {
    final legacyName = (map['name'] as String?) ?? '';
    final parts = legacyName.trim().split(RegExp(r'\s+'));
    final fallbackFirst = parts.isNotEmpty ? parts.first : '';
    final fallbackLast = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    return UserAccount(
      email: (map['email'] as String?) ?? fallbackEmail,
      firstName: (map['firstName'] as String?) ?? fallbackFirst,
      lastName: (map['lastName'] as String?) ?? fallbackLast,
      mobile: (map['mobile'] as String?) ?? '',
      gender: (map['gender'] as String?) ?? '',
      dob: (map['dob'] as String?) ?? '',
      address: (map['address'] as String?) ?? '',
      customerType: (map['customerType'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'name': name,
      'mobile': mobile,
      'gender': gender,
      'dob': dob,
      'address': address,
      'customerType': customerType,
    };
  }
}

final ValueNotifier<bool> isLoggedIn = ValueNotifier<bool>(false);
final ValueNotifier<UserAccount?> currentUser = ValueNotifier<UserAccount?>(null);

final FirebaseAuth _auth = FirebaseAuth.instance;
final FirebaseFirestore _firestore = FirebaseFirestore.instance;

bool isValidEmail(String email) {
  return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email.trim());
}

Future<void> initAuthListener() async {
  _auth.authStateChanges().listen((User? user) async {
    if (user == null) {
      currentUser.value = null;
      isLoggedIn.value = false;
    } else {
      await _loadUserProfile(user);
    }
  });
}

Future<void> _loadUserProfile(User user) async {
  final doc = await _firestore.collection('users').doc(user.uid).get();
  if (doc.exists && doc.data() != null) {
    currentUser.value = UserAccount.fromMap(doc.data()!, user.email ?? '');
  } else {
    currentUser.value = UserAccount(email: user.email ?? '');
  }
  isLoggedIn.value = true;
}

Future<String?> signUpUser(String email, String password) async {
  try {
    final normalized = email.trim().toLowerCase();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalized,
      password: password,
    );
    final uid = credential.user!.uid;
    final account = UserAccount(email: normalized);
    await _firestore.collection('users').doc(uid).set(account.toMap());
    await credential.user!.sendEmailVerification();
    // Sign out immediately so user verifies email and signs in
    await _auth.signOut();
    return null;
  } on FirebaseAuthException catch (e) {
    if (e.code == 'email-already-in-use') {
      return 'Account already exists. Please sign in.';
    }
    return e.message ?? 'Sign up failed.';
  }
}

Future<String?> signInUser(String email, String password) async {
  try {
    final normalized = email.trim().toLowerCase();
    final credential = await _auth.signInWithEmailAndPassword(
      email: normalized,
      password: password,
    );
    if (!credential.user!.emailVerified) {
      await _auth.signOut();
      return 'Please verify your email first. Check your inbox for the verification link.';
    }
    await _loadUserProfile(credential.user!);
    return null;
  } on FirebaseAuthException catch (e) {
    if (e.code == 'user-not-found') {
      return 'Account not found. Please sign up first.';
    }
    if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
      return 'Incorrect email or password.';
    }
    return e.message ?? 'Sign in failed.';
  }
}

Future<void> signOutUser() async {
  await _auth.signOut();
  currentUser.value = null;
  isLoggedIn.value = false;
}

Future<String?> sendPasswordReset(String email) async {
  try {
    final normalized = email.trim().toLowerCase();
    await _auth.sendPasswordResetEmail(email: normalized);
    return null;
  } on FirebaseAuthException catch (e) {
    return e.message ?? 'Failed to send password reset email.';
  }
}

Future<String?> signInWithGoogle() async {
  try {
    final provider = GoogleAuthProvider();
    final credential = kIsWeb
        ? await _auth.signInWithPopup(provider)
        : await _auth.signInWithProvider(provider);
    final user = credential.user;
    if (user != null) {
      final docRef = _firestore.collection('users').doc(user.uid);
      final doc = await docRef.get();
      if (!doc.exists) {
        final parts = (user.displayName ?? '').trim().split(RegExp(r'\s+'));
        final account = UserAccount(
          email: user.email ?? '',
          firstName: parts.isNotEmpty ? parts.first : '',
          lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
        );
        await docRef.set(account.toMap());
      }
      await _loadUserProfile(user);
    }
    return null;
  } on FirebaseAuthException catch (e) {
    return e.message ?? 'Google sign in failed.';
  }
}

Future<void> updateCurrentUserProfile({
  required String firstName,
  required String lastName,
  required String mobile,
  required String gender,
  required String dob,
  required String address,
  required String customerType,
}) async {
  final user = _auth.currentUser;
  if (user == null) return;

  final updated = UserAccount(
    email: user.email ?? currentUser.value?.email ?? '',
    firstName: firstName.trim(),
    lastName: lastName.trim(),
    mobile: mobile.trim(),
    gender: gender.trim(),
    dob: dob.trim(),
    address: address.trim(),
    customerType: customerType.trim(),
  );
  await _firestore
      .collection('users')
      .doc(user.uid)
      .set(updated.toMap(), SetOptions(merge: true));
  currentUser.value = updated;
}
