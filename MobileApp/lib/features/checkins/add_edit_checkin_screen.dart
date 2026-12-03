import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/models/party_model.dart';
import '../../data/models/salesman_checkins.dart';
import '../../domain/checkins/checkin_provider.dart';
import '../../domain/parties/party_provider.dart';
import '../../domain/services/location_service.dart';
import '../../domain/user/user_provider.dart';
import '../../routes/router_helper.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';
import '../../utils/extension/list_utility.dart';
import '../../utils/get_it_instance.dart';
import '../../utils/responsive.dart';
import '../../widgets/app_card.dart';
import '../../widgets/appbars/common_app_bar.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/inputs/input_box.dart';
import '../../widgets/snackbar/custom_snackbar.dart';

class AddEditCheckinScreen extends ConsumerStatefulWidget {
  final SalesmanCheckInModel? checkin;

  const AddEditCheckinScreen({super.key, this.checkin});

  bool get isEdit => checkin != null;

  @override
  ConsumerState<AddEditCheckinScreen> createState() =>
      _AddEditCheckinScreenState();
}

class _AddEditCheckinScreenState extends ConsumerState<AddEditCheckinScreen> {
  DateTime _checkInDate = DateTime.now();
  DateTime _nextVisitDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _inTime = TimeOfDay.now();
  TimeOfDay _outTime = TimeOfDay.now();
  String? _selectedPartyId;
  double? _latitude;
  double? _longitude;

  final _contactController = TextEditingController();
  final _remarksController = TextEditingController();
  bool _isSubmitting = false;
  bool _isPickingLocation = false;
  bool _prefilled = false;

  final LocationService _locationService = getIt.get<LocationService>();

  @override
  void initState() {
    super.initState();
    _contactController.addListener(_onFormFieldChanged);
    _prefillFromCheckin();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(partyProvider.notifier).loadParties();
    });
  }

  void _onFormFieldChanged() => setState(() {});

  void _prefillFromCheckin() {
    if (!widget.isEdit || _prefilled) return;
    _prefilled = true;
    final c = widget.checkin!;
    _checkInDate = c.checkInDate;
    _nextVisitDate = c.nextVisitDate;
    _inTime = TimeOfDay.fromDateTime(c.inTime);
    _outTime = TimeOfDay.fromDateTime(c.outTime);
    _latitude = c.latitude;
    _longitude = c.longitude;
    _contactController.text = c.contactPerson;
    _remarksController.text = c.checkInRemarks ?? '';
    _selectedPartyId = c.partyId;
  }

  @override
  void dispose() {
    _contactController.removeListener(_onFormFieldChanged);
    _contactController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    if (_selectedPartyId == null || _selectedPartyId!.isEmpty) return false;
    if (_contactController.text.trim().isEmpty) return false;
    if (_latitude == null || _longitude == null) return false;
    return true;
  }

  DateTime _combineDateAndTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickDate({
    required DateTime initial,
    required ValueChanged<DateTime> onPicked,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate ?? DateTime(2020),
      lastDate: lastDate ?? DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null && mounted) {
      setState(() => onPicked(picked));
    }
  }

  Future<void> _pickTime({
    required TimeOfDay initial,
    required ValueChanged<TimeOfDay> onPicked,
  }) async {
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null && mounted) {
      setState(() => onPicked(picked));
    }
  }

  Future<void> _showLocationPermissionDialog() async {
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location access required'),
        content: const Text(
          'Location permission is needed for visit reports. '
          'Please enable it in Settings and try again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );

    if (openSettings == true) {
      await _locationService.openLocationSettings();
    }
  }

  void _handleLocationAccessFailure() {
    final status = _locationService.lastAccessStatus;
    switch (status) {
      case LocationAccessStatus.serviceDisabled:
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.error,
          message: 'Location services are turned off. Please enable them.',
        );
      case LocationAccessStatus.permissionDenied:
      case LocationAccessStatus.permissionPermanentlyDenied:
        _showLocationPermissionDialog();
      case LocationAccessStatus.locationUnavailable:
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.error,
          message:
              'Unable to get location. Enable location in Settings, or set a '
              'simulated location in the iOS simulator (Features > Location).',
          maxLines: 3,
        );
      case LocationAccessStatus.success:
        break;
    }
  }

  Future<void> _pickLocation() async {
    if (_isPickingLocation || _isSubmitting) return;

    setState(() => _isPickingLocation = true);
    try {
      final location = await _locationService.getLocation();
      if (!mounted) return;
      if (location == null) {
        _handleLocationAccessFailure();
        return;
      }
      setState(() {
        _latitude = location.latitude;
        _longitude = location.longitude;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Location error: $e',
      );
    } finally {
      if (mounted) setState(() => _isPickingLocation = false);
    }
  }

  Future<void> _submit() async {
    final salesmanId = ref.read(userProvider).salesman?.salesmanId ?? '';
    if (salesmanId.isEmpty) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Salesman not found',
      );
      return;
    }
    if (_selectedPartyId == null || _selectedPartyId!.isEmpty) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Select a party',
      );
      return;
    }
    if (_contactController.text.trim().isEmpty) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Enter contact person',
      );
      return;
    }
    setState(() => _isSubmitting = true);

    final base = widget.checkin;
    final checkin = SalesmanCheckInModel(
      id: base?.id ?? '',
      salesmanId: salesmanId,
      checkInDate: _checkInDate,
      partyId: _selectedPartyId!,
      contactPerson: _contactController.text.trim(),
      type: SalesmanCheckInType.visit,
      orderId: null,
      inTime: _combineDateAndTime(_checkInDate, _inTime),
      outTime: _combineDateAndTime(_checkInDate, _outTime),
      nextVisitDate: _nextVisitDate,
      latitude: _latitude,
      longitude: _longitude,
      checkInRemarks: _remarksController.text.trim().isEmpty
          ? null
          : _remarksController.text.trim(),
      createdAt: base?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final notifier = ref.read(checkinProvider.notifier);
    final success = widget.isEdit
        ? await notifier.updateCheckin(checkin)
        : await notifier.createCheckin(checkin);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!success) {
      final err = ref.read(checkinProvider).errorMessage;
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: err.isNotEmpty ? err : 'Failed to save visit report',
      );
      return;
    }

    CustomSnackBar.showSnack(
      snackBarType: SnackBarType.success,
      message: widget.isEdit ? 'Visit report updated' : 'Visit report added',
    );
    RouterHelper.pop<void>(context);
  }

  static String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  static String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Widget _dateField({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: AppTypography.b5Medium.copyWith(color: AppColors.grey700),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.grey300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  value,
                  style: AppTypography.b5Regular.copyWith(
                    color: AppColors.grey800,
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  color: AppColors.grey600,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.isEdit;
    final parties = ref.watch(partyProvider).parties;

    final selectedParty = _selectedPartyId == null
        ? null
        : parties.firstWhereOrNull((p) => p.partyId == _selectedPartyId);
    final partyVerified = selectedParty?.isLocationVerified ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar.getAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: ResponsiveContent.form(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEdit ? 'Edit Visit Report' : 'Add Visit Report',
                style: AppTypography.h5Bold.copyWith(color: AppColors.text),
              ),
              const SizedBox(height: 8),
              Text(
                isEdit
                    ? 'Update visit report details below.'
                    : 'Enter visit report details below.',
                style: AppTypography.b5Regular.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: AppCardDecoration.decoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _dateField(
                      label: 'Date',
                      value: _formatDate(_checkInDate),
                      onTap: () => _pickDate(
                        initial: _checkInDate,
                        onPicked: (d) => _checkInDate = d,
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    InputBox(
                      label: 'Contact Person',
                      hintText: 'Name of contact at party',
                      controller: _contactController,
                      borderRadius: 12,
                      inputFormatters: [LengthLimitingTextInputFormatter(255)],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Party',
                      style: AppTypography.b5Medium.copyWith(
                        color: AppColors.grey700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.grey100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.grey300),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<PartyModel>(
                          value: selectedParty,
                          isExpanded: true,
                          dropdownColor: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          style: AppTypography.b5Regular.copyWith(
                            color: AppColors.grey900,
                          ),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.grey600,
                          ),
                          hint: Text(
                            parties.isEmpty
                                ? 'Loading parties...'
                                : 'Select party',
                            style: AppTypography.b5Regular.copyWith(
                              color: AppColors.grey500,
                            ),
                          ),
                          items: parties
                              .map(
                                (p) => DropdownMenuItem<PartyModel>(
                                  value: p,
                                  child: Text(
                                    p.partyName,
                                    style: AppTypography.b5Regular.copyWith(
                                      color: AppColors.grey900,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (party) {
                            setState(() => _selectedPartyId = party?.partyId);
                          },
                        ),
                      ),
                    ),
                    if (selectedParty != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        partyVerified
                            ? 'Party location verified'
                                  '${selectedParty.locationAccuracyM != null ? ' (±${selectedParty.locationAccuracyM!.round()}m)' : ''}'
                                  ' — you must be within 250m to check in.'
                            : 'This party\'s location is not set yet. Set it from Add/Edit Party ("I\'m at shop") before checking in.',
                        style: AppTypography.b5Regular.copyWith(
                          color: partyVerified
                              ? AppColors.grey700
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _dateField(
                            label: 'In Time',
                            value: _formatTime(_inTime),
                            onTap: () => _pickTime(
                              initial: _inTime,
                              onPicked: (t) => _inTime = t,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _dateField(
                            label: 'Out Time',
                            value: _formatTime(_outTime),
                            onTap: () => _pickTime(
                              initial: _outTime,
                              onPicked: (t) => _outTime = t,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _dateField(
                      label: 'Next Visit Date',
                      value: _formatDate(_nextVisitDate),
                      onTap: () => _pickDate(
                        initial: _nextVisitDate,
                        onPicked: (d) => _nextVisitDate = d,
                        firstDate: DateTime.now(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Location',
                      style: AppTypography.b5Medium.copyWith(
                        color: AppColors.grey700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _isSubmitting || _isPickingLocation
                          ? null
                          : _pickLocation,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.grey100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (_isPickingLocation)
                              Text(
                                'Capturing location…',
                                style: AppTypography.b5Regular.copyWith(
                                  color: AppColors.grey600,
                                ),
                              )
                            else if (_latitude == null || _longitude == null)
                              Text(
                                'Allow Location Access',
                                style: AppTypography.b5Regular.copyWith(
                                  color: AppColors.grey600,
                                ),
                              )
                            else
                              Expanded(
                                child: Text(
                                  '${_latitude!.toStringAsFixed(5)}, '
                                  '${_longitude!.toStringAsFixed(5)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.b5Regular.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            if (_isPickingLocation)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            else
                              Icon(
                                (_latitude == null || _longitude == null)
                                    ? Icons.location_on
                                    : Icons.refresh,
                                color: AppColors.primary,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    InputBox(
                      label: 'Remarks (optional)',
                      hintText: 'e.g. Party has enough stock',
                      controller: _remarksController,
                      borderRadius: 12,
                      keyboardType: TextInputType.multiline,
                      inputFormatters: [LengthLimitingTextInputFormatter(300)],
                      multiLine: true,
                    ),
                    const SizedBox(height: 32),
                    PrimaryButton(
                      text: isEdit ? 'Update Visit Report' : 'Add Visit Report',
                      onPressed: _submit,
                      enabled: _isFormValid && !_isSubmitting,
                      isLoading: _isSubmitting,
                      borderRadius: 12,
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
