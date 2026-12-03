import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../constants/api_routes.dart';
import '../../../data/models/salesman_expense.dart';
import '../../../domain/user/user_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/appbars/common_app_bar.dart';
import '../../../widgets/buttons/primary_button.dart';
import '../../../widgets/inputs/input_box.dart';
import '../../../widgets/snackbar/custom_snackbar.dart';

class ExpenseAddScreen extends ConsumerStatefulWidget {
  final SalesmanExpenseModel? expense;

  const ExpenseAddScreen({super.key, this.expense});

  bool get isEdit => expense != null;

  @override
  ConsumerState<ExpenseAddScreen> createState() => _ExpenseAddScreenState();
}

class _ExpenseAddScreenState extends ConsumerState<ExpenseAddScreen> {
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _kilometersController = TextEditingController();

  DateTime _expenseDate = DateTime.now();
  SalesmanExpenseType _expenseType = SalesmanExpenseType.travel;
  bool _isSubmitting = false;
  bool _prefilled = false;
  final List<File> _pickedImageFiles = [];

  /// In edit mode, existing image URLs to keep (user can remove).
  List<String> _existingImageUrls = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.isEdit && !_prefilled) {
      _prefilled = true;
      final e = widget.expense!;
      _expenseDate = e.expenseDate;
      _expenseType = e.expenseType;
      _amountController.text = e.expenseAmount.toStringAsFixed(2);
      _descriptionController.text = e.expenseDescription ?? '';
      _existingImageUrls = List<String>.from(e.images ?? []);
      if (e.kilometers != null) {
        _kilometersController.text = e.kilometers!.toStringAsFixed(1);
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _kilometersController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    // System photo picker: no READ_MEDIA_IMAGES permission needed.
    try {
      final picker = ImagePicker();
      final xFiles = await picker.pickMultiImage(imageQuality: 85, limit: 10);
      if (xFiles.isEmpty || !mounted) return;
      final files = xFiles
          .map((x) => File(x.path))
          .where((f) => f.existsSync())
          .toList();
      setState(() => _pickedImageFiles.addAll(files));
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.error,
          message: 'Failed to pick images: $e',
        );
      }
    }
  }

  void _removePickedImage(int index) {
    setState(() => _pickedImageFiles.removeAt(index));
  }

  static String _imageUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final normalized = path.startsWith('/') ? path : '/$path';
    return ApiRoutes.baseUrl + normalized;
  }

  void _removeExistingImage(int index) {
    setState(() => _existingImageUrls.removeAt(index));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expenseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _expenseDate = picked);
    }
  }

  Future<void> _submit() async {
    final amountStr = _amountController.text.trim();
    if (amountStr.isEmpty) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Enter amount',
      );
      return;
    }
    final amount = double.tryParse(amountStr);
    if (amount == null || amount <= 0) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Enter a valid amount',
      );
      return;
    }

    final description = _descriptionController.text.trim().isEmpty
        ? null
        : _descriptionController.text.trim();

    double? kilometers;
    if (_expenseType == SalesmanExpenseType.fuel) {
      final kmStr = _kilometersController.text.trim();
      if (kmStr.isNotEmpty) {
        final km = double.tryParse(kmStr);
        if (km == null || km < 0) {
          CustomSnackBar.showSnack(
            snackBarType: SnackBarType.error,
            message: 'Enter a valid kilometers value',
          );
          return;
        }
        kilometers = km;
      }
    }

    setState(() => _isSubmitting = true);

    // 1. Upload picked images first and collect URLs
    List<String> imageUrls = [];
    if (_pickedImageFiles.isNotEmpty) {
      final uploaded = await ref
          .read(userProvider.notifier)
          .uploadExpenseImagesAndGetUrls(_pickedImageFiles);
      if (!mounted) return;
      final err = ref.read(userProvider).errorMessage;
      if (uploaded.isEmpty && err != null && err.isNotEmpty) {
        setState(() => _isSubmitting = false);
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.error,
          message: err,
        );
        return;
      }
      imageUrls = uploaded;
    }

    // For edit: keep existing image URLs (after user removals) and add newly uploaded ones
    if (widget.isEdit) {
      imageUrls = [..._existingImageUrls, ...imageUrls];
    }

    if (widget.isEdit) {
      final success = await ref
          .read(userProvider.notifier)
          .updateSalesmanExpense(
            expenseId: widget.expense!.id,
            expenseDate: _expenseDate,
            expenseAmount: amount,
            expenseDescription: description,
            expenseType: _expenseType,
            images: imageUrls.isEmpty ? null : imageUrls,
            kilometers: kilometers,
          );
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      if (success) {
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.success,
          message: 'Expense updated',
        );
        RouterHelper.pop<void>(context);
      } else {
        final err = ref.read(userProvider).errorMessage;
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.error,
          message: err ?? 'Failed to update expense',
        );
      }
    } else {
      final success = await ref
          .read(userProvider.notifier)
          .createSalesmanExpense(
            expenseDate: _expenseDate,
            expenseAmount: amount,
            expenseDescription: description,
            expenseType: _expenseType,
            images: imageUrls.isEmpty ? null : imageUrls,
            kilometers: kilometers,
          );
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      final err = ref.read(userProvider).errorMessage;
      if (!success) {
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.error,
          message: err ?? 'Failed to add expense',
        );
        return;
      }
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.success,
        message: 'Expense added',
      );
      RouterHelper.pop<void>(context);
    }
  }

  static String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.isEdit;
    final imageHeight = context.adaptiveImageHeight();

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
                isEdit ? 'Edit Expense' : 'Add Expense',
                style: AppTypography.h5Bold.copyWith(color: AppColors.text),
              ),
              const SizedBox(height: 8),
              Text(
                isEdit
                    ? 'Update expense details below.'
                    : 'Enter expense details below.',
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
                    // Date
                    Text(
                      'Date',
                      style: AppTypography.b5Medium.copyWith(
                        color: AppColors.grey700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.grey100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.grey300),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDate(_expenseDate),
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
                    const SizedBox(height: 20),
                    // Amount
                    InputBox(
                      label: 'Amount (₹)',
                      hintText: '0',
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}'),
                        ),
                      ],
                      borderRadius: 12,
                    ),
                    const SizedBox(height: 20),
                    // Description
                    InputBox(
                      label: 'Description (optional)',
                      hintText: 'e.g. Fuel for field visit',
                      controller: _descriptionController,
                      borderRadius: 12,
                    ),
                    const SizedBox(height: 20),
                    // Type
                    Text(
                      'Type',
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
                        child: DropdownButton<SalesmanExpenseType>(
                          value: _expenseType,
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
                          items: SalesmanExpenseType.values
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(
                                    t.name[0].toUpperCase() +
                                        t.name.substring(1),
                                    style: AppTypography.b5Regular.copyWith(
                                      color: AppColors.grey900,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _expenseType = v);
                            }
                          },
                        ),
                      ),
                    ),
                    if (_expenseType == SalesmanExpenseType.fuel) ...[
                      const SizedBox(height: 20),
                      InputBox(
                        label: 'Kilometers (km)',
                        hintText: 'e.g. 150',
                        controller: _kilometersController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}'),
                          ),
                        ],
                        borderRadius: 12,
                      ),
                    ],
                    const SizedBox(height: 20),
                    // Images
                    Text(
                      'Images',
                      style: AppTypography.b5Medium.copyWith(
                        color: AppColors.grey700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Existing images (edit mode only)
                    if (widget.isEdit && _existingImageUrls.isNotEmpty) ...[
                      ...List.generate(
                        _existingImageUrls.length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SizedBox(
                            width: double.infinity,
                            height: imageHeight,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    _imageUrl(_existingImageUrls[index]),
                                    width: double.infinity,
                                    height: imageHeight,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: double.infinity,
                                      height: imageHeight,
                                      color: AppColors.grey200,
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.broken_image_outlined,
                                        size: 48,
                                        color: AppColors.grey500,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Material(
                                    color: AppColors.black60,
                                    borderRadius: BorderRadius.circular(20),
                                    child: InkWell(
                                      onTap: () => _removeExistingImage(index),
                                      borderRadius: BorderRadius.circular(20),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(
                                          Icons.close,
                                          color: AppColors.text,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    OutlinedButton.icon(
                      onPressed: _isSubmitting ? null : _pickImages,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Pick images'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.grey800,
                        side: const BorderSide(color: AppColors.grey300),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                    if (_pickedImageFiles.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ...List.generate(
                        _pickedImageFiles.length,
                        (index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SizedBox(
                            width: double.infinity,
                            height: imageHeight,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    _pickedImageFiles[index],
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Material(
                                    color: AppColors.black60,
                                    borderRadius: BorderRadius.circular(20),
                                    child: InkWell(
                                      onTap: () => _removePickedImage(index),
                                      borderRadius: BorderRadius.circular(20),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(
                                          Icons.close,
                                          color: AppColors.text,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    PrimaryButton(
                      text: isEdit ? 'Update Expense' : 'Add Expense',
                      onPressed: _isSubmitting ? () {} : _submit,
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
