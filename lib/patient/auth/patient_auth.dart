import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Sign-in for patients. A guest who creates an account keeps the same user, so
/// the appointments booked on this device stay with them.
class PatientAuth {
  PatientAuth._();

  static FirebaseAuth get _auth => FirebaseAuth.instance;

  static User? get _guest {
    final user = _auth.currentUser;
    return user != null && user.isAnonymous ? user : null;
  }

  static Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  static Future<void> signUp(String email, String password) async {
    final guest = _guest;
    if (guest == null) {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } else {
      await guest.linkWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    }
  }

  /// One tap with a Google account: it signs in, or creates the account.
  static Future<void> google() async {
    final provider = GoogleAuthProvider();
    final guest = _guest;
    if (guest == null) {
      await (kIsWeb ? _auth.signInWithPopup(provider) : _auth.signInWithProvider(provider));
      return;
    }
    try {
      await (kIsWeb ? guest.linkWithPopup(provider) : guest.linkWithProvider(provider));
    } on FirebaseAuthException catch (e) {
      // This Google account already has a Mawidi account, so open that one.
      final credential = e.credential;
      if (e.code != 'credential-already-in-use' || credential == null) rethrow;
      await _auth.signInWithCredential(credential);
    }
  }

  static Future<void> resetPassword(String email) async {
    await _auth.setLanguageCode('ar');
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Arabic text for an error, or null when the patient just closed the window.
  static String? message(String code) => switch (code) {
        'popup-closed-by-user' ||
        'cancelled-popup-request' ||
        'web-context-canceled' ||
        'web-context-cancelled' ||
        'canceled' => null,
        'email-already-in-use' ||
        'credential-already-in-use' => 'هذا البريد مسجّل من قبل. جرّب تسجيل الدخول',
        'account-exists-with-different-credential' => 'هذا البريد مسجّل بكلمة مرور. ادخل بها',
        'invalid-email' => 'البريد الإلكتروني غير صحيح',
        'weak-password' => 'اختر كلمة مرور أقوى',
        'wrong-password' ||
        'invalid-credential' ||
        'user-not-found' => 'البريد أو كلمة المرور غير صحيحة',
        'operation-not-allowed' => 'طريقة الدخول هذه غير متاحة حاليًا',
        'too-many-requests' => 'محاولات كثيرة. انتظر قليلًا ثم حاول',
        'network-request-failed' => 'تأكد من الاتصال بالإنترنت',
        _ => 'حدث خطأ. حاول مرة أخرى',
      };
}
