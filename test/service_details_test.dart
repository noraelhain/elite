import 'package:elite/features/category_catalog/data/models/catalog_model.dart';
import 'package:elite/features/category_catalog/presentation/views/catalog_item_details_view.dart';
import 'package:elite/features/checkout/presentation/views/order_details_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Selected service opens checkout and back restores details', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final service = CatalogItem.fromJson({
      'id': 244,
      'name': 'Window removal',
      'description': 'Remove sash<br>Check frame',
      'category': {
        'name': 'Windows',
        'maincategory': {'name': 'Carpentry'},
      },
      'price': {'value': 110, 'label': '110 EGP'},
    }, isProduct: false);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          home: CatalogItemDetailsView(item: service, canAdd: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Remove sash\nCheck frame'), findsOneWidget);
    expect(find.text('Carpentry / Windows'), findsOneWidget);
    await tester.tap(find.text('Request service'));
    await tester.pumpAndSettle();
    final order = tester
        .widget<OrderDetailsView>(find.byType(OrderDetailsView))
        .order;
    expect(order.items.single, same(service));
    expect(order.quantities[service.key], 1);
    expect(order.subtotal, 110);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Request service'), findsOneWidget);
  });
}
