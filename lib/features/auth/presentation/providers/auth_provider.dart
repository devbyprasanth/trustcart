import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:trustcart/features/auth/data/user_profile_storage.dart';
import 'package:trustcart/features/auth/domain/entities/user_profile.dart';

/// Current step in the unified authentication & onboarding flow.
enum AuthStep {
  /// Step 1: Enter mobile number or choose Google Sign-In.
  phoneInput,

  /// Step 2: Enter the 6-digit OTP sent to the mobile number.
  otpVerify,

  /// Step 3: Collect name, gender, and optional profile pic for new users.
  completeProfile,
}

class AuthState {
  const AuthState({
    this.user,
    this.profile,
    this.step = AuthStep.phoneInput,
    this.isLoading = false,
    this.isGoogleLoading = false,
    this.needsProfileSetup = false,
    this.verificationId,
    this.resendToken,
    this.pendingPhone,
    this.errorMessage,
  });

  final User? user;
  final UserProfile? profile;
  final AuthStep step;
  final bool isLoading;
  final bool isGoogleLoading;
  final bool needsProfileSetup;
  final String? verificationId;
  final int? resendToken;
  final String? pendingPhone;
  final String? errorMessage;

  bool get isSignedIn => user != null;
  bool get isBusy => isLoading || isGoogleLoading;
  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  AuthState copyWith({
    User? user,
    bool clearUser = false,
    UserProfile? profile,
    bool clearProfile = false,
    AuthStep? step,
    bool? isLoading,
    bool? isGoogleLoading,
    bool? needsProfileSetup,
    String? verificationId,
    bool clearVerificationId = false,
    int? resendToken,
    bool clearResendToken = false,
    String? pendingPhone,
    bool clearPendingPhone = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      profile: clearProfile ? null : (profile ?? this.profile),
      step: step ?? this.step,
      isLoading: isLoading ?? this.isLoading,
      isGoogleLoading: isGoogleLoading ?? this.isGoogleLoading,
      needsProfileSetup: needsProfileSetup ?? this.needsProfileSetup,
      verificationId: clearVerificationId
          ? null
          : (verificationId ?? this.verificationId),
      resendToken:
          clearResendToken ? null : (resendToken ?? this.resendToken),
      pendingPhone:
          clearPendingPhone ? null : (pendingPhone ?? this.pendingPhone),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages unified Firebase Phone OTP + Google Sign-In and new-user onboarding.
class AuthNotifier extends Notifier<AuthState> {
  static const String _googleServerClientId =
      '867153936561-q6vmcr2btubfra9a6dm4ql977bb7n144.apps.googleusercontent.com';

  final UserProfileStorage _profileStorage = const UserProfileStorage();
  StreamSubscription<User?>? _authSubscription;
  bool _googleInitialized = false;
  bool _isCompletingSignIn = false;
  int _activeRequestId = 0;

  @override
  AuthState build() {
    ref.onDispose(() {
      _authSubscription?.cancel();
      _authSubscription = null;
    });

    if (Firebase.apps.isEmpty) {
      return const AuthState();
    }

    final auth = FirebaseAuth.instance;
    final currentUser = auth.currentUser;

    _authSubscription = auth.authStateChanges().listen((user) {
      if (user == null) {
        state = state.copyWith(
          clearUser: true,
          clearProfile: true,
          needsProfileSetup: false,
        );
      } else if (!_isCompletingSignIn && state.user?.uid != user.uid) {
        state = state.copyWith(user: user);
        unawaited(_loadProfileForUser(user));
      }
    });

    if (currentUser != null) {
      Future.microtask(() => _loadProfileForUser(currentUser));
    }

    return AuthState(user: currentUser);
  }

  Future<void> _loadProfileForUser(User user) async {
    final stored = await _profileStorage.load(user.uid);
    if (!ref.mounted) return;
    if (stored != null) {
      state = state.copyWith(profile: stored);
    } else {
      state = state.copyWith(
        profile: UserProfile(
          uid: user.uid,
          displayName: user.displayName,
          phoneNumber: user.phoneNumber,
          email: user.email,
          photoUrl: user.photoURL,
        ),
      );
    }
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: _googleServerClientId,
    );
    _googleInitialized = true;
  }

  /// Prepares the auth sheet when opened by the user.
  void prepareFlow() {
    _activeRequestId++;
    if (state.isSignedIn && state.needsProfileSetup) {
      state = state.copyWith(
        step: AuthStep.completeProfile,
        isLoading: false,
        isGoogleLoading: false,
        clearError: true,
      );
      return;
    }
    state = state.copyWith(
      step: AuthStep.phoneInput,
      isLoading: false,
      isGoogleLoading: false,
      clearVerificationId: true,
      clearResendToken: true,
      clearError: true,
    );
  }

  /// Sends a 6-digit OTP to [phoneNumber] (E.164 format, e.g. `+916383568511`).
  Future<bool> sendOtp({
    required String phoneNumber,
    bool isResend = false,
  }) async {
    if (Firebase.apps.isEmpty) {
      state = state.copyWith(
        errorMessage:
            'Firebase is not configured yet. Please check google-services.json.',
      );
      return false;
    }

    final requestId = ++_activeRequestId;
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      pendingPhone: phoneNumber,
    );

    debugPrint('[Auth] sendOtp start (req=$requestId, phone=$phoneNumber)');
    final completer = Completer<bool>();

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        forceResendingToken: isResend ? state.resendToken : null,
        verificationCompleted: (PhoneAuthCredential credential) async {
          if (requestId != _activeRequestId) return;
          debugPrint('[Auth] verificationCompleted (req=$requestId)');
          try {
            await _completeSignIn(credential);
            if (!completer.isCompleted) completer.complete(true);
          } on FirebaseAuthException catch (e) {
            state = state.copyWith(
              isLoading: false,
              errorMessage: _mapAuthError(e),
            );
            if (!completer.isCompleted) completer.complete(false);
          } catch (_) {
            state = state.copyWith(
              isLoading: false,
              errorMessage: 'Automatic verification failed. Please enter OTP.',
            );
            if (!completer.isCompleted) completer.complete(false);
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          if (requestId != _activeRequestId) return;
          debugPrint(
            '[Auth] verificationFailed (req=$requestId): ${e.code} - ${e.message}',
          );
          state = state.copyWith(
            isLoading: false,
            errorMessage: _mapAuthError(e),
          );
          if (!completer.isCompleted) completer.complete(false);
        },
        codeSent: (String verificationId, int? resendToken) {
          if (requestId != _activeRequestId) return;
          debugPrint('[Auth] codeSent (req=$requestId)');
          state = state.copyWith(
            isLoading: false,
            step: AuthStep.otpVerify,
            verificationId: verificationId,
            resendToken: resendToken,
            clearError: true,
          );
          if (!completer.isCompleted) completer.complete(true);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          if (requestId != _activeRequestId) return;
          debugPrint('[Auth] codeAutoRetrievalTimeout (req=$requestId)');
          state = state.copyWith(verificationId: verificationId);
        },
      );
    } on FirebaseAuthException catch (e) {
      if (requestId != _activeRequestId) return false;
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapAuthError(e),
      );
      if (!completer.isCompleted) completer.complete(false);
    } catch (_) {
      if (requestId != _activeRequestId) return false;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Unable to send OTP right now. Please try again.',
      );
      if (!completer.isCompleted) completer.complete(false);
    }

    return completer.future;
  }

  /// Verifies the 6-digit [smsCode] and routes new users to profile setup.
  Future<bool> verifyOtp(String smsCode) async {
    if (Firebase.apps.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Firebase is not configured yet.',
      );
      return false;
    }

    final verificationId = state.verificationId;
    if (verificationId == null || verificationId.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please request an OTP first.',
      );
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );
      await _completeSignIn(credential);
      return true;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapAuthError(e),
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'OTP verification failed. Please try again.',
      );
      return false;
    }
  }

  /// Authenticates with Google and signs in to Firebase.
  Future<bool> signInWithGoogle() async {
    if (Firebase.apps.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Firebase is not configured yet.',
      );
      return false;
    }

    state = state.copyWith(isGoogleLoading: true, clearError: true);

    try {
      await _ensureGoogleInitialized();
      final googleUser = await GoogleSignIn.instance.authenticate();
      final idToken = googleUser.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        state = state.copyWith(
          isGoogleLoading: false,
          errorMessage: 'Google Sign-In did not return a valid token.',
        );
        return false;
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      await _completeSignIn(credential);
      return true;
    } on GoogleSignInException catch (e) {
      debugPrint('[Auth] GoogleSignInException: ${e.code} - ${e.description}');
      final isCanceled = e.code == GoogleSignInExceptionCode.canceled;
      state = state.copyWith(
        isGoogleLoading: false,
        errorMessage: isCanceled
            ? null
            : 'Google Sign-In failed. Please try again.',
        clearError: isCanceled,
      );
      return false;
    } on FirebaseAuthException catch (e) {
      debugPrint('[Auth] Google FirebaseAuthException: ${e.code} ${e.message}');
      state = state.copyWith(
        isGoogleLoading: false,
        errorMessage: _mapAuthError(e),
      );
      return false;
    } catch (e) {
      debugPrint('[Auth] Google Sign-In unexpected error: $e');
      state = state.copyWith(
        isGoogleLoading: false,
        errorMessage: 'Unable to sign in with Google right now.',
      );
      return false;
    }
  }

  /// Checks whether this user already has saved profile details.
  ///
  /// Returning users go straight inside; new users proceed to profile setup.
  Future<void> _completeSignIn(AuthCredential credential) async {
    _isCompletingSignIn = true;
    try {
      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        state = state.copyWith(
          isLoading: false,
          isGoogleLoading: false,
          errorMessage: 'Unable to load account details. Please try again.',
        );
        return;
      }

      final stored = await _profileStorage.load(user.uid);
      final isNewFirebaseUser =
          userCredential.additionalUserInfo?.isNewUser ?? false;

      final hasSavedProfile = stored != null && stored.isCompleted;
      final profile = stored ??
          UserProfile(
            uid: user.uid,
            displayName: user.displayName,
            phoneNumber: user.phoneNumber,
            email: user.email,
            photoUrl: user.photoURL,
          );

      final shouldCollectDetails = isNewFirebaseUser || !hasSavedProfile;

      debugPrint(
        '[Auth] signIn success (uid=${user.uid}, isNew=$isNewFirebaseUser, '
        'hasSaved=$hasSavedProfile, collect=$shouldCollectDetails)',
      );

      state = state.copyWith(
        user: user,
        profile: profile,
        isLoading: false,
        isGoogleLoading: false,
        needsProfileSetup: shouldCollectDetails,
        step: shouldCollectDetails
            ? AuthStep.completeProfile
            : AuthStep.phoneInput,
        clearVerificationId: true,
        clearResendToken: true,
        clearPendingPhone: true,
        clearError: true,
      );
    } finally {
      _isCompletingSignIn = false;
    }
  }

  /// Saves the new user's name, gender, and optional profile photo.
  Future<bool> completeProfile({
    required String displayName,
    UserGender? gender,
    String? photoPath,
    bool clearPhotoPath = false,
  }) async {
    final user = state.user;
    if (user == null) return false;

    final trimmedName = displayName.trim();
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      }
      final updatedUser = FirebaseAuth.instance.currentUser ?? user;

      final baseProfile = state.profile ??
          UserProfile(
            uid: updatedUser.uid,
            phoneNumber: updatedUser.phoneNumber,
            email: updatedUser.email,
            photoUrl: updatedUser.photoURL,
          );

      final updatedProfile = baseProfile.copyWith(
        displayName: trimmedName.isNotEmpty
            ? trimmedName
            : (updatedUser.displayName ?? baseProfile.displayName),
        phoneNumber: updatedUser.phoneNumber ?? baseProfile.phoneNumber,
        email: updatedUser.email ?? baseProfile.email,
        photoUrl: updatedUser.photoURL ?? baseProfile.photoUrl,
        gender: gender,
        photoPath: photoPath,
        clearPhotoPath: clearPhotoPath,
        isCompleted: true,
      );

      await _profileStorage.save(updatedProfile);

      state = state.copyWith(
        user: updatedUser,
        profile: updatedProfile,
        isLoading: false,
        needsProfileSetup: false,
        step: AuthStep.phoneInput,
        clearError: true,
      );
      return true;
    } catch (e) {
      debugPrint('[Auth] completeProfile error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Could not save your profile. Please try again.',
      );
      return false;
    }
  }

  /// Skips optional fields and marks onboarding complete.
  Future<void> skipProfileSetup() async {
    final user = state.user;
    if (user == null) return;

    final baseProfile = state.profile ??
        UserProfile(
          uid: user.uid,
          displayName: user.displayName,
          phoneNumber: user.phoneNumber,
          email: user.email,
          photoUrl: user.photoURL,
        );
    final updatedProfile = baseProfile.copyWith(isCompleted: true);
    await _profileStorage.save(updatedProfile);

    state = state.copyWith(
      profile: updatedProfile,
      needsProfileSetup: false,
      step: AuthStep.phoneInput,
      clearError: true,
    );
  }

  /// Returns from OTP step back to mobile number entry.
  void backToPhoneInput() {
    _activeRequestId++;
    state = state.copyWith(
      step: AuthStep.phoneInput,
      isLoading: false,
      clearVerificationId: true,
      clearResendToken: true,
      clearError: true,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Clears saved local profile details so the onboarding screen shows again.
  ///
  /// TODO(testing): Remove once testing is complete.
  Future<void> clearSavedProfilesForTesting() async {
    await _profileStorage.clearAll();
    state = state.copyWith(
      clearProfile: true,
      needsProfileSetup: state.isSignedIn,
    );
  }

  /// Signs out from both Firebase Auth and Google Sign-In.
  Future<void> signOut() async {
    if (Firebase.apps.isEmpty) return;
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {
      // Ignore Google sign-out errors if user logged in via phone OTP.
    }
    await FirebaseAuth.instance.signOut();
    _activeRequestId++;
    state = const AuthState();
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return 'Please enter a valid mobile number with country code.';
      case 'invalid-verification-code':
        return 'Incorrect OTP. Please check and try again.';
      case 'session-expired':
        return 'OTP has expired. Please request a new one.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again after a few minutes.';
      case 'quota-exceeded':
        return 'SMS quota exceeded. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled in Firebase Console.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      case 'app-not-authorized':
      case 'missing-client-identifier':
        return 'Android app SHA fingerprint is missing in Firebase Console.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email using another method.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
