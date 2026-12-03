import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

import '../../../data/models/order_model.dart';
import '../../../data/models/party_model.dart';
import '../../../utils/extension/date_utility.dart';
import '../../../widgets/order_status_chip.dart';
import '../../../widgets/scrollable_data_table_host.dart';

class OrdersTable extends StatelessWidget {
  final List<OrderModel> orders;
  final List<PartyModel> parties;

  const OrdersTable({super.key, required this.orders, required this.parties});

  static const double _headingH = 36;
  static const double _rowH = 40;

  String _partyName(String? partyId) {
    if (partyId == null) return '';
    try {
      return parties.firstWhere((p) => p.partyId == partyId).partyName;
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tableHeight = _headingH + orders.length * _rowH + 2;
    return ScrollableDataTableHost(
      height: tableHeight,
      minWidth: 760,
      child: DataTable2(
        isHorizontalScrollBarVisible: false,
        isVerticalScrollBarVisible: false,
        headingRowHeight: _headingH,
        dataRowHeight: _rowH,
        columnSpacing: 12,
        horizontalMargin: 8,
        columns: const [
          DataColumn2(label: Text('ORDER ID'), size: ColumnSize.M),
          DataColumn2(label: Text('ORDER TYPE'), size: ColumnSize.S),
          DataColumn2(label: Text('PARTY'), size: ColumnSize.L),
          DataColumn2(label: Text('STATUS'), size: ColumnSize.S),
          DataColumn2(label: Text('VALUE'), size: ColumnSize.S),
          DataColumn2(label: Text('DATE'), size: ColumnSize.S),
        ],
        rows: orders
            .map(
              (o) => DataRow(
                cells: [
                  DataCell(
                    Text(o.orderNumber.isNotEmpty ? o.orderNumber : o.orderId),
                  ),
                  DataCell(Text(o.orderType.name)),
                  DataCell(Text(_partyName(o.partyId))),
                  DataCell(OrderStatusChip(status: o.orderStatus)),
                  DataCell(Text('₹${o.orderTotal.toStringAsFixed(0)}')),
                  DataCell(Text(o.orderDate.convertToDisplay())),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}
