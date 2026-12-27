import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinput/pinput.dart';
import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/core/widgets/app_loader.dart';
import 'package:trustcart/features/auth/domain/entities/user_profile.dart';
import 'package:trustcart/features/auth/presentation/providers/auth_provider.dart';
import 'package:trustcart/features/auth/presentation/widgets/google_sign_in_button.dart';
import 'package:trustcart/features/auth/presentation/widgets/profile_avatar_widget.dart';

/// Unified, animated Phone OTP + Google Sign-In and new-user onboarding flow.
class PhoneAuthPage extends ConsumerStatefulWidget {
  const PhoneAuthPage({super.key});

  @override
  ConsumerState<PhoneAuthPage> createState() => _PhoneAuthPageState();
}

class _PhoneAuthPageState extends ConsumerState<PhoneAuthPage> {
  final _phoneFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _profileFormKey = GlobalKey<FormState>();

  final _countryCodeController = TextEditingController(text: '+91');
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _nameController = TextEditingController();
  final _imagePicker = ImagePicker();

  UserGender? _selectedGender;
  String? _pickedPhotoPath;
  bool _removedPhoto = false;
  bool _prefilledName = false;
  Timer? _resendTimer;
  int _resendSeconds = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authProvider.notifier).prepareFlow();
        _syncProfileDefaults(ref.read(authProvider));
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _countryCodeController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  String get _fullPhoneNumber {
    final code = _countryCodeController.text.trim();
    final normalizedCode = code.startsWith('+') ? code : '+$code';
    final digits = _phoneController.text.replaceAll(RegExp(r'[^\d]'), '');
    return '$normalizedCode$digits';
  }

  void _syncProfileDefaults(AuthState state) {
    if (_prefilledName) return;
    final name = state.profile?.displayName ?? state.user?.displayName ?? '';
    if (name.trim().isNotEmpty) {
      _nameController.text = name.trim();
      _prefilledName = true;
    }
    _selectedGender ??= state.profile?.gender;
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onSendOtp({bool isResend = false}) async {
    if (!isResend && !(_phoneFormKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    final ok = await ref
        .read(authProvider.notifier)
        .sendOtp(phoneNumber: _fullPhoneNumber, isResend: isResend);

    if (!mounted) return;
    if (ok && ref.read(authProvider).step == AuthStep.otpVerify) {
      _otpController.clear();
      _startResendCooldown();
    }
  }

  Future<void> _onVerifyOtp() async {
    if (!(_otpFormKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    await ref.read(authProvider.notifier).verifyOtp(_otpController.text);
  }

  Future<void> _onGoogleSignIn() async {
    FocusScope.of(context).unfocus();
    await ref.read(authProvider.notifier).signInWithGoogle();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 600,
      );
      if (file == null || !mounted) return;
      setState(() {
        _pickedPhotoPath = file.path;
        _removedPhoto = false;
      });
    } catch (_) {
      if (mounted) {
        _showToast('Unable to access photo. Please check permissions.');
      }
    }
  }

  void _openPhotoPickerSheet(bool hasAnyPhoto) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profile Photo',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppTheme.primaryPurple,
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppTheme.primaryPurple,
                ),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              if (hasAnyPhoto)
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppTheme.badgeCrimson,
                  ),
                  title: const Text(
                    'Remove Photo',
                    style: TextStyle(color: AppTheme.badgeCrimson),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    setState(() {
                      _pickedPhotoPath = null;
                      _removedPhoto = true;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onCompleteProfile() async {
    if (!(_profileFormKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    final ok = await ref
        .read(authProvider.notifier)
        .completeProfile(
          displayName: _nameController.text,
          gender: _selectedGender,
          photoPath: _pickedPhotoPath,
          clearPhotoPath: _removedPhoto,
        );
    if (!mounted || !ok) return;
    _showToast('Welcome to ${ApiConstants.appName}!');
    Navigator.of(context).pop(true);
  }

  Future<void> _onSkipProfile() async {
    await ref.read(authProvider.notifier).skipProfileSetup();
    if (!mounted) return;
    _showToast('Welcome to ${ApiConstants.appName}!');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (!mounted) return;

      final justSignedIn = !(previous?.isSignedIn ?? false) && next.isSignedIn;
      if (justSignedIn && !next.isBusy) {
        if (!next.needsProfileSetup) {
          _showToast('Welcome back to ${ApiConstants.appName}!');
          Navigator.of(context).pop(true);
          return;
        }
        _syncProfileDefaults(next);
      }
    });

    final authState = ref.watch(authProvider);
    final step = authState.step;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: PopScope(
        canPop: step != AuthStep.completeProfile,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (step == AuthStep.completeProfile) {
            _onSkipProfile();
          }
        },
        child: Scaffold(
          backgroundColor: AppTheme.surfaceLight,
          body: SingleChildScrollView(
            child: Column(
              children: [
                _HeroHeader(
                  step: step,
                  canGoBack: step != AuthStep.completeProfile,
                  onBack: () {
                    if (step == AuthStep.otpVerify) {
                      _resendTimer?.cancel();
                      setState(() => _resendSeconds = 0);
                      ref.read(authProvider.notifier).backToPhoneInput();
                    } else {
                      Navigator.of(context).maybePop();
                    }
                  },
                ),
                Transform.translate(
                  offset: const Offset(0, -36),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: Breakpoints.tablet,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child:
                            Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    22,
                                    26,
                                    22,
                                    24,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(
                                      color: AppTheme.borderSubtle,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.primaryPurple
                                            .withValues(alpha: 0.08),
                                        blurRadius: 30,
                                        offset: const Offset(0, 12),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (authState.errorMessage != null) ...[
                                        _ErrorBanner(
                                              message: authState.errorMessage!,
                                            )
                                            .animate()
                                            .fadeIn(duration: 220.ms)
                                            .shakeX(
                                              hz: 3,
                                              amount: 4,
                                              duration: 280.ms,
                                            ),
                                        const SizedBox(height: 16),
                                      ],
                                      AnimatedSwitcher(
                                        duration: const Duration(
                                          milliseconds: 320,
                                        ),
                                        switchInCurve: Curves.easeOutCubic,
                                        switchOutCurve: Curves.easeInCubic,
                                        transitionBuilder: (child, animation) =>
                                            FadeTransition(
                                              opacity: animation,
                                              child: SlideTransition(
                                                position: Tween<Offset>(
                                                  begin: const Offset(0, 0.05),
                                                  end: Offset.zero,
                                                ).animate(animation),
                                                child: child,
                                              ),
                                            ),
                                        child: switch (step) {
                                          AuthStep.phoneInput =>
                                            _buildPhoneStep(authState),
                                          AuthStep.otpVerify => _buildOtpStep(
                                            authState,
                                          ),
                                          AuthStep.completeProfile =>
                                            _buildCompleteProfileStep(
                                              authState,
                                            ),
                                        },
                                      ),
                                    ],
                                  ),
                                )
                                .animate()
                                .fadeIn(duration: 360.ms)
                                .slideY(
                                  begin: 0.06,
                                  end: 0,
                                  curve: Curves.easeOut,
                                ),
                      ),
                    ),
                  ),
                ),
                if (step == AuthStep.phoneInput)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 28),
                    child: _TrustBadgesRow(),
                  ).animate().fadeIn(delay: 200.ms, duration: 350.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneStep(AuthState authState) {
    final theme = Theme.of(context);

    return Form(
      key: _phoneFormKey,
      child: Column(
        key: const ValueKey('step-phone'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Enter mobile number',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'We’ll verify it with a quick 6-digit OTP.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 62,
                child: TextFormField(
                  controller: _countryCodeController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d+]')),
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Code',
                    hintText: '+91',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 16,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return 'Req.';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _onSendOtp(),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(12),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    hintText: '10-digit number',
                    prefixIcon: Icon(Icons.phone_iphone_rounded, size: 20),
                    prefixIconConstraints: BoxConstraints(
                      minWidth: 38,
                      minHeight: 0,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 16,
                    ),
                  ),
                  validator: (value) {
                    final digits =
                        value?.replaceAll(RegExp(r'[^\d]'), '') ?? '';
                    if (digits.length < 7) {
                      return 'Enter a valid mobile number';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: IgnorePointer(
              ignoring: authState.isBusy,
              child: FilledButton(
                onPressed: () {
                  if (!authState.isBusy) _onSendOtp();
                },
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: authState.isLoading
                    ? const AppLoader.button()
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Send OTP',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 19),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'OR',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 18),
          GoogleSignInButton(
            isLoading: authState.isGoogleLoading,
            onPressed: authState.isBusy ? null : _onGoogleSignIn,
          ),
        ],
      ),
    );
  }

  Widget _buildOtpStep(AuthState authState) {
    final theme = Theme.of(context);
    final phone = authState.pendingPhone ?? _fullPhoneNumber;

    final basePinTheme = PinTheme(
      width: 42,
      height: 42,
      textStyle: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: AppTheme.textPrimary,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderSubtle, width: 1.3),
      ),
    );

    final focusedPinTheme = basePinTheme.copyWith(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.primaryPurple, width: 1.8),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPurple.withValues(alpha: 0.14),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    final submittedPinTheme = basePinTheme.copyWith(
      decoration: BoxDecoration(
        color: AppTheme.primaryPurple.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.primaryPurple.withValues(alpha: 0.5),
          width: 1.4,
        ),
      ),
    );

    final errorPinTheme = basePinTheme.copyWith(
      decoration: BoxDecoration(
        color: AppTheme.badgeCrimson.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.badgeCrimson, width: 1.5),
      ),
    );

    return Form(
      key: _otpFormKey,
      child: Column(
        key: const ValueKey('step-otp'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Verify OTP',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.primaryPurple.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.sms_outlined,
                  size: 18,
                  color: AppTheme.primaryPurple,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Code sent to $phone',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: authState.isBusy
                      ? null
                      : () {
                          _resendTimer?.cancel();
                          setState(() => _resendSeconds = 0);
                          ref.read(authProvider.notifier).backToPhoneInput();
                        },
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Change'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Pinput(
            length: 6,
            controller: _otpController,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            keyboardType: TextInputType.number,
            autofocus: true,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            defaultPinTheme: basePinTheme,
            focusedPinTheme: focusedPinTheme,
            submittedPinTheme: submittedPinTheme,
            errorPinTheme: errorPinTheme,
            pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
            validator: (value) {
              if (value == null || value.trim().length != 6) {
                return 'Please enter the 6-digit OTP';
              }
              return null;
            },
            onCompleted: (_) {
              if (!authState.isBusy) {
                _onVerifyOtp();
              }
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: IgnorePointer(
              ignoring: authState.isBusy,
              child: FilledButton(
                onPressed: () {
                  if (!authState.isBusy) _onVerifyOtp();
                },
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: authState.isLoading
                    ? const AppLoader.button()
                    : const Text(
                        'Verify & Continue',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: authState.isBusy || _resendSeconds > 0
                  ? null
                  : () => _onSendOtp(isResend: true),
              child: Text(
                _resendSeconds > 0
                    ? 'Resend OTP in ${_resendSeconds}s'
                    : 'Resend OTP',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteProfileStep(AuthState authState) {
    final theme = Theme.of(context);
    final effectivePhotoPath = _removedPhoto
        ? null
        : (_pickedPhotoPath ?? authState.profile?.photoPath);
    final effectivePhotoUrl = _removedPhoto
        ? null
        : (authState.user?.photoURL ?? authState.profile?.photoUrl);
    final hasAnyPhoto =
        (effectivePhotoPath?.isNotEmpty ?? false) ||
        (effectivePhotoUrl?.isNotEmpty ?? false);

    return Form(
      key: _profileFormKey,
      child: Column(
        key: const ValueKey('step-profile'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Complete your profile',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Personalize your ${ApiConstants.appName} experience.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Material(
                  shape: const CircleBorder(),
                  color: Colors.transparent,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _openPhotoPickerSheet(hasAnyPhoto),
                    child: Ink(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryPurple,
                            AppTheme.accentAmber.withValues(alpha: 0.9),
                          ],
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: ProfileAvatarWidget(
                          radius: 46,
                          photoPath: effectivePhotoPath,
                          photoUrl: effectivePhotoUrl,
                          displayName: _nameController.text,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: AppTheme.primaryPurple,
                    shape: const CircleBorder(
                      side: BorderSide(color: Colors.white, width: 2.5),
                    ),
                    elevation: 2,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _openPhotoPickerSheet(hasAnyPhoto),
                      child: const SizedBox(
                        width: 34,
                        height: 34,
                        child: Icon(
                          Icons.camera_alt_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              hasAnyPhoto
                  ? 'Tap to change photo'
                  : 'Add profile photo (optional)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'Enter your name',
              prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
              prefixIconConstraints: BoxConstraints(minWidth: 42, minHeight: 0),
            ),
            validator: (value) {
              if (value == null || value.trim().length < 2) {
                return 'Please enter your name';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          Text(
            'Gender',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _GenderCard(
                  icon: Icons.male_rounded,
                  label: UserGender.male.label,
                  selected: _selectedGender == UserGender.male,
                  onTap: () =>
                      setState(() => _selectedGender = UserGender.male),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GenderCard(
                  icon: Icons.female_rounded,
                  label: UserGender.female.label,
                  selected: _selectedGender == UserGender.female,
                  onTap: () =>
                      setState(() => _selectedGender = UserGender.female),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _GenderCard(
                  icon: Icons.wc_rounded,
                  label: UserGender.other.label,
                  selected: _selectedGender == UserGender.other,
                  onTap: () =>
                      setState(() => _selectedGender = UserGender.other),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: IgnorePointer(
              ignoring: authState.isBusy,
              child: FilledButton(
                onPressed: () {
                  if (!authState.isBusy) _onCompleteProfile();
                },
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: authState.isLoading
                    ? const AppLoader.button()
                    : const Text(
                        'Continue to TrustCart',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: authState.isBusy ? null : _onSkipProfile,
              child: const Text('Skip for now'),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.step,
    required this.canGoBack,
    required this.onBack,
  });

  final AuthStep step;
  final bool canGoBack;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final stepIndex = step.index;
    final subtitle = switch (step) {
      AuthStep.phoneInput => 'Login or create your account in seconds',
      AuthStep.otpVerify => 'One quick step to secure your account',
      AuthStep.completeProfile => 'Welcome aboard! Tell us a little about you',
    };

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.primaryPurple, Color(0xFF2B126E)],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              right: -34,
              top: -34,
              child: Container(
                width: 145,
                height: 145,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              left: -26,
              bottom: 14,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.accentAmber.withValues(alpha: 0.18),
                ),
              ),
            ),
            Positioned(
              right: 26,
              bottom: -22,
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.badgeCrimson.withValues(alpha: 0.22),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 62),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: canGoBack
                          ? IconButton(
                              onPressed: onBack,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.14,
                                ),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.arrow_back_rounded),
                            )
                          : const SizedBox(height: 40),
                    ),
                    const SizedBox(height: 4),
                    Container(
                          width: 68,
                          height: 68,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.16),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/logo.webp',
                            fit: BoxFit.contain,
                          ),
                        )
                        .animate()
                        .scale(
                          begin: const Offset(0.85, 0.85),
                          end: const Offset(1, 1),
                          duration: 420.ms,
                          curve: Curves.easeOutBack,
                        )
                        .fadeIn(duration: 300.ms),
                    const SizedBox(height: 14),
                    Text(
                      'Welcome to ${ApiConstants.appName}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.86),
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        final active = index == stepIndex;
                        final done = index < stepIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active
                                ? AppTheme.accentAmber
                                : done
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.primaryPurple.withValues(alpha: 0.08)
                : AppTheme.surfaceLight,
            borderRadius: radius,
            border: Border.all(
              color: selected ? AppTheme.primaryPurple : AppTheme.borderSubtle,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 24,
                color: selected ? AppTheme.primaryPurple : AppTheme.textMuted,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected
                      ? AppTheme.primaryPurple
                      : AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.badgeCrimson.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.badgeCrimson.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 19,
            color: AppTheme.badgeCrimson,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.badgeCrimson,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrustBadgesRow extends StatelessWidget {
  const _TrustBadgesRow();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.verified_user_outlined, 'Secure Login'),
      (Icons.flash_on_outlined, 'Fast Checkout'),
      (Icons.workspace_premium_outlined, '100% Genuine'),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: items
          .map(
            (item) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.$1, size: 16, color: AppTheme.textMuted),
                const SizedBox(width: 4),
                Text(
                  item.$2,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          )
          .toList(),
    );
  }
}
