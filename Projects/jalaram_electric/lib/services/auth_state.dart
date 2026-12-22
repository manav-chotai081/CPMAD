import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'shop_state.dart';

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

class PasswordStrength {
  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasDigit;
  final bool hasSpecialChar;

  const PasswordStrength({
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasDigit,
    required this.hasSpecialChar,
  });

  bool get isValid =>
      hasMinLength &&
      hasUppercase &&
      hasLowercase &&
      hasDigit &&
      hasSpecialChar;
}

PasswordStrength evaluatePasswordStrength(String password) {
  return PasswordStrength(
    hasMinLength: password.length >= 8,
    hasUppercase: RegExp(r'[A-Z]').hasMatch(password),
    hasLowercase: RegExp(r'[a-z]').hasMatch(password),
    hasDigit: RegExp(r'[0-9]').hasMatch(password),
    hasSpecialChar: RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password),
  );
}

final ValueNotifier<bool> isLoggedIn = ValueNotifier<bool>(false);
final ValueNotifier<UserAccount?> currentUser = ValueNotifier<UserAccount?>(
  null,
);
final ValueNotifier<String> currentUserRole = ValueNotifier<String>('customer');
final ValueNotifier<bool> adminSecondFactorVerified = ValueNotifier<bool>(false);
const String adminVerificationCode = '123456789012345';

bool verifyAdminSecondFactor(String code) {
  if (code.trim() == adminVerificationCode) {
    adminSecondFactorVerified.value = true;
    return true;
  }
  return false;
}

FirebaseAuth get _auth => FirebaseAuth.instance;
FirebaseFirestore get _firestore => FirebaseFirestore.instance;

bool get isAdminOrOwner =>
    isLoggedIn.value &&
    (currentUserRole.value == 'admin' || currentUserRole.value == 'owner');

bool get isStaffOrAbove =>
    isAdminOrOwner || (isLoggedIn.value && currentUserRole.value == 'staff');

bool isValidEmail(String email) {
  return RegExp(r'^[\w\-.]+@([\w\-]+\.)+[\w\-]{2,4}$').hasMatch(email.trim());
}

bool isValidMobile(String mobile) {
  final digits = mobile.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.length == 10 ||
      (digits.length == 12 && digits.startsWith('91'));
}

Future<void> initAuthListener() async {
  _auth.authStateChanges().listen((User? user) async {
    if (user == null) {
      currentUser.value = null;
      currentUserRole.value = 'customer';
      isLoggedIn.value = false;
      clearUserShopData();
    } else if (!user.emailVerified &&
        user.providerData.any((p) => p.providerId == 'password')) {
      currentUser.value = null;
      currentUserRole.value = 'customer';
      isLoggedIn.value = false;
      clearUserShopData();
    } else {
      await _loadUserProfile(user);
    }
  });
}

Future<void> _loadUserProfile(User user) async {
  try {
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (doc.exists && doc.data() != null) {
      currentUser.value = UserAccount.fromMap(doc.data()!, user.email ?? '');
    } else {
      currentUser.value = UserAccount(email: user.email ?? '');
    }

    // Load role from custom token claims, Firestore roles/{uid}, or users/{uid}
    final tokenResult = await user.getIdTokenResult();
    final claimRole = tokenResult.claims?['role'] as String?;
    if (claimRole != null && claimRole.isNotEmpty) {
      currentUserRole.value = claimRole;
    } else {
      String? resolvedRole;
      try {
        final roleDoc = await _firestore
            .collection('roles')
            .doc(user.uid)
            .get();
        resolvedRole = roleDoc.data()?['role'] as String?;
      } catch (_) {}
      resolvedRole ??= doc.data()?['role'] as String?;
      currentUserRole.value = resolvedRole ?? 'customer';
    }
  } catch (_) {
    currentUser.value = UserAccount(email: user.email ?? '');
    currentUserRole.value = 'customer';
  }
  isLoggedIn.value = true;
  await loadUserShopData(user.uid);
  startUserNotificationsListener(user.uid);
  if (isStaffOrAbove) {
    await loadAdminOrders();
    startAdminOrdersListener();
  }
}

Future<String?> signUpUser(
  String email,
  String password, {
  String firstName = '',
  String lastName = '',
  String mobile = '',
}) async {
  try {
    final normalized = email.trim().toLowerCase();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalized,
      password: password,
    );
    final uid = credential.user!.uid;
    final account = UserAccount(
      email: normalized,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      mobile: mobile.trim(),
    );
    await _firestore.collection('users').doc(uid).set(account.toMap());
    await credential.user!.sendEmailVerification();
    // Keep FirebaseAuth session active (while isLoggedIn stays false until verified)
    // so EmailVerificationPage can resend verification and reload status.
    return null;
  } on FirebaseAuthException catch (e) {
    if (e.code == 'weak-password') {
      return 'Password is too weak. Please choose a stronger password.';
    }
    if (e.code == 'network-request-failed') {
      return 'Network error. Please check your connection and try again.';
    }
    // Generic message to prevent email enumeration
    return 'Unable to create account with those details. Please sign in or check your input.';
  } catch (_) {
    return 'Registration failed. Please try again.';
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
    if (e.code == 'too-many-requests') {
      return 'Too many attempts. Please wait a few minutes and try again.';
    }
    if (e.code == 'user-disabled') {
      return 'This account is currently disabled. Contact support.';
    }
    if (e.code == 'network-request-failed') {
      return 'Network error. Please check your connection and try again.';
    }
    // Uniform generic error prevents email enumeration (JE-AUTH-001)
    return 'Invalid email or password. Please try again.';
  } catch (_) {
    return 'Sign in failed. Please try again.';
  }
}

Future<void> signOutUser() async {
  try {
    await _auth.signOut();
  } catch (_) {}
  currentUser.value = null;
  currentUserRole.value = 'customer';
  adminSecondFactorVerified.value = false;
  isLoggedIn.value = false;
  stopAdminOrdersListener();
  stopUserNotificationsListener();
  clearUserShopData();
}

Future<String?> sendPasswordReset(String email) async {
  try {
    final normalized = email.trim().toLowerCase();
    await _auth.sendPasswordResetEmail(email: normalized);
    return null;
  } on FirebaseAuthException catch (e) {
    if (e.code == 'network-request-failed') {
      return 'Network error. Please try again.';
    }
    // Generic response prevents email enumeration on reset
    return null;
  } catch (_) {
    return 'Failed to send password reset request.';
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
    if (e.code == 'popup-closed-by-user' ||
        e.code == 'cancelled-popup-request' ||
        e.code == 'web-context-canceled') {
      return 'Google sign-in was cancelled.';
    }
    if (e.code == 'account-exists-with-different-credential') {
      return 'An account already exists with this email using another sign-in method.';
    }
    return 'Google sign-in failed (${e.code}).';
  } catch (_) {
    return 'Google sign-in failed. Please try again.';
  }
}

Future<String?> deleteCurrentAccount() async {
  try {
    final user = _auth.currentUser;
    if (user == null) return 'No active session.';
    final uid = user.uid;
    await _firestore.collection('users').doc(uid).delete();
    await user.delete();
    currentUser.value = null;
    currentUserRole.value = 'customer';
    isLoggedIn.value = false;
    return null;
  } on FirebaseAuthException catch (e) {
    if (e.code == 'requires-recent-login') {
      return 'Please sign out and sign in again before deleting your account.';
    }
    return 'Unable to delete account right now.';
  } catch (_) {
    return 'Unable to delete account right now.';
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
