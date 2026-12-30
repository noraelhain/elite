import 'package:elite/features/orders/data/models/order_details_model.dart';
import 'package:elite/features/orders/data/models/order_invoice_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  OrderDetailsModel details(String status, {Object? invoice}) =>
      OrderDetailsModel.fromJson({
        'status': true,
        'data': {
          'id': 42,
          'status': {'value': status},
          'has_invoice': invoice,
        },
      });

  test('Scheduling and technician actions do not create an invoice', () {
    for (final status in [
      'pending',
      'assigned_to_technician',
      'started_by_technical',
      'completed_unpaid',
    ]) {
      expect(details(status).order.invoiceAvailable, isFalse);
    }
  });

  test('Issued invoices stay accessible independently of payment', () {
    expect(details('invoiced').order.invoiceAvailable, isTrue);
    for (final flag in [true, 1, '1']) {
      expect(
        details('completed_unpaid', invoice: flag).order.invoiceAvailable,
        isTrue,
      );
      expect(
        details('completed_paid', invoice: flag).order.invoiceAvailable,
        isTrue,
      );
    }
    final invoice = OrderInvoiceModel.fromJson({
      'status': true,
      'invoice': {
        'id': 8,
        'order_id': 42,
        'status': 'unpaid',
        'remaining': 110,
      },
    });
    expect(invoice.status, 'unpaid');
    expect(invoice.remaining, 110);
  });
}
