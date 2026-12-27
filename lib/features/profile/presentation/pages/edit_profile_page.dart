import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/core/widgets/app_loader.dart';
import 'package:trustcart/features/auth/domain/entities/user_profile.dart';
import 'package:trustcart/features/auth/presentation/providers/auth_provider.dart';
import 'package:trustcart/features/auth/presentation/widgets/profile_avatar_widget.dart';

/// Clean, modern screen for editing the user's name, gender, and profile photo.
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _imagePicker = ImagePicker();

  UserGender? _selectedGender;
  String? _pickedPhotoPath;
  bool _removedPhoto = false;
  bool _isSaving = false;

  late final String _initialName;
  late final UserGender? _initialGender;
  late final bool _hadInitialPhoto;

  bool get _hasChanges {
    final nameChanged = _nameController.text.trim() != _initialName;
    final genderChanged = _selectedGender != _initialGender;
    final photoChanged =
        _pickedPhotoPath != null || (_removedPhoto && _hadInitialPhoto);
    return nameChanged || genderChanged || photoChanged;
  }

  @override
  void initState() {
    super.initState();
    final authState = ref.read(authProvider);
    final initialName =
        (authState.profile?.displayName ?? authState.user?.displayName ?? '')
            .trim();
    _initialName = initialName;
    _initialGender = authState.profile?.gender;
    _hadInitialPhoto =
        (authState.profile?.photoPath?.isNotEmpty ?? false) ||
        (authState.user?.photoURL?.isNotEmpty ?? false) ||
        (authState.profile?.photoUrl?.isNotEmpty ?? false);

    _nameController.text = initialName;
    _selectedGender = _initialGender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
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
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPurple.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.photo_library_outlined,
                    color: AppTheme.primaryPurple,
                  ),
                ),
                title: const Text(
                  'Choose from Gallery',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 4),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPurple.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppTheme.primaryPurple,
                  ),
                ),
                title: const Text(
                  'Take a Photo',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              if (hasAnyPhoto) ...[
                const SizedBox(height: 4),
                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.badgeCrimson.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppTheme.badgeCrimson,
                    ),
                  ),
                  title: const Text(
                    'Remove Photo',
                    style: TextStyle(
                      color: AppTheme.badgeCrimson,
                      fontWeight: FontWeight.w600,
                    ),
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
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onSave() async {
    if (!_hasChanges) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    final ok = await ref
        .read(authProvider.notifier)
        .completeProfile(
          displayName: _nameController.text,
          gender: _selectedGender,
          photoPath: _pickedPhotoPath,
          clearPhotoPath: _removedPhoto,
        );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      _showToast('Profile updated successfully.');
      Navigator.of(context).pop(true);
    } else {
      final error = ref.read(authProvider).errorMessage;
      _showToast(error ?? 'Could not update profile. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final profile = authState.profile;

    final effectivePhotoPath = _removedPhoto
        ? null
        : (_pickedPhotoPath ?? profile?.photoPath);
    final effectivePhotoUrl = _removedPhoto
        ? null
        : (user?.photoURL ?? profile?.photoUrl);
    final hasAnyPhoto =
        (effectivePhotoPath?.isNotEmpty ?? false) ||
        (effectivePhotoUrl?.isNotEmpty ?? false);

    final isPhoneAccount = user?.phoneNumber?.isNotEmpty ?? false;
    final accountContact = isPhoneAccount
        ? user!.phoneNumber!
        : (user?.email?.isNotEmpty ?? false)
        ? user!.email!
        : null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppTheme.surfaceLight,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _EditProfileHeader(
                      displayName: _nameController.text,
                      photoPath: effectivePhotoPath,
                      photoUrl: effectivePhotoUrl,
                      hasAnyPhoto: hasAnyPhoto,
                      onBack: () => Navigator.of(context).maybePop(),
                      onTapPhoto: () => _openPhotoPickerSheet(hasAnyPhoto),
                    ),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: Breakpoints.tablet,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: AppTheme.borderSubtle,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.03,
                                        ),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'PERSONAL DETAILS',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: AppTheme.textPrimary,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.9,
                                            ),
                                      ),
                                      const SizedBox(height: 14),
                                      TextFormField(
                                        controller: _nameController,
                                        textCapitalization:
                                            TextCapitalization.words,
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
                                          fillColor: Colors.white,
                                          prefixIcon: Icon(
                                            Icons.person_outline_rounded,
                                            size: 20,
                                          ),
                                          prefixIconConstraints: BoxConstraints(
                                            minWidth: 42,
                                            minHeight: 0,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().length < 2) {
                                            return 'Please enter your name';
                                          }
                                          return null;
                                        },
                                      ),
                                      if (accountContact != null) ...[
                                        const SizedBox(height: 16),
                                        TextFormField(
                                          key: ValueKey(accountContact),
                                          initialValue: accountContact,
                                          enabled: false,
                                          maxLines: 1,
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w500,
                                            color: AppTheme.textMuted,
                                          ),
                                          decoration: InputDecoration(
                                            labelText: isPhoneAccount
                                                ? 'Mobile Number'
                                                : 'Email Address',
                                            prefixIcon: Icon(
                                              isPhoneAccount
                                                  ? Icons.phone_iphone_rounded
                                                  : Icons.mail_outline_rounded,
                                              size: 20,
                                            ),
                                            prefixIconConstraints:
                                                const BoxConstraints(
                                                  minWidth: 42,
                                                  minHeight: 0,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: AppTheme.borderSubtle,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.03,
                                        ),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'GENDER',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: AppTheme.textPrimary,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.9,
                                            ),
                                      ),
                                      const SizedBox(height: 14),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: _GenderCard(
                                              icon: Icons.male_rounded,
                                              label: UserGender.male.label,
                                              selected:
                                                  _selectedGender ==
                                                  UserGender.male,
                                              onTap: () => setState(
                                                () => _selectedGender =
                                                    UserGender.male,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: _GenderCard(
                                              icon: Icons.female_rounded,
                                              label: UserGender.female.label,
                                              selected:
                                                  _selectedGender ==
                                                  UserGender.female,
                                              onTap: () => setState(
                                                () => _selectedGender =
                                                    UserGender.female,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: _GenderCard(
                                              icon: Icons.wc_rounded,
                                              label: UserGender.other.label,
                                              selected:
                                                  _selectedGender ==
                                                  UserGender.other,
                                              onTap: () => setState(
                                                () => _selectedGender =
                                                    UserGender.other,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(
                  top: BorderSide(color: AppTheme.borderSubtle),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Breakpoints.tablet,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: IgnorePointer(
                          ignoring: _isSaving,
                          child: FilledButton(
                            onPressed: _hasChanges
                                ? () {
                                    if (!_isSaving) _onSave();
                                  }
                                : null,
                            style: FilledButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _isSaving
                                ? const AppLoader.button()
                                : const Text(
                                    'Save Changes',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditProfileHeader extends StatelessWidget {
  const _EditProfileHeader({
    required this.displayName,
    required this.photoPath,
    required this.photoUrl,
    required this.hasAnyPhoto,
    required this.onBack,
    required this.onTapPhoto,
  });

  final String displayName;
  final String? photoPath;
  final String? photoUrl;
  final bool hasAnyPhoto;
  final VoidCallback onBack;
  final VoidCallback onTapPhoto;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 48),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(30),
            ),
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
                    right: -36,
                    top: -42,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -26,
                    bottom: -16,
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.accentAmber.withValues(alpha: 0.18),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 22,
                    bottom: -24,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.badgeCrimson.withValues(alpha: 0.22),
                      ),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 68),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: onBack,
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.14,
                              ),
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          const Expanded(
                            child: Text(
                              'Edit Profile',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryPurple.withValues(alpha: 0.16),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onTapPhoto,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: ProfileAvatarWidget(
                        radius: 48,
                        photoPath: photoPath,
                        photoUrl: photoUrl,
                        displayName: displayName,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 2,
                bottom: 2,
                child: Material(
                  color: AppTheme.primaryPurple,
                  shape: const CircleBorder(
                    side: BorderSide(color: Colors.white, width: 2.5),
                  ),
                  elevation: 2,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onTapPhoto,
                    child: SizedBox(
                      width: 34,
                      height: 34,
                      child: Icon(
                        hasAnyPhoto
                            ? Icons.camera_alt_rounded
                            : Icons.add_a_photo_rounded,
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
      ],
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
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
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
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (selected)
                const Positioned(
                  top: 7,
                  right: 7,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: AppTheme.primaryPurple,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 26,
                      color: selected
                          ? AppTheme.primaryPurple
                          : AppTheme.textMuted,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: selected
                            ? AppTheme.primaryPurple
                            : AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
