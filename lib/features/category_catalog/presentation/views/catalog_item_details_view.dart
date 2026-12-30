import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_styles.dart';
import '../../../../core/functions/is_arabic.dart';
import '../../../../core/widgets/back_icon_button.dart';
import '../../data/models/catalog_model.dart';
import '../widgets/service_image_gallery.dart';
import '../../../checkout/data/models/order_draft.dart';
import '../../../checkout/presentation/views/order_details_view.dart';

class CatalogItemDetailsView extends StatefulWidget {
  const CatalogItemDetailsView({
    super.key,
    required this.item,
    required this.canAdd,
  });
  final CatalogItem item;
  final bool canAdd;

  @override
  State<CatalogItemDetailsView> createState() => _CatalogItemDetailsState();
}

class _CatalogItemDetailsState extends State<CatalogItemDetailsView> {
  CatalogItem get item => widget.item;
  OrderDraft? draft;

  void requestService() {
    if (draft?.orderId != null) draft = null;
    final order = draft ??= OrderDraft(
      items: [item],
      quantities: {item.key: 1},
    );
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => OrderDetailsView(order: order)));
  }

  @override
  Widget build(BuildContext context) {
    final ar = isArabic(context);
    String text(String arabic, String english) => ar ? arabic : english;
    final description = item.details(ar);
    final category = item.localized(item.categoryName, ar);
    final main = item.localized(item.mainCategoryName, ar);
    return Scaffold(
      bottomNavigationBar: item.isProduct && !widget.canAdd
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: item.isProduct
                      ? () => Navigator.pop(context, true)
                      : requestService,
                  icon: Icon(
                    item.isProduct
                        ? Icons.add_shopping_cart
                        : Icons.calendar_month_outlined,
                  ),
                  label: Text(
                    item.isProduct
                        ? text('إضافة للسلة', 'Add to cart')
                        : text('اطلب الخدمة', 'Request service'),
                  ),
                ),
              ),
            ),
      appBar: AppBar(
        leading: const BackIconButton(),
        backgroundColor: Colors.white,
        titleSpacing: -1,
        scrolledUnderElevation: 0,
        elevation: 0,
        title: Text(
          item.isProduct
              ? text('تفاصيل المنتج', 'Product details')
              : text('تفاصيل الخدمة', 'Service details'),
          style: AppStyles.styleSemiBold18(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          children: [
            ServiceImageGallery(item: item),
            SizedBox(height: 12.h),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.splashBackgroundStart,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    item.title(ar),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF303030),
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      item.isProduct
                          ? text('وصف المنتج', 'Product description')
                          : text('وصف الخدمة', 'Service description'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: Color(0xFF6A6A6A),
                      ),
                    ),
                  ],
                  SizedBox(height: 12.h),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        if (main.isNotEmpty || category.isNotEmpty) ...[
                          _InfoRow(
                            Icons.category_outlined,
                            text('القسم', 'Category'),
                            [
                              main,
                              category,
                            ].where((v) => v.isNotEmpty).join(' / '),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if ((item.originalPrice ?? 0) > item.price) ...[
                          _InfoRow(
                            Icons.local_offer_outlined,
                            text('السعر قبل الخصم', 'Original price'),
                            '${item.originalPrice!.toStringAsFixed(2)} ${item.currency}',
                          ),
                          const SizedBox(height: 10),
                        ],
                        _InfoRow(
                          Icons.sell_outlined,
                          text('السعر', 'Price'),
                          item.priceLabel,
                        ),
                        if (item.isProduct && item.stock != null) ...[
                          const SizedBox(height: 10),
                          _InfoRow(
                            Icons.inventory_2_outlined,
                            text('الكمية المتاحة', 'In stock'),
                            item.stock! <= 0
                                ? AppStrings.outOfStock.tr()
                                : item.stock.toString(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18.h),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFFE6F3EA),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: const Color(0xFF2F9D5C)),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Color(0xFF696969)),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF333333),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
