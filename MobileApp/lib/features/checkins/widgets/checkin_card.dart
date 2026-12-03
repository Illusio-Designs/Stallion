import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../data/models/party_model.dart';
import '../../../data/models/salesman_checkins.dart';
import '../../../domain/checkins/checkin_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/buttons/circle_icon_button.dart';
import '../../../widgets/snackbar/custom_snackbar.dart';

class CheckinCard extends ConsumerStatefulWidget {
  final SalesmanCheckInModel checkin;
  final PartyModel? party;

  const CheckinCard({super.key, required this.checkin, required this.party});

  @override
  ConsumerState<CheckinCard> createState() => _CheckinCardState();
}

class _CheckinCardState extends ConsumerState<CheckinCard> {
  bool _isDeleting = false;

  static String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  static String _formatTime(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String _formatTimeFromDate(DateTime d) => _formatTime(d);

  Future<void> _onEdit() async {
    RouterHelper.push(
      context,
      AppRoutes.checkinAdd.name,
      extra: widget.checkin,
    );
  }

  Future<void> _onDelete() async {
    if (_isDeleting) return;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Visit Report'),
        content: const Text(
          'Are you sure you want to delete this visit report?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) return;
    setState(() => _isDeleting = true);
    final success = await ref
        .read(checkinProvider.notifier)
        .deleteCheckin(widget.checkin.id);
    if (!mounted) return;
    setState(() => _isDeleting = false);

    if (!success) {
      final err = ref.read(checkinProvider).errorMessage;
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: err.isNotEmpty ? err : 'Failed to delete visit report',
      );
      return;
    }
    CustomSnackBar.showSnack(
      snackBarType: SnackBarType.success,
      message: 'Visit report deleted',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppCardDecoration.paddingCompact),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Party',
                style: AppTypography.b5Regular.copyWith(
                  color: AppColors.grey500,
                ),
              ),
              Text(
                '${_formatDate(widget.checkin.checkInDate)}  ${_formatTime(widget.checkin.checkInDate)}',
                style: AppTypography.c1Medium.copyWith(
                  color: AppColors.grey600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            widget.party?.partyName ?? 'N/A',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.b4Bold.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(
            'Contact: ${widget.checkin.contactPerson}',
            style: AppTypography.b5Regular.copyWith(color: AppColors.grey600),
          ),
          const SizedBox(height: 4),
          Text(
            'Type: ${widget.checkin.type == SalesmanCheckInType.visit ? 'Visit' : 'Ordered'}',
            style: AppTypography.b5Regular.copyWith(color: AppColors.grey600),
          ),
          if (widget.checkin.type == SalesmanCheckInType.ordered &&
              widget.checkin.orderId != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Order ID: ${widget.checkin.orderId}',
                style: AppTypography.c1Medium.copyWith(
                  color: AppColors.grey600,
                ),
              ),
            ),
          const SizedBox(height: 4),
          Text(
            'In: ${_formatTimeFromDate(widget.checkin.inTime)}  '
            'Out: ${_formatTimeFromDate(widget.checkin.outTime)}',
            style: AppTypography.c1Medium.copyWith(color: AppColors.grey600),
          ),
          const SizedBox(height: 4),
          Text(
            'Next visit: ${_formatDate(widget.checkin.nextVisitDate)}',
            style: AppTypography.c1Medium.copyWith(color: AppColors.grey600),
          ),
          const SizedBox(height: 8),
          if (widget.checkin.checkInRemarks != null &&
              widget.checkin.checkInRemarks!.isNotEmpty)
            Text(
              'Remarks: ${widget.checkin.checkInRemarks!}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.b5Regular.copyWith(color: AppColors.grey600),
            ),
          if (widget.checkin.checkInRemarks != null &&
              widget.checkin.checkInRemarks!.isNotEmpty)
            const SizedBox(height: 8),
          if (widget.checkin.latitude != null &&
              widget.checkin.longitude != null)
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: AppColors.grey600,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${widget.checkin.latitude!.toStringAsFixed(5)}, '
                    '${widget.checkin.longitude!.toStringAsFixed(5)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.c1Medium.copyWith(
                      color: AppColors.grey600,
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CircularIconButton(
                iconData: Icons.edit_outlined,
                onPressed: _onEdit,
                backgroundColor: Colors.transparent,
                borderColor: Colors.transparent,
                iconColor: AppColors.primary,
                size: 30,
                rightPadding: 0,
              ),
              const SizedBox(width: 8),
              CircularIconButton(
                iconData: _isDeleting
                    ? Icons.hourglass_top
                    : Icons.delete_outline,
                onPressed: _isDeleting ? () {} : _onDelete,
                backgroundColor: Colors.transparent,
                borderColor: Colors.transparent,
                iconColor: const Color(0xFFDC2626),
                size: 30,
                rightPadding: 0,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
