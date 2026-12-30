import 'package:elite/features/orders/data/models/orders_history_model.dart';
import 'package:elite/features/technical/requests/data/models/assigned_requests_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void check(Map<String, dynamic> fields, double? expected) {
    final data = {'id': 7, ...fields};
    final customer = OrderHistoryItem.fromJson(data);
    expect(customer.priceAvailable ? customer.price : null, expected);
    expect(AssignedRequest.fromJson(data).itemsTotal, expected);
  }

  test('Cards prefer explicit totals and preserve zero', () {
    check({
      'price': 0,
      'items': [
        {'total_price': 80},
      ],
    }, 0);
    check({
      'total': 90,
      'products': [
        {'unit_price': 100},
      ],
    }, 90);
    check({
      'price': {'value': '125.00'},
    }, 125);
  });
  test('Cards can display unit or nested service prices', () {
    check({
      'products': [
        {'unit_price': '45', 'quantity': 2},
        {'total_price': 10},
      ],
    }, 100);
    check({
      'items': [
        {
          'item': {
            'price': {'final_value': 72, 'value': 80},
          },
        },
      ],
    }, 72);
    check({
      'service': {'price': 110},
    }, 110);
  });
  test('Missing amounts never show a partial total', () {
    check({
      'items': [
        {'total_price': 10},
        {},
      ],
    }, null);
    check({}, null);
  });

  test(
    'Customer card requests details only when its price is missing or pending',
    () {
      final summary = OrderHistoryItem.fromJson({
        'id': 7,
        'status': 'pending',
        'price': 0,
      });
      expect(summary.needsPriceDetails, true);
      expect(OrderHistoryItem.fromJson({'id': 7}).needsPriceDetails, true);
      expect(
        OrderHistoryItem.fromJson({'id': 7, 'price': 110}).needsPriceDetails,
        false,
      );
      final details = OrderHistoryItem.fromJson({
        'id': 7,
        'price': 0,
        'items': [
          {
            'type': 'service',
            'item': {
              'price': {'value': 110, 'label': '110.00 ج.م'},
            },
          },
        ],
      });
      expect(details.price, 0);
      expect(details.servicePrice, 110);
      expect(details.serviceCurrency, 'ج.م');
      expect(details.needsPriceDetails, false);
      expect(OrderHistoryItem.fromJson({'id': 7}).servicePrice, null);
    },
  );
}
