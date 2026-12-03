import 'package:docelix_mobileapp/controllers/catalog_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/catalog_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CatalogsScreen extends StatelessWidget {
  CatalogsScreen({super.key});

  final CatalogController controller = Get.put(CatalogController());

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Scaffold(
      backgroundColor: colorsList.backgroundColor,

      // ============================================================
      // APP BAR (POLISHED DESIGN)
      // ============================================================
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
              color: Color(0xFF0A2342),
            ),
          ),
        ),
        title: Text(
          'Products',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: const Color(0xFF0A2342),
            fontSize: rs.sp(18),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: controller.refreshCatalog,
            icon: const Icon(
              Icons.refresh_rounded,
              color: Color(0xFF0A2342),
              size: 22,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // ============================================================
      // BODY (RESPONSIVE FULL WIDTH)
      // ============================================================
      body: SafeArea(
        child: ResponsivePage(
          maxWidth: rs.isPhone ? null : double.infinity,
          padding: EdgeInsets.zero,
          child: Obx(() {
            if (controller.isLoading.value && controller.catalogList.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.errorMessage.value.isNotEmpty &&
                controller.catalogList.isEmpty) {
              return Center(
                child: Text(
                  controller.errorMessage.value,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: colorsList.red,
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              );
            }

            final items = controller.catalogList;
            final cols = rs.listColumns;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: rs.s(12)),

                // ====================================================
                // 1. PAGE TITLE & SUBTITLE SECTION WITH COUNT BADGE
                // ====================================================
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: rs.pagePaddingH),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Product Catalog',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                color: const Color(0xFF0A2342),
                                fontSize: rs.sp(20),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: rs.s(2)),
                            Text(
                              'Manage, track, and organize your product catalog and services.',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                color: const Color(0xFF64748B),
                                fontSize: rs.sp(12),
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: rs.s(12),
                          vertical: rs.s(6),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Text(
                          '${items.length} Items',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: const Color(0xFF2563EB),
                            fontSize: rs.sp(11),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: rs.s(12)),

                // ====================================================
                // 2. SEARCH BAR
                // ====================================================
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: rs.pagePaddingH),
                  child: Container(
                    height: rs.s(44),
                    padding: EdgeInsets.symmetric(horizontal: rs.s(14)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: colorsList.borderColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          color: Color(0xFF94A3B8),
                          size: 20,
                        ),
                        SizedBox(width: rs.s(10)),
                        Expanded(
                          child: TextField(
                            onChanged: (val) {
                              // If search method exists in controller, wire it
                            },
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: const Color(0xFF0A2342),
                              fontSize: rs.sp(13),
                              fontWeight: FontWeight.normal,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Search products by name or code...',
                              hintStyle: TextStyle(
                                fontFamily: 'Roboto',
                                color: Color(0xFF94A3B8),
                                fontSize: 13,
                                fontWeight: FontWeight.normal,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.tune_rounded,
                          color: Color(0xFF94A3B8),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: rs.s(14)),

                // ====================================================
                // 3. CATALOG LIST / GRID
                // ====================================================
                Expanded(
                  child: items.isEmpty
                      ? RefreshIndicator(
                          onRefresh: controller.refreshCatalog,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: rs.s(120)),
                              Center(
                                child: Text(
                                  'No catalog items found.',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: rs.sp(15),
                                    fontWeight: FontWeight.normal,
                                    color: colorsList.textHintColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : cols <= 1
                          ? RefreshIndicator(
                              onRefresh: controller.refreshCatalog,
                              child: ListView.builder(
                                padding: EdgeInsets.only(
                                  left: rs.pagePaddingH,
                                  right: rs.pagePaddingH,
                                  top: rs.s(4),
                                  bottom: rs.s(96),
                                ),
                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: items.length,
                                itemBuilder: (context, index) {
                                  final item = items[index];
                                  return InkWell(
                                    onTap: () async {
                                      final result = await Get.toNamed(
                                        '/CatalogsDetailsScreen',
                                        arguments: item,
                                      );
                                      if (result == true) {
                                        controller.refreshCatalog();
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(16),
                                    child: _buildCatalogCard(
                                      context: context,
                                      item: item,
                                      asGridTile: false,
                                    ),
                                  );
                                },
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: controller.refreshCatalog,
                              child: GridView.builder(
                                padding: EdgeInsets.only(
                                  left: rs.pagePaddingH,
                                  right: rs.pagePaddingH,
                                  top: rs.s(4),
                                  bottom: rs.s(96),
                                ),
                                physics: const AlwaysScrollableScrollPhysics(),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  crossAxisSpacing: rs.s(12),
                                  mainAxisSpacing: rs.s(12),
                                  childAspectRatio: rs.isTablet
                                      ? (rs.isLandscape ? 2.10 : 2.75)
                                      : (rs.isLandscape ? 2.6 : 1.8),
                                ),
                                itemCount: items.length,
                                itemBuilder: (context, index) {
                                  final item = items[index];
                                  return InkWell(
                                    onTap: () async {
                                      final result = await Get.toNamed(
                                        '/CatalogsDetailsScreen',
                                        arguments: item,
                                      );
                                      if (result == true) {
                                        controller.refreshCatalog();
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(16),
                                    child: _buildCatalogCard(
                                      context: context,
                                      item: item,
                                      asGridTile: true,
                                    ),
                                  );
                                },
                              ),
                            ),
                ),
              ],
            );
          }),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Get.toNamed(
            '/AddItemScreen',
            arguments: 'Add Item Screen',
          );

          if (result == true) {
            controller.refreshCatalog();
          }
        },
        backgroundColor: colorsList.colorButton,
        foregroundColor: colorsList.colorWhite,
        elevation: 4,
        icon: const Icon(
          Icons.add_rounded,
        ),
        label: Text(
          'Add Item',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: rs.sp(14),
            fontWeight: FontWeight.w600,
            color: colorsList.colorWhite,
          ),
        ),
      ),
    );
  }

  // ================================================================
  // CATALOG CARD ITEM (POLISHED DESIGN)
  // ================================================================
  Widget _buildCatalogCard({
    required BuildContext context,
    required CatalogModel item,
    bool asGridTile = false,
  }) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    final String itemName = item.articleName?.isNotEmpty == true
        ? item.articleName!
        : 'Unnamed Item';

    final String articleNo = item.articleNumber?.isNotEmpty == true
        ? item.articleNumber!
        : '—';

    final String itemTypeStr =
        item.itemType?.toLowerCase().trim() ?? 'service';
    final bool isService = itemTypeStr == 'service';
    final Color typeColor =
        isService ? const Color(0xFF16A34A) : const Color(0xFF2563EB);
    final String typeLabel = isService ? 'Service' : 'Physical';

    final num stockQtyNum = item.stockQty ?? 0;
    final bool isOutOfStock = stockQtyNum <= 0 && !isService;

    final String priceStr = controller.formatCurrency(item.unitPriceNet);
    final String vatStr =
        item.vatRate != null ? '${_formatNum(item.vatRate!)}%' : '0%';
    final String unitStr =
        item.unitCode?.isNotEmpty == true ? item.unitCode! : '—';
    final String qtyStr =
        item.defaultQty != null ? _formatNum(item.defaultQty!) : '1';
    final String dateStr = _formatDate(item.createdAt);

    return Container(
      margin: EdgeInsets.only(bottom: asGridTile ? 0 : rs.s(14)),
      padding: EdgeInsets.all(isTab ? 10 : rs.s(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // TOP ROW: ITEM NAME + ARTICLE NO + TYPE BADGE + OUT OF STOCK
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      itemName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTab ? 14 : rs.sp(15),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0A2342),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Code: $articleNo',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTab ? 11.5 : rs.sp(12),
                        fontWeight: FontWeight.normal,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // TYPE BADGE
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: typeColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: typeColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          typeLabel,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: isTab ? 10.5 : rs.sp(11),
                            fontWeight: FontWeight.w600,
                            color: typeColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // OUT OF STOCK BADGE IF PHYSICAL & STOCK <= 0
                  if (isOutOfStock) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: Color(0xFFDC2626),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Out of stock',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: isTab ? 10.5 : rs.sp(11),
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: isTab ? 4 : 10),
            child: const Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),

          // DETAILS GRID ROW: UNIT | DEFAULT QTY | STOCK | VAT | CREATED | PRICE
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _miniStat(context, 'UNIT', unitStr),
                const SizedBox(width: 14),
                _miniStat(context, 'QTY', qtyStr),
                if (!isService) ...[
                  const SizedBox(width: 14),
                  _miniStat(context, 'STOCK', _formatNum(stockQtyNum.toDouble())),
                ],
                const SizedBox(width: 14),
                _miniStat(context, 'VAT', vatStr),
                const SizedBox(width: 14),
                _miniStat(context, 'CREATED', dateStr),
                const SizedBox(width: 14),
                _miniStat(context, 'PRICE (NET)', priceStr, isPrimary: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(
    BuildContext context,
    String label,
    String value, {
    bool isPrimary = false,
  }) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: isTab ? 9.5 : rs.sp(10),
            color: const Color(0xFF94A3B8),
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: isTab ? 12 : rs.sp(12.5),
            fontWeight: FontWeight.w600,
            color: isPrimary ? const Color(0xFF063C70) : const Color(0xFF0A2342),
          ),
        ),
      ],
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