import 'package:docelix_mobileapp/controllers/catalogs_details_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/catalog_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CatalogsDetailsScreen extends StatefulWidget {
  const CatalogsDetailsScreen({super.key});

  @override
  State<CatalogsDetailsScreen> createState() => _CatalogsDetailsScreenState();
}

class _CatalogsDetailsScreenState extends State<CatalogsDetailsScreen> {
  final CatalogsDetailsController controller =
      Get.put(CatalogsDetailsController());

  static const Color _navyText = Color(0xFF0A2342);
  static const Color _secondaryText = Color(0xFF64748B);
  static const Color _cardBorder = Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      // ==========================================================
      // APP BAR (POLISHED DESIGN WITH CIRCULAR BACK BUTTON)
      // ==========================================================
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFFEFF6FF),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: Get.back,
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: 18,
              color: _navyText,
            ),
          ),
        ),
        title: Obx(() {
          final artNum = controller.item.value?.articleNumber ?? '';
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Stock Addition Details',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: _navyText,
                  fontSize: rs.sp(17),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                artNum.isNotEmpty ? '#$artNum' : 'Stock Item',
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: _secondaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          );
        }),
      ),

      // ==========================================================
      // BODY (RESPONSIVE FULL WIDTH)
      // ==========================================================
      body: Obx(() {
        final item = controller.item.value;

        if (item == null) {
          return const Center(
            child: Text(
              'Stock information not available.',
              style: TextStyle(
                fontFamily: 'Roboto',
                color: _secondaryText,
                fontSize: 15,
                fontWeight: FontWeight.normal,
              ),
            ),
          );
        }

        final String itemTypeStr =
            item.itemType?.toLowerCase().trim() ?? 'service';
        final bool isService = itemTypeStr == 'service';
        final Color typeColor =
            isService ? const Color(0xFF16A34A) : const Color(0xFF2563EB);
        final String typeLabel = isService ? 'Service' : 'Physical';

        return SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ResponsivePage(
                  maxWidth: rs.isPhone ? null : double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    rs.isPhone ? rs.pagePaddingH : 16.0,
                    rs.s(8),
                    rs.isPhone ? rs.pagePaddingH : 16.0,
                    rs.s(32),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ====================================================
                        // 1. HEADER CARD
                        // ====================================================
                        _buildHeaderCard(context, item, isService, typeColor, typeLabel),

                        const SizedBox(height: 16),

                        // ====================================================
                        // 2. STOCK DETAILS CARD
                        // ====================================================
                        _sectionTitle('Stock Details', isTab),
                        const SizedBox(height: 8),

                        _buildStockDetailsCard(context, item, isService, typeLabel),

                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ),

              // ==========================================================
              // BOTTOM ACTIONS BAR (EDIT & DELETE)
              // ==========================================================
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  rs.isPhone ? rs.pagePaddingH : 16.0,
                  12,
                  rs.isPhone ? rs.pagePaddingH : 16.0,
                  16,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: _cardBorder),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final result = await Get.toNamed(
                            '/EditCatalogsScreen',
                            arguments: item,
                          );

                          if (result == true) {
                            Get.back(result: true);
                          }
                        },
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text(
                          'Edit Item',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _navyText,
                          side: const BorderSide(color: Color(0xFFD0D5DD)),
                          padding: EdgeInsets.symmetric(vertical: rs.isPhone ? 12 : 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Obx(
                        () => ElevatedButton.icon(
                          onPressed: controller.isDeleting.value
                              ? null
                              : controller.deleteCatalogItem,
                          icon: controller.isDeleting.value
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.delete_outline_rounded, size: 18),
                          label: Text(
                            controller.isDeleting.value
                                ? 'Deleting...'
                                : 'Delete Stock',
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(vertical: rs.isPhone ? 12 : 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  // ================================================================
  // 1. HEADER CARD
  // ================================================================
  Widget _buildHeaderCard(
    BuildContext context,
    CatalogModel item,
    bool isService,
    Color typeColor,
    String typeLabel,
  ) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTab ? 18 : rs.s(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isService
                  ? Icons.design_services_outlined
                  : Icons.inventory_2_outlined,
              color: typeColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.articleName ?? 'Unnamed Item',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTab ? 18 : rs.sp(18),
                    fontWeight: FontWeight.w500,
                    color: _navyText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Code: ${item.articleNumber ?? '—'}',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTab ? 13 : rs.sp(13),
                    fontWeight: FontWeight.normal,
                    color: _secondaryText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              typeLabel,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: isTab ? 11 : rs.sp(11),
                color: typeColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // 2. STOCK DETAILS CARD
  // ================================================================
  Widget _buildStockDetailsCard(
    BuildContext context,
    CatalogModel item,
    bool isService,
    String typeLabel,
  ) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTab ? 18 : rs.s(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _detailRow(context, 'Item Name', item.articleName ?? '—'),
          _detailRow(context, 'Article Code', item.articleNumber ?? '—'),
          _detailRow(context, 'Item Type', typeLabel),
          _detailRow(context, 'Unit', item.unitCode ?? '—'),
          _detailRow(
            context,
            'Default Qty',
            item.defaultQty != null
                ? _formatNum(item.defaultQty!)
                : '1',
          ),
          _detailRow(
            context,
            'Net Price',
            controller.formatCurrency(item.unitPriceNet),
          ),
          _detailRow(
            context,
            'Gross Price',
            controller.formatCurrency(item.unitPriceGross),
          ),
          _detailRow(
            context,
            'VAT %',
            item.vatRate != null ? '${_formatNum(item.vatRate!)}%' : '0%',
          ),
          if (item.purchasePriceNet != null)
            _detailRow(
              context,
              'Purchase Price',
              controller.formatCurrency(item.purchasePriceNet),
            ),
          if (!isService) ...[
            _detailRow(
              context,
              'Stock Quantity',
              item.stockQty != null
                  ? _formatNum(item.stockQty!)
                  : '0',
            ),
            _detailRow(
              context,
              'Min Stock',
              item.minStock != null
                  ? _formatNum(item.minStock!)
                  : '0',
            ),
          ],
          _detailRow(
            context,
            'Created Date',
            _formatDate(item.createdAt),
            showBorder: (item.description ?? '').isNotEmpty,
          ),
          if ((item.description ?? '').isNotEmpty)
            _detailRow(context, 'Description', item.description!, showBorder: false),
        ],
      ),
    );
  }

  // ================================================================
  // HELPER WIDGETS
  // ================================================================
  Widget _sectionTitle(String title, bool isTab) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Roboto',
        color: _navyText,
        fontSize: isTab ? 15 : 16,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _detailRow(
    BuildContext context,
    String label,
    String value, {
    bool showBorder = true,
  }) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    return Container(
      padding: EdgeInsets.symmetric(vertical: isTab ? 10 : 12),
      decoration: showBorder
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF0F4F8)),
              ),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: isTab ? 13 : rs.sp(13),
              fontWeight: FontWeight.normal,
              color: _secondaryText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: isTab ? 13 : rs.sp(13),
                fontWeight: FontWeight.w500,
                color: _navyText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.trim().isEmpty) return '—';
    try {
      final parsed = DateTime.parse(dateStr);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
    } catch (_) {
      return dateStr;
    }
  }

  String _formatNum(double num) {
    if (num == num.roundToDouble()) {
      return num.toInt().toString();
    }
    return num.toStringAsFixed(2);
  }
}