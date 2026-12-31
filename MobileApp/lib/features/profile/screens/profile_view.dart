import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../constants/api_routes.dart';
import '../../../constants/constants.dart';
import '../../../constants/user_roles.dart';
import '../../../data/api/countries_api_service.dart';
import '../../../data/models/country_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repo/country_repo.dart';
import '../../../domain/auth/auth_provider.dart';
import '../../../domain/services/shared_pref_service.dart';
import '../../../domain/user/user_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/get_it_instance.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/appbars/common_app_bar.dart';
import '../../../widgets/buttons/circle_icon_button.dart';
import '../../../widgets/buttons/primary_button.dart';
import '../../../widgets/buttons/secondary_button.dart';
import '../../../widgets/inputs/input_box.dart';
import '../../../widgets/legal_links.dart';
import '../../../widgets/snackbar/custom_snackbar.dart';

class ProfileView extends StatefulHookConsumerWidget {
  const ProfileView({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ProfileViewState();
}

class _ProfileViewState extends ConsumerState<ProfileView> {
  final userNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  late final CountryRepo _countryRepo;

  List<CountryModel> _countries = [];

  String? _selectedCountryId;

  bool _isLoadingLocation = false;

  @override
  void dispose() {
    userNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final sharedPrefService = getIt.get<SharedPrefService>();
    _countryRepo = CountryRepo(
      sharedPrefService: sharedPrefService,
      countriesApiService: getIt.get<CountriesApiService>(),
    );
    final userState = ref.read(userProvider);
    if (userState.currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
        ref.read(userProvider.notifier).getCurrentUser();
      });
    } else {
      _prefillUserFields(userState.currentUser!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final role = ref.read(userProvider).role;
      if (role != UserRoles.salesman) {
        _loadLocationData();
      }
    });
  }

  void _prefillUserFields(UserModel user) {
    userNameController.text = user.fullName;
    emailController.text = user.email ?? '';
    phoneController.text = user.phone;
    addressController.text = user.address;
    _selectedCountryId = user.countryId;
  }

  Future<void> _loadLocationData() async {
    setState(() => _isLoadingLocation = true);
    final countries = await _countryRepo.getCountries();
    if (!mounted) return;

    setState(() => _countries = countries.where((e) => e.isActive).toList());

    if (!mounted) return;
    setState(() => _isLoadingLocation = false);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = useState<bool>(false);
    final userState = ref.watch(userProvider);
    final userNotifier = ref.read(userProvider.notifier);
    final isSalesman = userState.role == UserRoles.salesman;

    final profileImagePath = useState<String?>(null);

    useEffect(() {
      if (userState.currentUser == null) {
        userNotifier.getCurrentUser();
      } else {
        _prefillUserFields(userState.currentUser!);
        profileImagePath.value = null;
      }
      return null;
    }, [userState.currentUser]);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar.getAppBar(
        context,
        titleText: 'Profile Settings',
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ResponsiveContent.form(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Update your personal info & profile photo.',
                style: AppTypography.b5Regular.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: AppCardDecoration.decoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  width: 120,
                                  height: 120,
                                  decoration: const BoxDecoration(
                                    color: AppColors.grey200,
                                    shape: BoxShape.circle,
                                  ),
                                  child: _buildProfileImage(
                                    profileImagePath.value,
                                    userState.currentUser?.profileImage,
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: -40,
                                  left: 40,
                                  child: CircularIconButton(
                                    onPressed: () =>
                                        handleChangePhoto(profileImagePath),
                                    iconData: Icons.edit,
                                    rightPadding: 0,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Image recommendation text
                            Text(
                              'JPG, PNG up to ~2MB recommended.',
                              style: AppTypography.c2Regular.copyWith(
                                color: AppColors.grey500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Main content row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Right: User Information Section
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // User Name Field
                              InputBox(
                                label: 'User Name',
                                hintText: 'Enter your name',
                                controller: userNameController,
                                borderRadius: 8,
                              ),
                              const SizedBox(height: 20),
                              // Email Field
                              InputBox(
                                label: 'Email',
                                hintText: 'Enter your email',
                                controller: emailController,
                                keyboardType: TextInputType.emailAddress,
                                borderRadius: 8,
                              ),
                              const SizedBox(height: 20),
                              // Phone Number Field
                              InputBox(
                                label: 'Phone Number',
                                hintText: 'Enter your phone number',
                                controller: phoneController,
                                keyboardType: TextInputType.phone,
                                borderRadius: 8,
                              ),
                              const SizedBox(height: 20),
                              InputBox(
                                label: 'Address',
                                hintText: 'Enter your address',
                                controller: addressController,
                                multiLine: true,
                                borderRadius: 8,
                              ),
                              if (!isSalesman) ...[
                                const SizedBox(height: 20),
                                _ProfileDropdownField<String>(
                                  label: 'Country',
                                  value: _selectedCountryId,
                                  hintText: _isLoadingLocation
                                      ? 'Loading countries...'
                                      : 'Select country',
                                  items: _countries
                                      .map(
                                        (c) => DropdownMenuItem<String>(
                                          value: c.id,
                                          child: Text(
                                            c.name,
                                            style: AppTypography.b5Regular
                                                .copyWith(
                                              color: AppColors.grey900,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value == null) return;
                                    setState(() => _selectedCountryId = value);
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    // Action Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Reset Button
                        Expanded(
                          child: SecondaryButton(
                            text: 'Reset',
                            onPressed: () => resetForm(profileImagePath),
                            borderRadius: 8,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Save Changes Button
                        Expanded(
                          flex: 2,
                          child: PrimaryButton(
                            text: 'Save Changes',
                            onPressed: isLoading.value
                                ? () {}
                                : () => saveChanges(isLoading),
                            isLoading: isLoading.value,
                            borderRadius: 8,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            borderRadius: 8,
                            text: 'Logout',
                            onPressed: () async {
                              await ref.read(authProvider.notifier).logout();
                              CustomSnackBar.showSnack(
                                snackBarType: SnackBarType.success,
                                message: 'Logged out successfully',
                              );
                              if (context.mounted) {
                                RouterHelper.pushReplace(
                                  context,
                                  AppRoutes.signin.name,
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const LegalLinks(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImage(String? pickedImagePath, String? userProfileImage) {
    Widget noImageWidget = Center(
      child: Text(
        'No Image',
        style: AppTypography.b5Regular.copyWith(color: AppColors.grey500),
      ),
    );
    if (userProfileImage == null) {
      return noImageWidget;
    }
    if (pickedImagePath != null && pickedImagePath.isNotEmpty) {
      return ClipOval(
        clipBehavior: Clip.hardEdge,
        child: Image.file(
          File(pickedImagePath),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return noImageWidget;
          },
        ),
      );
    }
    return ClipOval(
      clipBehavior: Clip.hardEdge,
      child: Image.network(
        '${ApiRoutes.profileImagePrefix}/$userProfileImage',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return noImageWidget;
        },
      ),
    );
  }

  // Save changes
  Future<void> saveChanges(ValueNotifier<bool> isLoading) async {
    isLoading.value = true;
    var userName = userNameController.text.trim();
    var email = emailController.text.trim();
    var phone = phoneController.text.trim();
    var address = addressController.text.trim();
    if (userName.isEmpty) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'User name is required',
      );
      isLoading.value = false;
      return;
    }
    if (email.isEmpty) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Email is required',
      );
      isLoading.value = false;
      return;
    }
    if (phone.isEmpty) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Phone number is required',
      );
      isLoading.value = false;
      return;
    }
    if (address.isEmpty) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Address is required',
      );
      isLoading.value = false;
      return;
    }
    if (phone.length != 10 && phone.length != 13) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Enter 10 digits phone number.',
      );
      isLoading.value = false;
      return;
    }
    if (!phone.startsWith('+91')) {
      phone = '+91$phone';
    }
    final userNotifier = ref.read(userProvider.notifier);
    final userState = ref.watch(userProvider);
    final isSalesman = userState.role == UserRoles.salesman;
    final success = await userNotifier.updateUser(
      fullName: userName,
      email: email,
      phone: phone,
      address: address,
      countryId: isSalesman ? null : _selectedCountryId,
    );

    if (success) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.success,
        message: 'Profile updated successfully',
      );
    } else {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: userState.errorMessage ?? 'Failed to update profile',
      );
    }
    isLoading.value = false;
  }

  Future<void> handleChangePhoto(
    ValueNotifier<String?> profileImagePath,
  ) async {
    try {
      // image_picker uses the system photo picker (Android 13+ / iOS 14+),
      // which needs no READ_MEDIA_IMAGES / photo-library permission.
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image == null) {
        return;
      }

      final file = File(image.path);

      if (!await file.exists()) {
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.error,
          message: 'Selected image file not found.',
          maxLines: 2,
        );
        return;
      }

      final fileSize = await file.length();

      if (fileSize > maxImageSize) {
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.warring,
          message: 'Max 2MB image size allowed',
          maxLines: 2,
        );
        return;
      }

      profileImagePath.value = image.path;

      final userNotifier = ref.read(userProvider.notifier);
      final uploadSuccess = await userNotifier.uploadProfileImage(file);

      if (uploadSuccess) {
        final updatedState = ref.read(userProvider);
        if (updatedState.currentUser?.profileImage != null) {
          profileImagePath.value = updatedState.currentUser!.profileImage;
        }
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.success,
          message: 'Profile image uploaded successfully',
          maxLines: 2,
        );
      } else {
        profileImagePath.value = null;
        final errorState = ref.read(userProvider);
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.error,
          message: errorState.errorMessage ?? 'Failed to upload image',
          maxLines: 2,
        );
      }
    } on PlatformException catch (e) {
      String errorMessage = 'Failed to pick image.';
      if (e.code == 'photo_access_denied' || e.code == 'permission_denied') {
        errorMessage = 'Photo access denied. Please enable it in settings.';
      } else if (e.code == 'photo_picker_canceled') {
        return;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }

      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: errorMessage,
        maxLines: 2,
      );
    } catch (e) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Failed to pick image: ${e.toString()}',
        maxLines: 2,
      );
    }
  }

  void resetForm(ValueNotifier<String?> profileImagePath) {
    final userState = ref.watch(userProvider);
    if (userState.currentUser != null) {
      _prefillUserFields(userState.currentUser!);
      profileImagePath.value = userState.currentUser!.profileImage;
    }
  }
}

class _ProfileDropdownField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final String hintText;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  const _ProfileDropdownField({
    required this.label,
    required this.value,
    required this.hintText,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.b5Medium.copyWith(color: AppColors.grey900),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.grey200),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              dropdownColor: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              style: AppTypography.b5Regular.copyWith(color: AppColors.grey900),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.grey600,
              ),
              hint: Text(
                hintText,
                style: AppTypography.b5Regular.copyWith(
                  color: AppColors.grey500,
                ),
              ),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
