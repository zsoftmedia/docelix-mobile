import 'package:docelix_mobileapp/controllers/stock_adjustment_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/stock_adjustment_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StockAdjustmentScreen extends StatefulWidget {
  const StockAdjustmentScreen({super.key});

  @override
  State<StockAdjustmentScreen> createState() => _StockAdjustmentScreenState();
}

class _StockAdjustmentScreenState extends State<StockAdjustmentScreen> {
  final StockAdjustmentController _stockAdjustmentController =
      Get.put(StockAdjustmentController());

  static const Color _navyText = Color(0xFF0A2342);
  static const Color _secondaryText = Color(0xFF64748B);
  static const Color _cardBorder = Color(0xFFE2E8F0);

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
            onPressed: () {
              if (_stockAdjustmentController.isSearching.value) {
                _stockAdjustmentController.closeSearch();
              } else {
                Get.back();
              }
            },
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: 18,
              color: _navyText,
            ),
          ),
        ),
        title: Text(
          'Stock Adjustment',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: _navyText,
            fontSize: rs.sp(18),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _stockAdjustmentController.refreshAdjustments(),
            icon: const Icon(
              Icons.refresh_rounded,
              color: _navyText,
              size: 22,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // ==========================================================
      // BODY (RESPONSIVE FULL WIDTH)
      // ==========================================================
      body: SafeArea(
        child: ResponsivePage(
          maxWidth: rs.isPhone ? null : double.infinity,
          padding: EdgeInsets.zero,
          child: Obx(() {
            if (_stockAdjustmentController.isLoading.value &&
                _stockAdjustmentController.filteredAdjustments.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (_stockAdjustmentController.errorMessage.value.isNotEmpty &&
                _stockAdjustmentController.filteredAdjustments.isEmpty) {
              return Center(
                child: Text(
                  _stockAdjustmentController.errorMessage.value,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: colorsList.red,
                    fontSize: rs.sp(14),
                    fontWeight: FontWeight.normal,
                  ),
                ),
              );
            }

            final items = _stockAdjustmentController.filteredAdjustments;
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
                              'Stock Adjustments',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                color: _navyText,
                                fontSize: rs.sp(16),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: rs.s(2)),
                            Text(
                              'Track and review physical inventory adjustments and stock movements.',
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
                          '${items.length} Adjustments',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: const Color(0xFF2563EB),
                            fontSize: rs.sp(11),
                            fontWeight: FontWeight.w500,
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
                            onChanged: _stockAdjustmentController.onSearchChanged,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: _navyText,
                              fontSize: isTab ? 13 : rs.sp(13),
                              fontWeight: FontWeight.normal,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Search product, code, or notes...',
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
                          if (_stockAdjustmentController.searchQuery.value.isNotEmpty) {
                            return IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18, color: Color(0xFF94A3B8)),
                              onPressed: () => _stockAdjustmentController.closeSearch(),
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

                SizedBox(height: rs.s(14)),

                // ====================================================
                // 3. ADJUSTMENTS LIST / GRID
                // ====================================================
                Expanded(
                  child: items.isEmpty
                      ? RefreshIndicator(
                          onRefresh: _stockAdjustmentController.refreshAdjustments,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: rs.s(120)),
                              Center(
                                child: Text(
                                  _stockAdjustmentController.searchQuery.value.isNotEmpty
                                      ? 'No matching adjustments found.'
                                      : 'No stock adjustments recorded.',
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
                              onRefresh: _stockAdjustmentController.refreshAdjustments,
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
                                  return _buildAdjustmentCard(
                                    context: context,
                                    item: item,
                                    asGridTile: false,
                                  );
                                },
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _stockAdjustmentController.refreshAdjustments,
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
                                      ? (rs.isLandscape ? 2.10 : 2.57)
                                      : (rs.isLandscape ? 2.6 : 1.8),
                                ),
                                itemCount: items.length,
                                itemBuilder: (context, index) {
                                  final item = items[index];
                                  return _buildAdjustmentCard(
                                    context: context,
                                    item: item,
                                    asGridTile: true,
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
          await Get.toNamed(
            '/CreateAdjustStockScreen',
            arguments: 'Create Adjust Stock Screen',
          );

          await _stockAdjustmentController.refreshAdjustments();
        },
        backgroundColor: colorsList.colorButton,
        foregroundColor: colorsList.colorWhite,
        elevation: 4,
        icon: const Icon(
          Icons.add_rounded,
        ),
        label: Text(
          'Adjust Stock',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: rs.sp(12),
            fontWeight: FontWeight.w500,
            color: colorsList.colorWhite,
          ),
        ),
      ),
    );
  }

  // ================================================================
  // ADJUSTMENT CARD ITEM (POLISHED DESIGN)
  // ================================================================
  Widget _buildAdjustmentCard({
    required BuildContext context,
    required StockAdjustmentModel item,
    bool asGridTile = false,
  }) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    final String productName = item.articleName.isNotEmpty
        ? item.articleName
        : 'Product Item';

    final String articleCode = item.articleNumber.isNotEmpty
        ? item.articleNumber
        : '—';

    final String displayType = item.displayType;
    final bool isPositive = item.quantity >= 0;
    final String qtySign = isPositive ? '+' : '';
    final String qtyText = '$qtySign${_formatNum(item.quantity)} ${item.unitCode}';

    final String notesStr = item.notes?.isNotEmpty == true
        ? item.notes!
        : (item.reason?.isNotEmpty == true ? item.reason! : '—');

    final String dateStr = _formatDate(item.date ?? item.createdAt);

    return Container(
      margin: EdgeInsets.only(bottom: asGridTile ? 0 : rs.s(14)),
      padding: EdgeInsets.all(isTab ? 10 : rs.s(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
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
          // TOP ROW: PRODUCT NAME + CODE + TYPE BADGE
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTab ? 14 : rs.sp(15),
                        fontWeight: FontWeight.w500,
                        color: _navyText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Code: $articleCode',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTab ? 11.5 : rs.sp(12),
                        fontWeight: FontWeight.normal,
                        color: _secondaryText,
                      ),
                    ),
                  ],
                ),
              ),

              // MOVEMENT TYPE BADGE
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  displayType,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTab ? 10.5 : rs.sp(11),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: isTab ? 4 : 10),
            child: const Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),

          // MIDDLE ROW: QUANTITY & DATE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'QUANTITY',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTab ? 9.5 : rs.sp(10),
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF94A3B8),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    qtyText,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTab ? 13.5 : rs.sp(14),
                      fontWeight: FontWeight.w500,
                      color: isPositive
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFDC2626),
                    ),
                  ),
                ],
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'DATE',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTab ? 9.5 : rs.sp(10),
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF94A3B8),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTab ? 12.5 : rs.sp(12.5),
                      fontWeight: FontWeight.w500,
                      color: _navyText,
                    ),
                  ),
                ],
              ),
            ],
          ),

          if (notesStr != '—') ...[
            const SizedBox(height: 8),
            Text(
              'Notes / Reason: $notesStr',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: isTab ? 11.5 : rs.sp(12),
                fontWeight: FontWeight.normal,
                color: _secondaryText,
              ),
            ),
          ],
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
      return '${parsed.day.toString().padLeft(2, '0')} ${months[parsed.month - 1]} ${parsed.year}';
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