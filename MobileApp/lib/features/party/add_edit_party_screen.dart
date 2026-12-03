import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/api/city_api_service.dart';
import '../../data/api/countries_api_service.dart';
import '../../data/api/state_api_service.dart';
import '../../data/api/zone_api_service.dart';
import '../../data/models/cities_model.dart';
import '../../data/models/country_model.dart';
import '../../data/models/party_model.dart';
import '../../data/models/state_model.dart';
import '../../data/models/zone_model.dart';
import '../../data/repo/city_repo.dart';
import '../../data/repo/country_repo.dart';
import '../../data/repo/state_repo.dart';
import '../../data/repo/zone_repo.dart';
import '../../domain/parties/party_provider.dart';
import '../../domain/services/location_service.dart';
import '../../domain/services/shared_pref_service.dart';
import '../../domain/user/user_provider.dart';
import '../../routes/router_helper.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../../utils/get_it_instance.dart';
import '../../utils/responsive.dart';
import '../../widgets/app_card.dart';
import '../../widgets/appbars/common_app_bar.dart';
import '../../widgets/buttons/checkbox_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../widgets/inputs/input_box.dart';
import '../../widgets/snackbar/custom_snackbar.dart';

class AddEditPartyScreen extends ConsumerStatefulWidget {
  final PartyModel? editParty;

  const AddEditPartyScreen({super.key, this.editParty});

  bool get isEdit => editParty != null;

  @override
  ConsumerState<AddEditPartyScreen> createState() => _AddEditPartyScreenState();
}

class _AddEditPartyScreenState extends ConsumerState<AddEditPartyScreen> {
  final _formKey = GlobalKey<FormState>();

  final _partyNameController = TextEditingController();
  final _tradeNameController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _billingAddressController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _gstController = TextEditingController();
  final _panController = TextEditingController();
  final _creditDaysController = TextEditingController();
  final _preferredCourierController = TextEditingController();

  late final CountryRepo _countryRepo;
  late final StateRepo _stateRepo;
  late final CityRepo _cityRepo;
  late final ZoneRepo _zoneRepo;
  final LocationService _locationService = getIt.get<LocationService>();

  List<CountryModel> _countries = [];
  List<StateModel> _states = [];
  List<CitiesModel> _cities = [];
  List<ZoneModel> _zones = [];

  String? _selectedCountryId;
  String? _selectedStateId;
  String? _selectedCityId;
  String? _selectedZoneId;

  bool _billingSameAsShipping = true;
  double? _latitude;
  double? _longitude;
  String? _locationSource;
  double? _locationAccuracyM;

  bool _isLoadingLocation = false;
  bool _isSubmitting = false;
  bool _isVerifyingLoc = false;
  bool _didPrefill = false;

  @override
  void initState() {
    super.initState();
    final sharedPrefService = getIt.get<SharedPrefService>();
    _countryRepo = CountryRepo(
      sharedPrefService: sharedPrefService,
      countriesApiService: getIt.get<CountriesApiService>(),
    );
    _stateRepo = StateRepo(
      sharedPrefService: sharedPrefService,
      stateApiService: getIt.get<StateApiService>(),
    );
    _cityRepo = CityRepo(
      sharedPrefService: sharedPrefService,
      cityApiService: getIt.get<CityApiService>(),
    );
    _zoneRepo = ZoneRepo(
      sharedPrefService: sharedPrefService,
      zoneApiService: getIt.get<ZoneApiService>(),
    );
    _prefillTextData();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLocationData());
  }

  void _prefillTextData() {
    final party = widget.editParty;
    if (party == null) return;
    _partyNameController.text = party.partyName;
    _tradeNameController.text = party.tradeName ?? '';
    _contactPersonController.text = party.contactPerson ?? '';
    _emailController.text = party.email ?? '';
    _phoneController.text = party.phone ?? '';
    _addressController.text = party.address ?? '';
    _billingAddressController.text = party.billingAddress ?? '';
    _billingSameAsShipping = party.billingSameAsShipping;
    _pincodeController.text = party.pincode ?? '';
    _gstController.text = party.gstin ?? '';
    _panController.text = party.pan ?? '';
    _creditDaysController.text = party.creditDays?.toString() ?? '';
    _preferredCourierController.text = party.preferedCourier ?? '';
    _selectedCountryId = party.countryId;
    _selectedStateId = party.stateId;
    _selectedCityId = party.cityId;
    _selectedZoneId = party.zoneId;
    _latitude = party.latitude;
    _longitude = party.longitude;
    _locationSource = party.locationSource;
    _locationAccuracyM = party.locationAccuracyM;
  }

  Future<void> _loadLocationData() async {
    setState(() => _isLoadingLocation = true);
    final countries = await _countryRepo.getCountries();
    if (!mounted) return;

    setState(() => _countries = countries.where((e) => e.isActive).toList());

    if (widget.isEdit && !_didPrefill) {
      _didPrefill = true;
      if (_selectedCountryId != null && _selectedCountryId!.isNotEmpty) {
        await _loadStates(_selectedCountryId!, keepSelection: true);
      }
      if (_selectedStateId != null && _selectedStateId!.isNotEmpty) {
        await _loadCities(_selectedStateId!, keepSelection: true);
      }
      if (_selectedCityId != null && _selectedCityId!.isNotEmpty) {
        await _loadZones(_selectedCityId!, keepSelection: true);
      }
    }

    if (!mounted) return;
    setState(() => _isLoadingLocation = false);
  }

  Future<void> _loadStates(
    String countryId, {
    bool keepSelection = false,
  }) async {
    final states = await _stateRepo.getStates(countryId);
    if (!mounted) return;
    setState(() {
      _states = states.where((e) => e.isActive).toList();
      if (!keepSelection) {
        _selectedStateId = null;
        _selectedCityId = null;
        _selectedZoneId = null;
        _cities = [];
        _zones = [];
      } else if (!_states.any((s) => s.id == _selectedStateId)) {
        _selectedStateId = null;
      }
    });
  }

  Future<void> _loadCities(String stateId, {bool keepSelection = false}) async {
    final cities = await _cityRepo.getCities(stateId);
    if (!mounted) return;
    setState(() {
      _cities = cities.where((e) => e.isActive).toList();
      if (!keepSelection) {
        _selectedCityId = null;
        _selectedZoneId = null;
        _zones = [];
      } else if (!_cities.any((c) => c.id == _selectedCityId)) {
        _selectedCityId = null;
      }
    });
  }

  Future<void> _loadZones(String cityId, {bool keepSelection = false}) async {
    final zones = await _zoneRepo.getZones(cityId);
    if (!mounted) return;
    setState(() {
      _zones = zones.where((e) => e.isActive).toList();
      if (!keepSelection) {
        _selectedZoneId = null;
      } else if (!_zones.any((z) => z.id == _selectedZoneId)) {
        _selectedZoneId = null;
      }
    });
  }

  @override
  void dispose() {
    _partyNameController.dispose();
    _tradeNameController.dispose();
    _contactPersonController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _billingAddressController.dispose();
    _pincodeController.dispose();
    _gstController.dispose();
    _panController.dispose();
    _creditDaysController.dispose();
    _preferredCourierController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }
    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final email = value.trim();
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(email)) return 'Enter a valid email';
    return null;
  }

  String? _phoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final phone = value.trim();
    if (phone.length < 7 || phone.length > 15) {
      return 'Phone must be 7 to 15 digits';
    }
    return null;
  }

  String? _pincodeValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^\d{4,10}$').hasMatch(value.trim())) {
      return 'Pincode must be 4 to 10 digits';
    }
    return null;
  }

  String? _gstValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^[0-9A-Z]{15}$').hasMatch(value.trim().toUpperCase())) {
      return 'GST must be 15 alpha-numeric chars';
    }
    return null;
  }

  String? _panValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(
      r'^[A-Z]{5}[0-9]{4}[A-Z]$',
    ).hasMatch(value.trim().toUpperCase())) {
      return 'Enter a valid PAN';
    }
    return null;
  }

  String? _creditDaysValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final n = int.tryParse(value.trim());
    if (n == null || n < 0) return 'Credit days must be a positive number';
    return null;
  }

  bool get _isLocationVerified => _locationSource == 'verified';

  /// Add: allow until captured. Edit: only when verified location is not set.
  bool get _canCaptureAtShop => !_isLocationVerified;

  /// On-site capture ("I'm at shop").
  /// - Add party: stores GPS locally and sends it with create.
  /// - Edit party: only when location is not verified; persists via verify API.
  Future<void> _captureAtShop() async {
    if (!_canCaptureAtShop || _isVerifyingLoc) return;

    setState(() => _isVerifyingLoc = true);
    try {
      final location = await _locationService.getLocation();
      if (!mounted) return;
      if (location?.latitude == null || location?.longitude == null) {
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.error,
          message:
              'Could not get your location. Please try again from the shop.',
        );
        return;
      }

      final lat = location!.latitude!;
      final lng = location.longitude!;
      final accuracy = location.accuracy;

      // Edit with an existing party id → persist verified location now.
      final partyId = widget.editParty?.partyId;
      if (widget.isEdit && partyId != null && partyId.isNotEmpty) {
        final success = await ref
            .read(partyProvider.notifier)
            .verifyPartyLocation(
              partyId: partyId,
              latitude: lat,
              longitude: lng,
              accuracy: accuracy,
            );
        if (!mounted) return;

        if (!success) {
          final err = ref.read(partyProvider).errorMessage;
          CustomSnackBar.showSnack(
            snackBarType: SnackBarType.error,
            message: err.isNotEmpty
                ? err
                : 'Could not verify location. Please try again from the shop.',
          );
          return;
        }
      }

      setState(() {
        _latitude = lat;
        _longitude = lng;
        _locationSource = 'verified';
        _locationAccuracyM = accuracy;
      });

      final accText = accuracy != null ? ' (±${accuracy.round()}m)' : '';
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.success,
        message: widget.isEdit
            ? 'Location verified & saved$accText. The 250m geofence is now active for this party.'
            : 'Shop location captured$accText. It will be saved when you create the party.',
      );
    } on Exception catch (e) {
      if (!mounted) return;
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Location error: $e',
      );
    } finally {
      if (mounted) setState(() => _isVerifyingLoc = false);
    }
  }

  Future<void> _onSubmit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    if (_selectedCountryId == null) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Please select country',
      );
      return;
    }
    if (_selectedStateId == null) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Please select state',
      );
      return;
    }
    if (_selectedCityId == null) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Please select city',
      );
      return;
    }
    if (_selectedZoneId == null) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Please select zone',
      );
      return;
    }

    final userState = ref.read(userProvider);
    final base = widget.editParty;
    final username = userState.currentUser?.fullName ?? 'system';
    final userId = userState.currentUser?.userId ?? base?.userId ?? '';
    final now = DateTime.now();

    final party = PartyModel(
      partyId: base?.partyId ?? '',
      partyName: _partyNameController.text.trim(),
      tradeName: _tradeNameController.text.trim().isEmpty
          ? null
          : _tradeNameController.text.trim(),
      contactPerson: _contactPersonController.text.trim().isEmpty
          ? null
          : _contactPersonController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      billingAddress: _billingSameAsShipping
          ? null
          : (_billingAddressController.text.trim().isEmpty
                ? null
                : _billingAddressController.text.trim()),
      billingSameAsShipping: _billingSameAsShipping,
      countryId: _selectedCountryId,
      stateId: _selectedStateId,
      cityId: _selectedCityId,
      zoneId: _selectedZoneId,
      pincode: _pincodeController.text.trim().isEmpty
          ? null
          : _pincodeController.text.trim(),
      gstin: _gstController.text.trim().isEmpty
          ? null
          : _gstController.text.trim().toUpperCase(),
      pan: _panController.text.trim().isEmpty
          ? null
          : _panController.text.trim().toUpperCase(),
      isActive: base?.isActive ?? true,
      createdBy: base?.createdBy ?? username,
      createdAt: base?.createdAt ?? now,
      updatedAt: now,
      creditDays: _creditDaysController.text.trim().isEmpty
          ? null
          : int.parse(_creditDaysController.text.trim()),
      preferedCourier: _preferredCourierController.text.trim().isEmpty
          ? null
          : _preferredCourierController.text.trim(),
      latitude: _latitude ?? base?.latitude,
      longitude: _longitude ?? base?.longitude,
      locationSource: _locationSource ?? base?.locationSource,
      locationAccuracyM: _locationAccuracyM ?? base?.locationAccuracyM,
      userId: userId,
      distributorId:
          userState.distributor?.distributorId ?? base?.distributorId,
      salesmanId: userState.salesman?.salesmanId ?? base?.salesmanId,
    );

    setState(() => _isSubmitting = true);
    final notifier = ref.read(partyProvider.notifier);
    final success = widget.isEdit
        ? await notifier.updateParty(party)
        : await notifier.createParty(party);
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!success) {
      final err = ref.read(partyProvider).errorMessage;
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: err.isNotEmpty ? err : 'Failed to save party',
      );
      return;
    }

    CustomSnackBar.showSnack(
      snackBarType: SnackBarType.success,
      message: widget.isEdit ? 'Party updated' : 'Party added',
    );
    RouterHelper.pop<void>(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.isEdit;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar.getAppBar(context),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ResponsiveContent.form(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEdit ? 'Edit Party' : 'Add Party',
                style: AppTypography.h5Bold.copyWith(color: AppColors.text),
              ),
              const SizedBox(height: 8),
              Text(
                isEdit
                    ? 'Update party details below.'
                    : 'Enter party details below.',
                style: AppTypography.b5Regular.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: AppCardDecoration.decoration(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      InputBox(
                        label: 'Party Name',
                        hintText: 'Enter party name',
                        controller: _partyNameController,
                        validator: (v) => _requiredValidator(v, 'Party Name'),
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 16),
                      InputBox(
                        label: 'Trade Name',
                        hintText: 'Enter trade name',
                        controller: _tradeNameController,
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 16),
                      InputBox(
                        label: 'Contact Person',
                        hintText: 'Enter contact person',
                        controller: _contactPersonController,
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 16),
                      InputBox(
                        label: 'Email',
                        hintText: 'Enter email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: _emailValidator,
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 16),
                      InputBox(
                        label: 'Phone',
                        hintText: 'Enter phone number',
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(15),
                        ],
                        validator: _phoneValidator,
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 16),
                      InputBox(
                        label: 'Address',
                        hintText: 'Enter shipping address',
                        controller: _addressController,
                        multiLine: true,
                        validator: (v) => _requiredValidator(v, 'Address'),
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _billingSameAsShipping = !_billingSameAsShipping;
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              CheckboxButton(
                                value: _billingSameAsShipping,
                                onChanged: (v) {
                                  setState(() {
                                    _billingSameAsShipping = v ?? true;
                                  });
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Billing address same as shipping',
                                  style: AppTypography.b5Medium.copyWith(
                                    color: AppColors.grey900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (!_billingSameAsShipping) ...[
                        const SizedBox(height: 12),
                        InputBox(
                          label: 'Billing Address',
                          hintText: 'Enter billing address',
                          controller: _billingAddressController,
                          multiLine: true,
                          borderRadius: 12,
                        ),
                      ],
                      const SizedBox(height: 16),
                      _DropdownField<String>(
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
                                  style: AppTypography.b5Regular.copyWith(
                                    color: AppColors.grey900,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (value) async {
                          if (value == null) return;
                          setState(() => _selectedCountryId = value);
                          await _loadStates(value);
                        },
                      ),
                      const SizedBox(height: 16),
                      _DropdownField<String>(
                        label: 'State',
                        value: _selectedStateId,
                        hintText: _selectedCountryId == null
                            ? 'Select country first'
                            : 'Select state',
                        items: _states
                            .map(
                              (s) => DropdownMenuItem<String>(
                                value: s.id,
                                child: Text(
                                  s.name,
                                  style: AppTypography.b5Regular.copyWith(
                                    color: AppColors.grey900,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: _selectedCountryId == null
                            ? null
                            : (value) async {
                                if (value == null) return;
                                setState(() => _selectedStateId = value);
                                await _loadCities(value);
                              },
                      ),
                      const SizedBox(height: 16),
                      _DropdownField<String>(
                        label: 'City',
                        value: _selectedCityId,
                        hintText: _selectedStateId == null
                            ? 'Select state first'
                            : 'Select city',
                        items: _cities
                            .map(
                              (c) => DropdownMenuItem<String>(
                                value: c.id,
                                child: Text(
                                  c.name,
                                  style: AppTypography.b5Regular.copyWith(
                                    color: AppColors.grey900,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: _selectedStateId == null
                            ? null
                            : (value) async {
                                if (value == null) return;
                                setState(() => _selectedCityId = value);
                                await _loadZones(value);
                              },
                      ),
                      const SizedBox(height: 16),
                      _DropdownField<String>(
                        label: 'Zone',
                        value: _selectedZoneId,
                        hintText: _selectedCityId == null
                            ? 'Select city first'
                            : 'Select zone',
                        items: _zones
                            .map(
                              (z) => DropdownMenuItem<String>(
                                value: z.id,
                                child: Text(
                                  z.name,
                                  style: AppTypography.b5Regular.copyWith(
                                    color: AppColors.grey900,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: _selectedCityId == null
                            ? null
                            : (value) =>
                                  setState(() => _selectedZoneId = value),
                      ),
                      const SizedBox(height: 16),
                      InputBox(
                        label: 'Pincode',
                        hintText: 'Enter pincode',
                        controller: _pincodeController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: _pincodeValidator,
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 16),
                      InputBox(
                        label: 'GST',
                        hintText: 'Enter GST number',
                        controller: _gstController,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z0-9]'),
                          ),
                          LengthLimitingTextInputFormatter(15),
                        ],
                        validator: _gstValidator,
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 16),
                      InputBox(
                        label: 'PAN',
                        hintText: 'Enter PAN number',
                        controller: _panController,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[a-zA-Z0-9]'),
                          ),
                          LengthLimitingTextInputFormatter(10),
                        ],
                        validator: _panValidator,
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 16),
                      InputBox(
                        label: 'Credit Days',
                        hintText: 'Enter credit days',
                        controller: _creditDaysController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        validator: _creditDaysValidator,
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 16),
                      InputBox(
                        label: 'Preferred Courier',
                        hintText: 'Enter preferred courier',
                        controller: _preferredCourierController,
                        borderRadius: 12,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.grey100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.grey300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Party Location (visit geofence)',
                              style: AppTypography.b5Medium.copyWith(
                                color: AppColors.grey900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isLocationVerified
                                  ? 'Verified on-site'
                                        '${_locationAccuracyM != null ? ' (±${_locationAccuracyM!.round()}m)' : ''}'
                                        '. The strict 250m geofence is active for visit orders and visit reports.'
                                  : 'Stand at the shop and tap below to lock the exact spot — the 250m geofence turns on once it is verified.',
                              style: AppTypography.b5Regular.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                            if (_canCaptureAtShop) ...[
                              const SizedBox(height: 12),
                              SecondaryButton(
                                text: _isVerifyingLoc
                                    ? 'Capturing…'
                                    : "I'm at shop",
                                onPressed: _isVerifyingLoc || _isSubmitting
                                    ? () {}
                                    : _captureAtShop,
                                enabled: !_isVerifyingLoc && !_isSubmitting,
                                borderRadius: 12,
                              ),
                            ],
                            if (_latitude != null && _longitude != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                '${_latitude!.toStringAsFixed(5)}, '
                                '${_longitude!.toStringAsFixed(5)}',
                                style: AppTypography.b5Regular.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      PrimaryButton(
                        text: isEdit ? 'Update Party' : 'Save Party',
                        onPressed: _isSubmitting ? () {} : _onSubmit,
                        isLoading: _isSubmitting,
                        borderRadius: 12,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final String hintText;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  const _DropdownField({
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
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              dropdownColor: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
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
