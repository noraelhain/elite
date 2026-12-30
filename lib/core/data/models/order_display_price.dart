// Display only. Never use an estimated item price to submit a payment.
double? displayAmount(dynamic raw) {
  if (raw is Map) raw = raw['final_value'] ?? raw['value'];
  final value = double.tryParse('$raw');
  return value != null && value.isFinite ? value : null;
}

double? displayLinePrice(Map line) {
  final total = displayAmount(line['total_price']);
  if (total != null) return total;
  final item = line['item'] ?? line['service'] ?? line['product'];
  final unit =
      displayAmount(line['unit_price']) ??
      displayAmount(line['price']) ??
      (item is Map ? displayAmount(item['price']) : null);
  final quantity = int.tryParse('${line['quantity'] ?? 1}');
  if (unit == null || quantity == null || quantity <= 0) return null;
  return displayAmount(unit * quantity);
}

double? displayOrderPrice(Map order) {
  for (final key in ['price', 'total', 'total_price', 'service_price']) {
    final value = displayAmount(order[key]);
    if (value != null) return value;
  }
  for (final key in ['items', 'products', 'services']) {
    final lines = order[key];
    if (lines is! List || lines.isEmpty) continue;
    double sum = 0;
    for (final line in lines) {
      if (line is! Map) return null;
      final value = displayLinePrice(line);
      if (value == null) return null;
      sum += value;
    }
    return displayAmount(sum);
  }
  return displayLinePrice(order);
}
