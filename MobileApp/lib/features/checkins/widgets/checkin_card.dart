import 'package:flutter/material.dart';

import '../../../data/models/party_model.dart';
import '../../../data/models/salesman_checkins.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/buttons/circle_icon_button.dart';

class CheckinCard extends StatelessWidget {
  final SalesmanCheckInModel checkin;
  final PartyModel? party;

  const CheckinCard({super.key, required this.checkin, required this.party});

  static String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  static String _formatTime(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String _formatTimeFromDate(DateTime d) => _formatTime(d);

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
                '${_formatDate(checkin.checkInDate)}  ${_formatTime(checkin.checkInDate)}',
                style: AppTypography.c1Medium.copyWith(
                  color: AppColors.grey600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            party?.partyName ?? 'N/A',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.b4Bold.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(
            'Contact: ${checkin.contactPerson}',
            style: AppTypography.b5Regular.copyWith(color: AppColors.grey600),
          ),
          const SizedBox(height: 4),
          Text(
            'Type: ${checkin.type == SalesmanCheckInType.visit ? 'Visit' : 'Ordered'}',
            style: AppTypography.b5Regular.copyWith(color: AppColors.grey600),
          ),
          if (checkin.type == SalesmanCheckInType.ordered &&
              checkin.orderId != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Order ID: ${checkin.orderId}',
                style: AppTypography.c1Medium.copyWith(
                  color: AppColors.grey600,
                ),
              ),
            ),
          const SizedBox(height: 4),
          Text(
            'In: ${_formatTimeFromDate(checkin.inTime)}  '
            'Out: ${_formatTimeFromDate(checkin.outTime)}',
            style: AppTypography.c1Medium.copyWith(color: AppColors.grey600),
          ),
          const SizedBox(height: 4),
          Text(
            'Next visit: ${_formatDate(checkin.nextVisitDate)}',
            style: AppTypography.c1Medium.copyWith(color: AppColors.grey600),
          ),
          const SizedBox(height: 8),
          if (checkin.checkInRemarks != null &&
              checkin.checkInRemarks!.isNotEmpty)
            Text(
              'Remarks: ${checkin.checkInRemarks!}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.b5Regular.copyWith(color: AppColors.grey600),
            ),
          if (checkin.checkInRemarks != null &&
              checkin.checkInRemarks!.isNotEmpty)
            const SizedBox(height: 8),
          if (checkin.latitude != null &&
              checkin.longitude != null)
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
                    '${checkin.latitude!.toStringAsFixed(5)}, '
                    '${checkin.longitude!.toStringAsFixed(5)}',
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
                onPressed: () => RouterHelper.push(
                  context,
                  AppRoutes.checkinAdd.name,
                  extra: checkin,
                ),
                backgroundColor: Colors.transparent,
                borderColor: Colors.transparent,
                iconColor: AppColors.primary,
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
