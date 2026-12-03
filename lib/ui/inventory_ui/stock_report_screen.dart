import 'package:docelix_mobileapp/controllers/stock_report_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/stock_report_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StockReportScreen extends StatefulWidget {
  const StockReportScreen({super.key});

  @override
  State<StockReportScreen> createState() => _StockReportScreenState();
}

class _StockReportScreenState extends State<StockReportScreen> {
  final StockReportController controller = Get.put(StockReportController());

  static const Color _navyText = Color(0xFF0A2342);
  static const Color _secondaryText = Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    return Scaffold(
      backgroundColor: colorsList.backgroundColor,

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
            onPressed: () => Get.back(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: 18,
              color: _navyText,
            ),
          ),
        ),
        title: Text(
          'Stock in & out report',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: _navyText,
            fontSize: rs.sp(18),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: controller.exportReportPdf,
            icon: const Icon(
              Icons.picture_as_pdf_outlined,
              color: colorsList.iconColor,
              size: 20,
            ),
            tooltip: 'Export PDF',
          ),
          const SizedBox(width: 8),
        ],
      ),

      // ==========================================================
      // BODY (RESPONSIVE FULL WIDTH)
      // ==========================================================
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: rs.s(12)),

            // ======================================================
            // 1. PAGE TITLE & SUBTITLE SECTION WITH COUNT BADGE
            // ======================================================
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
                          'Stock Report',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: _navyText,
                            fontSize: rs.sp(20),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: rs.s(2)),
                        Text(
                          'Track stock movements, low stock alerts, and inventory balances.',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: _secondaryText,
                            fontSize: rs.sp(12),
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Obx(
                    () => Container(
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
                        '${controller.filteredRows.length} Items',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: colorsList.textColor,
                          fontSize: rs.sp(12),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: rs.s(12)),

            // ======================================================
            // 2. SEARCH BAR BELOW APP BAR
            // ======================================================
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
                        onChanged: controller.onSearchChanged,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: colorsList.textColor,
                          fontSize: isTab ? 13 : rs.sp(13),
                          fontWeight: FontWeight.normal,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search product, SKU or category...',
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
                    Obx(() {
                      if (controller.searchQuery.value.isNotEmpty) {
                        return IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18, color: Color(0xFF94A3B8)),
                          onPressed: () => controller.closeSearch(),
                        );
                      }
                      return const Icon(
                        Icons.tune_rounded,
                        color: Color(0xFF94A3B8),
                        size: 18,
                      );
                    }),
                  ],
                ),
              ),
            ),

            SizedBox(height: rs.s(12)),

            // ======================================================
            // 3. FILTER CONTROLS BAR (PRESET + DATE RANGE)
            // ======================================================
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: rs.pagePaddingH,
                vertical: 10,
              ),
              color: Colors.white,
              child: Column(
                children: [
                  Row(
                    children: [
                      // PRESET PERIOD DROPDOWN
                      Expanded(
                        flex: 4,
                        child: Obx(
                          () => Container(
                            height: 38,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: controller.selectedPreset.value,
                                isExpanded: true,
                                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                                    size: 18, color: Color(0xFF64748B)),
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 12,
                                  fontWeight: FontWeight.normal,
                                  color: Color(0xFF1E293B),
                                ),
                                items: const [
                                  DropdownMenuItem(
                                      value: 'this_month', child: Text('This month')),
                                  DropdownMenuItem(
                                      value: 'last_month', child: Text('Last month')),
                                  DropdownMenuItem(
                                      value: 'this_year', child: Text('This year')),
                                  DropdownMenuItem(
                                      value: 'custom', child: Text('Custom')),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    controller.selectPresetPeriod(val);
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // FROM DATE PICKER
                      Expanded(
                        flex: 3,
                        child: Obx(
                          () => InkWell(
                            onTap: () => controller.pickFromDate(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDateUI(controller.fromDate.value),
                                    style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 12,
                                      fontWeight: FontWeight.normal,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.calendar_month_outlined,
                                    size: 15,
                                    color: Color(0xFF64748B),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // TO DATE PICKER
                      Expanded(
                        flex: 3,
                        child: Obx(
                          () => InkWell(
                            onTap: () => controller.pickToDate(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              height: 38,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDateUI(controller.toDate.value),
                                    style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 12,
                                      fontWeight: FontWeight.normal,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.calendar_month_outlined,
                                    size: 15,
                                    color: Color(0xFF64748B),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // STATUS CHIPS (ALL STOCK, LOW STOCK, OUT OF STOCK)
                  Obx(
                    () => Row(
                      children: [
                        _filterChip('All stock', 'all', controller),
                        const SizedBox(width: 8),
                        _filterChip('Low stock', 'low', controller),
                        const SizedBox(width: 8),
                        _filterChip('Out of stock', 'out', controller),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // ======================================================
            // 4. REPORT CONTENT LIST / GRID
            // ======================================================
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.filteredRows.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.errorMessage.value.isNotEmpty &&
                    controller.filteredRows.isEmpty) {
                  return Center(
                    child: Text(
                      controller.errorMessage.value,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: colorsList.red,
                        fontSize: rs.sp(12),
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  );
                }

                final rows = controller.filteredRows;
                final cols = rs.listColumns;

                return RefreshIndicator(
                  onRefresh: controller.fetchStockReport,
                  child: ResponsivePage(
                    maxWidth: rs.isPhone ? null : double.infinity,
                    padding: EdgeInsets.zero,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(rs.pagePaddingH),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // STATS SUMMARY GRID (4 BOXES)
                          Row(
                            children: [
                              Expanded(
                                child: _summaryStatBox(
                                  context,
                                  'STOCK ITEMS',
                                  '${controller.totalItems}',
                                  const Color(0xFF1E293B),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _summaryStatBox(
                                  context,
                                  'MOVEMENTS',
                                  '${controller.totalMovements}',
                                  const Color(0xFF1E293B),
                                ),
                              ),
                              if (isTab) ...[
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _summaryStatBox(
                                    context,
                                    'LOW STOCK',
                                    '${controller.lowStockCount}',
                                    const Color(0xFFD97706),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _summaryStatBox(
                                    context,
                                    'OUT OF STOCK',
                                    '${controller.outOfStockCount}',
                                    const Color(0xFFDC2626),
                                  ),
                                ),
                              ],
                            ],
                          ),

                          if (!isTab) ...[
                            const SizedBox(height: 10),

                            Row(
                              children: [
                                Expanded(
                                  child: _summaryStatBox(
                                    context,
                                    'LOW STOCK',
                                    '${controller.lowStockCount}',
                                    const Color(0xFFD97706),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _summaryStatBox(
                                    context,
                                    'OUT OF STOCK',
                                    '${controller.outOfStockCount}',
                                    const Color(0xFFDC2626),
                                  ),
                                ),
                              ],
                            ),
                          ],

                          const SizedBox(height: 16),

                          if (rows.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 40),
                                child: Text(
                                  'No stock report items found for selected period.',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 14,
                                    fontWeight: FontWeight.normal,
                                    color: colorsList.textHintColor,
                                  ),
                                ),
                              ),
                            )
                          else if (cols > 1)
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: rs.isLandscape ? 2.10 : 2.95,
                              ),
                              itemCount: rows.length,
                              itemBuilder: (context, index) {
                                return _buildReportCard(
                                  context: context,
                                  row: rows[index],
                                  asGridTile: true,
                                );
                              },
                            )
                          else
                            ...rows.map((row) {
                              return _buildReportCard(
                                context: context,
                                row: row,
                                asGridTile: false,
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // FILTER CHIP WIDGET
  // ================================================================
  Widget _filterChip(String label, String value, StockReportController ctrl) {
    final bool isSelected = ctrl.stockFilter.value == value;

    return Expanded(
      child: GestureDetector(
        onTap: () => ctrl.setFilter(value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  // ================================================================
  // SUMMARY STAT BOX
  // ================================================================
  Widget _summaryStatBox(BuildContext context, String label, String value, Color textColor) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    return Container(
      padding: EdgeInsets.all(isTab ? 14 : rs.s(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: isTab ? 10 : rs.sp(10),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: isTab ? 20 : rs.sp(20),
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // STOCK REPORT ROW CARD
  // ================================================================
  Widget _buildReportCard({
    required BuildContext context,
    required StockReportRowModel row,
    bool asGridTile = false,
  }) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    final String statusStr = row.status.toLowerCase().trim();
    Color statusBg;
    Color statusFg;
    String statusLabel;

    if (statusStr == 'out' || row.closing <= 0) {
      statusBg = const Color(0xFFFEE2E2);
      statusFg = const Color(0xFFDC2626);
      statusLabel = 'Out of stock';
    } else if (statusStr == 'low' || row.closing <= row.minStock) {
      statusBg = const Color(0xFFFEF3C7);
      statusFg = const Color(0xFFD97706);
      statusLabel = 'Low stock';
    } else {
      statusBg = const Color(0xFFDCFCE7);
      statusFg = const Color(0xFF16A34A);
      statusLabel = 'In stock';
    }

    return Container(
      margin: EdgeInsets.only(bottom: asGridTile ? 0 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4EAF1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(isTab ? 14 : rs.s(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // TOP ROW: PRODUCT NAME + CODE + STATUS BADGE
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.articleName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTab ? 15 : rs.sp(15),
                          fontWeight: FontWeight.w600,
                          color: _navyText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Code: ${row.articleNumber}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTab ? 12 : rs.sp(12),
                          fontWeight: FontWeight.normal,
                          color: _secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(color: statusFg, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTab ? 11 : rs.sp(11),
                          fontWeight: FontWeight.w600,
                          color: statusFg,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            Padding(
              padding: EdgeInsets.symmetric(vertical: isTab ? 4 : 10),
              child: const Divider(height: 1, color: Color(0xFFF0F4F8)),
            ),

            // DETAILS ROW: OPENING | IN | OUT | CLOSING
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _statColumn(context, 'OPENING', '${_formatNum(row.opening)} ${row.unitCode}'),
                _statColumn(context, 'STOCK IN', row.qtyIn > 0 ? '+${_formatNum(row.qtyIn)} ${row.unitCode}' : '—'),
                _statColumn(context, 'STOCK OUT', row.qtyOut > 0 ? '-${_formatNum(row.qtyOut)} ${row.unitCode}' : '—'),
                _statColumn(context, 'CLOSING BALANCE', '${_formatNum(row.closing)} ${row.unitCode}', isBold: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statColumn(BuildContext context, String label, String value, {bool isBold = false}) {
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
            fontWeight: FontWeight.w600,
            color: const Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: isTab ? 12.5 : rs.sp(12.5),
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            color: isBold ? const Color(0xFF063C70) : _navyText,
          ),
        ),
      ],
    );
  }

  String _formatDateUI(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d.$m.${date.year}';
  }

  String _formatNum(double num) {
    if (num == num.roundToDouble()) {
      return num.toInt().toString();
    }
    return num.toStringAsFixed(2);
  }
}