import '../../../../core/constants/end_points.dart';

class CatalogItem {
  final int id;
  final Map<String, dynamic> name, description;
  final Map<String, dynamic> categoryName, mainCategoryName;
  final double? originalPrice;
  final double price;
  final String priceLabel, currency, image;
  final List<String> alternateImages;
  final String? categoryImage;
  final int? stock;
  final bool isProduct;

  const CatalogItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.priceLabel,
    required this.currency,
    required this.image,
    required this.isProduct,
    this.stock,
    this.categoryName = const {},
    this.mainCategoryName = const {},
    this.originalPrice,
    this.categoryImage,
    this.alternateImages = const [],
  });

  String get key => '${isProduct ? 'product' : 'service'}:$id';
  String localized(Map<String, dynamic> value, bool ar) =>
      (value[ar ? 'ar' : 'en'] ?? value[ar ? 'en' : 'ar'] ?? '').toString();
  String title(bool ar) => localized(name, ar);
  String details(bool ar) => localized(description, ar)
      .replaceAll(RegExp(r'<br\s*/?>|</(?:p|li)>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll(RegExp(r'[^\S\n]+'), ' ')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();

  factory CatalogItem.fromJson(
    Map<String, dynamic> json, {
    required bool isProduct,
  }) {
    final price = json['price'] as Map<String, dynamic>? ?? {};
    final label = price['label'];
    final base = Uri.parse(EndPoints.imageBaseUrl);
    final images = <String>{};
    void addImage(dynamic value) {
      if (value is List) {
        value.forEach(addImage);
        return;
      }
      if (value is Map) {
        addImage(value['url']);
        return;
      }
      if (value is! String) return;
      final path = value.trim();
      if (path.isEmpty || path == 'null') return;
      final ref = Uri.tryParse(path);
      if (ref == null || ref.path.isEmpty) return;
      var url = base.resolveUri(ref);
      if (!url.isScheme('https') && !url.isScheme('http')) return;
      if (url.host == base.host) url = url.replace(scheme: 'https');
      images.add(url.toString());
    }

    addImage(json['image']);
    addImage(json['thumbnail']);
    addImage(json['gallery']);
    addImage(json['images']);
    final category = json['category'];
    final main = category is Map ? category['maincategory'] : null;
    final itemCount = images.length;
    if (category is Map) addImage(category['image']);
    Map<String, dynamic> localized(dynamic value) => value is Map
        ? Map<String, dynamic>.from(value)
        : {'ar': value ?? '', 'en': value ?? ''};
    return CatalogItem(
      id: (json['id'] as num).toInt(),
      categoryName: localized(category is Map ? category['name'] : null),
      mainCategoryName: localized(main is Map ? main['name'] : null),
      originalPrice: double.tryParse('${price['original_value']}'),
      name: localized(json['name']),
      description: localized(json['description']),
      price: double.tryParse('${price['value']}') ?? 0,
      priceLabel: label is Map
          ? '${label['original'] ?? price['value']} ${label['currency'] ?? ''}'
                .trim()
          : '${label ?? price['value'] ?? ''}',
      currency: label is Map
          ? '${label['currency'] ?? ''}'
          : (label?.toString().replaceFirst(RegExp(r'^[\d.,\s]+'), '').trim() ??
                ''),
      categoryImage: images.length > itemCount ? images.last : null,
      image: images.firstOrNull ?? '',
      alternateImages: images.skip(1).toList(growable: false),
      stock: json['stock'] == null ? null : int.tryParse('${json['stock']}'),
      isProduct: isProduct,
    );
  }
}

class CatalogPage {
  final List<CatalogItem> items;
  final int currentPage, lastPage, total;
  const CatalogPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });
  factory CatalogPage.fromJson(
    Map<String, dynamic> json, {
    required bool isProduct,
  }) {
    final items = (json['data'] as List)
        .map(
          (e) => CatalogItem.fromJson(
            Map<String, dynamic>.from(e as Map),
            isProduct: isProduct,
          ),
        )
        .toList();
    final meta = json['meta'] as Map?;
    return CatalogPage(
      items: items,
      currentPage: (meta?['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta?['last_page'] as num?)?.toInt() ?? 1,
      total: (meta?['total'] as num?)?.toInt() ?? items.length,
    );
  }
}
