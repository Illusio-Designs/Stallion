import 'package:flutter/material.dart';

import '../../../constants/api_routes.dart';
import '../../../data/models/salesman_expense.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/responsive.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/appbars/common_app_bar.dart';

class ExpenseDetailScreen extends StatelessWidget {
  final SalesmanExpenseModel expense;

  const ExpenseDetailScreen({super.key, required this.expense});

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  static String _typeLabel(SalesmanExpenseType type) {
    return type.name[0].toUpperCase() + type.name.substring(1);
  }

  static String _statusLabel(SalesmanExpenseStatus status) {
    return status.name[0].toUpperCase() + status.name.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final imageHeight = context.adaptiveImageHeight();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CommonAppBar.getAppBar(context),
      body: SingleChildScrollView(
        child: ResponsiveContent.form(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: AppCardDecoration.decoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Expense Details',
                  style: AppTypography.h5Bold.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 20),
                _DetailRow(
                  label: 'Type',
                  value: _typeLabel(expense.expenseType),
                ),
                _DetailRow(
                  label: 'Date',
                  value: _formatDate(expense.expenseDate),
                ),
                _DetailRow(
                  label: 'Amount',
                  value: '₹ ${expense.expenseAmount.toStringAsFixed(0)}',
                ),
                _DetailRow(
                  label: 'Status',
                  value: _statusLabel(expense.status),
                ),
                _DetailRow(
                  label: 'Description',
                  value: expense.expenseDescription ?? '—',
                ),
                _DetailRow(label: 'Remarks', value: expense.remarks ?? '—'),
                if (expense.expenseType == SalesmanExpenseType.fuel &&
                    expense.kilometers != null)
                  _DetailRow(
                    label: 'Kilometers',
                    value: '${expense.kilometers!.toStringAsFixed(1)} km',
                  ),
                if (expense.images != null && expense.images!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Images',
                    style: AppTypography.b5Medium.copyWith(
                      color: AppColors.grey500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...expense.images!.map(
                    (path) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          '${ApiRoutes.baseUrl}/$path',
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
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: context.isPhone ? 100 : 120,
            child: Text(
              label,
              style: AppTypography.b5Regular.copyWith(color: AppColors.grey500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.b5Medium.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
