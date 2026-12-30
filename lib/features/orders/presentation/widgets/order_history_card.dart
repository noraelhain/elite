import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/functions/is_arabic.dart';
import '../../../../core/services/service_locator.dart';
import '../../data/repos/order_details_repo.dart';
import '../../data/models/orders_history_model.dart';
import '../views/order_invoice_view.dart';
import 'orders_history_helpers.dart';

class OrderHistoryCard extends StatelessWidget {
  final OrderHistoryItem order;
  final VoidCallback onDetails;
  const OrderHistoryCard({
    super.key,
    required this.order,
    required this.onDetails,
  });
  @override
  Widget build(BuildContext context) {
    final title = order.title(isArabic(context));
    final invoiced = order.invoiceAvailable;
    final color = order.isCancelled
        ? const Color(0xFFE46A4B)
        : order.isPrevious
        ? AppColors.badgeTextGreen
        : const Color(0xFF3678E9);
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.unselectedBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  title.isEmpty
                      ? ordersText(
                          context,
                          'طلب #${order.code}',
                          'Order #${order.code}',
                        )
                      : title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    height: 1.5,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Flexible(
                flex: 2,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  child: Text(
                    orderStatusText(context, order),
                    style: TextStyle(fontSize: 10.sp, color: color),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            [
              '#${order.code}',
              if (order.date != null)
                DateFormat(
                  'd MMMM yyyy',
                  isArabic(context) ? 'ar' : 'en',
                ).format(order.date!.toLocal()),
            ].join(' · '),
            style: TextStyle(fontSize: 11.sp, color: AppColors.subtitleGrey),
          ),
          SizedBox(height: 14.h),
          const Divider(height: 1, color: AppColors.unselectedBorder),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _OrderCardPrice(key: ObjectKey(order), order: order),
              ),
              TextButton(
                onPressed: onDetails,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.subtitleGrey,
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                ),
                child: Text(
                  ordersText(context, 'التفاصيل', 'Details'),
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
            ],
          ),
          if (invoiced) ...[
            SizedBox(height: 6.h),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OrderInvoiceView(orderId: order.id),
                ),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: Size(double.infinity, 40.h),
                foregroundColor: AppColors.badgeTextGreen,
                side: const BorderSide(color: AppColors.primaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              icon: const Icon(Icons.receipt_long_outlined, size: 18),
              label: Text(ordersText(context, 'عرض الفاتورة', 'View invoice')),
            ),
          ],
        ],
      ),
    );
  }
}

class _OrderCardPrice extends StatefulWidget {
  const _OrderCardPrice({required super.key, required this.order});
  final OrderHistoryItem order;
  @override
  State<_OrderCardPrice> createState() => _OrderCardPriceState();
}

class _OrderCardPriceState extends State<_OrderCardPrice> {
  Future<OrderHistoryItem?>? details;

  @override
  void initState() {
    super.initState();
    if (widget.order.needsPriceDetails) details = fetchPrice(widget.order.id);
  }

  Future<OrderHistoryItem?> fetchPrice(int id) async {
    final result = await getIt<OrderDetailsRepo>().getDetails(id);
    return result.fold<OrderHistoryItem?>(
      (_) => null,
      (model) => model.order.id == id ? model.order : null,
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<OrderHistoryItem?>(
    future: details,
    builder: (context, snapshot) {
      final summary = widget.order;
      final data = snapshot.data;
      final order =
          data != null && (data.servicePrice != null || data.priceAvailable)
          ? data
          : summary;
      final quote = order.servicePrice;
      final amount = quote ?? (order.priceAvailable ? order.price : null);
      final total = summary.priceAvailable ? summary.price : order.price;
      final currency = [
        if (quote != null) order.serviceCurrency,
        order.currency,
        summary.currency,
      ].firstWhere((s) => s.isNotEmpty, orElse: () => '');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            quote != null
                ? ordersText(context, 'سعر الخدمة', 'Service price')
                : ordersText(context, 'السعر', 'Price'),
            style: TextStyle(fontSize: 12.sp, color: AppColors.subtitleGrey),
          ),
          if (snapshot.connectionState == ConnectionState.waiting)
            const LinearProgressIndicator()
          else
            Text(
              amount == null
                  ? ordersText(context, 'السعر غير متاح', 'Price unavailable')
                  : '${amount.toStringAsFixed(2)} $currency'.trim(),
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.badgeTextGreen,
              ),
            ),
          if (quote != null &&
              total != quote &&
              (total > 0 || summary.invoiceAvailable && summary.priceAvailable))
            Text(
              '${ordersText(context, 'الإجمالي', 'Total')} ${total.toStringAsFixed(2)} $currency'
                  .trim(),
              style: TextStyle(fontSize: 12.sp, color: AppColors.subtitleGrey),
            ),
        ],
      );
    },
  );
}
