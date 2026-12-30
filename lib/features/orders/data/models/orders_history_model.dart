import '../../../../core/data/models/order_display_price.dart';

class OrderHistoryItem {
  final int id;
  final String code, statusValue, statusLabel;
  final List<OrderHistoryLine> items;
  final Map<String, dynamic> fallbackName;
  final double price;
  final double? servicePrice;
  final String serviceCurrency;
  final bool hasInvoice;
  final bool priceAvailable;
  final DateTime? date;
  const OrderHistoryItem({
    required this.id,
    required this.code,
    required this.statusValue,
    required this.statusLabel,
    required this.items,
    required this.price,
    required this.hasInvoice,
    required this.fallbackName,
    this.date,
    this.servicePrice,
    this.serviceCurrency = '',
    this.priceAvailable = true,
  });

  bool get needsPriceDetails =>
      id > 0 && servicePrice == null && (!priceAvailable || awaitingPrice);

  bool get invoiceAvailable =>
      hasInvoice || statusValue.trim().toLowerCase() == 'invoiced';
  bool get isPrevious => const {
    'completed',
    'completed_paid',
    'completed_unpaid',
    'complete',
    'finished',
    'closed',
    'cancelled_by_customer',
    'canceled_by_customer',
    'cancelled',
    'canceled',
    'rejected',
    'delivered',
  }.contains(statusValue.toLowerCase());
  bool get isCancelled => const {
    'cancelled_by_customer',
    'canceled_by_customer',
    'cancelled',
    'canceled',
    'rejected',
  }.contains(statusValue.toLowerCase());
  bool get awaitingPrice => !isCancelled && !invoiceAvailable && price == 0;
  String title(bool ar) {
    final names = items
        .map((e) => e.name(ar))
        .where((e) => e.isNotEmpty)
        .toList();
    if (names.isNotEmpty) return names.join(' + ');
    return localizedOrderText(fallbackName, ar);
  }

  String get currency {
    for (final item in items) {
      if (item.currency.isNotEmpty) return item.currency;
    }
    return '';
  }

  factory OrderHistoryItem.fromJson(Map<String, dynamic> json) {
    final status = json['status'];
    final nameSource = json['service'] ?? json['product'] ?? json['category'];
    final returnedPrice = displayOrderPrice(json);
    return OrderHistoryItem(
      id: orderInt(json['id']),
      code: '${json['code'] ?? json['id'] ?? ''}',
      statusValue: status is Map
          ? '${status['value'] ?? ''}'
          : '${status ?? ''}',
      statusLabel: status is Map
          ? '${status['label'] ?? ''}'
          : '${status ?? ''}',
      items: (json['items'] as List? ?? [])
          .whereType<Map>()
          .map((e) => OrderHistoryLine.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      fallbackName: nameSource is Map ? orderMap(nameSource['name']) : {},
      servicePrice: _servicePrice(json),
      serviceCurrency: _serviceCurrency(json),
      price: returnedPrice ?? 0,
      priceAvailable: returnedPrice != null,
      hasInvoice:
          json['has_invoice'] == true ||
          json['has_invoice'] == 1 ||
          json['has_invoice'] == '1',
      date: DateTime.tryParse('${json['date'] ?? json['created_at'] ?? ''}'),
    );
  }
}

class OrderHistoryLine {
  final int id, quantity;
  final String type, currency;
  final Map<String, dynamic> localizedName;
  final double unitPrice, totalPrice;
  const OrderHistoryLine({
    required this.id,
    required this.quantity,
    required this.type,
    required this.localizedName,
    required this.unitPrice,
    required this.totalPrice,
    required this.currency,
  });
  String name(bool ar) => localizedOrderText(localizedName, ar);
  factory OrderHistoryLine.fromJson(Map<String, dynamic> json) {
    final item = orderMap(json['item']);
    final price = orderMap(item['price']);
    final label = price['label'];
    return OrderHistoryLine(
      id: orderInt(json['id']),
      quantity: orderInt(json['quantity']),
      type: '${json['type'] ?? ''}',
      localizedName: orderMap(item['name']),
      unitPrice: orderDouble(json['unit_price']),
      totalPrice: orderDouble(json['total_price']),
      currency: label is Map
          ? '${label['currency'] ?? ''}'
          : '${label ?? ''}'.replaceFirst(RegExp(r'^[\d.,\s]+'), '').trim(),
    );
  }
}

class OrdersHistoryModel {
  final int? total;
  final List<OrderHistoryItem> orders;
  final int currentPage, lastPage;
  const OrdersHistoryModel({
    required this.orders,
    this.total,
    this.currentPage = 1,
    this.lastPage = 1,
  });
  factory OrdersHistoryModel.fromJson(Map<String, dynamic> json) {
    final meta = orderMap(json['meta']);
    return OrdersHistoryModel(
      orders: (json['data'] as List)
          .map(
            (e) =>
                OrderHistoryItem.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList(),
      total: int.tryParse('${meta['total']}'),
      currentPage: orderInt(meta['current_page'], 1),
      lastPage: orderInt(meta['last_page'], 1),
    );
  }
}

Map<String, dynamic> orderMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : {};
int orderInt(dynamic value, [int fallback = 0]) =>
    int.tryParse('$value') ?? fallback;
double orderDouble(dynamic value) => double.tryParse('$value') ?? 0;
String localizedOrderText(Map<String, dynamic> value, bool ar) =>
    '${value[ar ? 'ar' : 'en'] ?? value[ar ? 'en' : 'ar'] ?? ''}';

// The service quote and the final invoice total can differ.
Map? _singleService(Map data) {
  if (data['service'] is Map) return data['service'] as Map;
  for (final key in ['services', 'items', 'products']) {
    final rows = data[key];
    if (rows is! List || rows.length != 1 || rows.first is! Map) continue;
    final line = rows.first as Map;
    if (line['service'] is Map) return line['service'] as Map;
    if (key == 'services' ||
        line['service_id'] != null ||
        '${line['type'] ?? line['item_type']}'.toLowerCase().endsWith(
          'service',
        )) {
      return line['item'] is Map ? line['item'] as Map : line;
    }
  }
  return null;
}

double? _servicePrice(Map data) {
  final explicit = displayAmount(data['service_price']);
  if (explicit != null) return explicit;
  final rows = data['items'] ?? data['products'] ?? data['services'];
  if (rows is List && rows.length == 1 && rows.first is Map) {
    final line = rows.first as Map;
    if (_singleService(data) != null) {
      final amount =
          displayAmount(line['total_price']) ??
          displayAmount(line['unit_price']);
      if (amount != null) return amount;
    }
  }
  return displayAmount(_singleService(data)?['price']);
}

String _serviceCurrency(Map data) {
  final price = _singleService(data)?['price'];
  final label = price is Map ? price['label'] : null;
  if (label is Map) return '${label['currency'] ?? ''}'.trim();
  return label is String
      ? label.replaceFirst(RegExp(r'^[\d.,\s]+'), '').trim()
      : '';
}
