import 'package:elite/core/constants/end_points.dart';
import 'package:elite/features/category_catalog/data/models/catalog_model.dart';
import 'package:elite/features/checkout/data/models/order_draft.dart';
import 'package:elite/features/checkout/data/models/service_request_payload.dart';
import 'package:flutter_test/flutter_test.dart';

CatalogItem service(int id) => CatalogItem(
  id: id,
  name: const {},
  description: const {},
  price: 25,
  priceLabel: '',
  currency: 'EGP',
  image: '',
  isProduct: false,
);

OrderDraft draft(List<CatalogItem> items) =>
    OrderDraft(
        items: items,
        quantities: {for (final item in items) item.key: 1},
      )
      ..day = DateTime.now().add(const Duration(days: 2))
      ..timeMinutes = 600;

void main() {
  test('a booking uses the service-specific endpoint', () {
    final payload = ServiceRequestPayload.fromOrder(draft([service(240)]));
    expect(
      EndPoints.serviceRequest(payload.serviceId),
      '/services/240/request',
    );
    expect(payload.fields['date'], endsWith(' 10:00'));
    expect(payload.fields.containsKey('services[]'), isFalse);
  });

  test('never silently drop or split services in one submission', () {
    expect(
      () => ServiceRequestPayload.fromOrder(draft([service(5), service(2)])),
      throwsFormatException,
    );
  });

  test('rejects empty and duplicate selections', () {
    expect(
      () => ServiceRequestPayload.fromOrder(draft([])),
      throwsFormatException,
    );
    expect(
      () => ServiceRequestPayload.fromOrder(draft([service(1), service(1)])),
      throwsFormatException,
    );
  });
}
