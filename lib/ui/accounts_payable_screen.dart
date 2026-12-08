import 'package:docelix_mobileapp/controllers/accounts_payable_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/accounts_payable_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AccountsPayableScreen extends StatefulWidget {
  const AccountsPayableScreen({super.key});

  @override
  State<AccountsPayableScreen> createState() => _AccountsPayableScreenState();
}

class _AccountsPayableScreenState extends State<AccountsPayableScreen> {
  final AccountsPayableController billsController = Get.put(
    AccountsPayableController(),
  );

  static const Color _navyText = Color(0xFF0A2342);

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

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
            onPressed: Get.back,
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: 18,
              color: _navyText,
            ),
          ),
        ),
        title: Text(
          'Accounts Payable',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: _navyText,
            fontSize: rs.sp(18),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => billsController.refreshPayableBills(),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                            'Payable Bills',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: _navyText,
                              fontSize: rs.sp(18),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: rs.s(2)),
                          Text(
                            'Track, review, and manage your supplier bills and payables.',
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
                          '${billsController.totalPayableBills.value} Bills',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: const Color(0xFF2563EB),
                            fontSize: rs.sp(11),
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
              // 2. SEARCH BAR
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
                          onChanged: billsController.searchPayableBills,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: _navyText,
                            fontSize: rs.sp(13),
                            fontWeight: FontWeight.normal,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search payable bills...',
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
                        if (billsController.searchQuery.value.isNotEmpty) {
                          return IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18, color: Color(0xFF94A3B8)),
                            onPressed: () => billsController.closeSearch(),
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

              // ======================================================
              // 3. PAYABLE BILLS LIST / GRID
              // ======================================================
              Expanded(
                child: Obx(() {
                  if (billsController.isLoading.value &&
                      billsController.payableBills.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (billsController.filteredPayableBills.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: billsController.refreshPayableBills,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: rs.s(120)),
                          Center(
                            child: Text(
                              billsController.searchQuery.value.trim().isNotEmpty
                                  ? 'No matching payable bills found.'
                                  : 'No payable bills available.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                color: colorsList.textHintColor,
                                fontSize: rs.sp(15),
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final bills = billsController.filteredPayableBills;
                  final int cols = rs.listColumns;

                  if (cols <= 1) {
                    return RefreshIndicator(
                      onRefresh: billsController.refreshPayableBills,
                      child: ListView.builder(
                        padding: EdgeInsets.only(
                          left: rs.pagePaddingH,
                          right: rs.pagePaddingH,
                          top: rs.s(4),
                          bottom: rs.s(96),
                        ),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: bills.length,
                        itemBuilder: (context, index) {
                          return _billTile(
                            context: context,
                            bill: bills[index],
                            asGridTile: false,
                          );
                        },
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: billsController.refreshPayableBills,
                    child: GridView.builder(
                      padding: EdgeInsets.only(
                        left: rs.pagePaddingH,
                        right: rs.pagePaddingH,
                        top: rs.s(4),
                        bottom: rs.s(96),
                      ),
                      physics: const AlwaysScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: rs.s(12),
                        mainAxisSpacing: rs.s(12),
                        childAspectRatio: rs.isTablet
                            ? (rs.isLandscape ? 1.70 : 2.10)
                            : (rs.isLandscape ? 2.6 : 1.8),
                      ),
                      itemCount: bills.length,
                      itemBuilder: (context, index) {
                        return _billTile(
                          context: context,
                          bill: bills[index],
                          asGridTile: true,
                        );
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================================================================
  // BILL TILE
  // ================================================================
  Widget _billTile({
    required BuildContext context,
    required AccountsPayableModel bill,
    required bool asGridTile,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        final result = await Get.toNamed(
          '/AccountsPayableDetailsScreen',
          arguments: bill,
        );
        if (result == true) {
          billsController.refreshPayableBills();
        }
      },
      child: _billCard(
        context: context,
        bill: bill,
        asGridTile: asGridTile,
      ),
    );
  }

  // ================================================================
  // BILL CARD WIDGET
  // ================================================================
  Widget _billCard({
    required BuildContext context,
    required AccountsPayableModel bill,
    bool asGridTile = false,
  }) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    final String status = bill.status?.trim().toLowerCase() ?? '';

    Color pillBg;
    Color pillBorder;
    Color pillText;

    if (status == 'paid') {
      pillBg = const Color(0xFFECFDF5);
      pillBorder = const Color(0xFFA7F3D0);
      pillText = const Color(0xFF059669);
    } else if (status == 'pending' || status == 'unpaid' || status == 'posted') {
      pillBg = const Color(0xFFEFF6FF);
      pillBorder = const Color(0xFFBFDBFE);
      pillText = const Color(0xFF2563EB);
    } else if (status == 'overdue') {
      pillBg = const Color(0xFFFEF2F2);
      pillBorder = const Color(0xFFFECACA);
      pillText = const Color(0xFFDC2626);
    } else {
      pillBg = const Color(0xFFF1F5F9);
      pillBorder = const Color(0xFFE2E8F0);
      pillText = const Color(0xFF64748B);
    }

    final String displayStatus = status.isNotEmpty
        ? status[0].toUpperCase() + status.substring(1)
        : 'Draft';

    final String billNumber = bill.invoiceNumber?.trim().isNotEmpty == true
        ? bill.invoiceNumber!
        : 'BILL-#${bill.id}';

    final String supplier = bill.supplierName?.trim().isNotEmpty == true
        ? bill.supplierName!
        : '—';

    final String issueDate = _formatDate(bill.invoiceDate);
    final String dueDate = _formatDate(bill.dueDate, includeOverdueDays: true, daysOverdue: bill.daysOverdue);

    final bool isOverdue = (bill.daysOverdue ?? 0) > 0 || status == 'overdue';

    final String formattedTotal = billsController.formatCurrency(
      bill.totalAmount,
      bill.currency,
    );

    final String formattedBalance = billsController.formatCurrency(
      bill.remainingAmount,
      bill.currency,
    );

    return Container(
      margin: EdgeInsets.only(bottom: asGridTile ? 0 : rs.s(14)),
      padding: EdgeInsets.all(isTab ? 10 : rs.s(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorsList.borderColor),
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
          // TOP ROW: BILL NUMBER + STATUS BADGE
          Row(
            children: [
              Expanded(
                child: Text(
                  billNumber,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: _navyText,
                    fontSize: isTab ? 14 : rs.sp(16),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isTab ? 8 : rs.s(10),
                  vertical: isTab ? 2 : rs.s(4),
                ),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: pillBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: pillText,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: isTab ? 3 : rs.s(5)),
                    Text(
                      displayStatus,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: pillText,
                        fontSize: isTab ? 10.5 : rs.sp(11),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: isTab ? 4 : 12),
            child: const Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),

          // DETAILS ROW: SUPPLIER, ISSUE DATE, DUE DATE
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _statField('SUPPLIER', supplier, isTab: isTab),
                    SizedBox(height: isTab ? 4 : rs.s(10)),
                    _statField('ISSUE DATE', issueDate, isTab: isTab),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _statField('DUE DATE', dueDate, isTab: isTab, valueColor: isOverdue ? const Color(0xFFDC2626) : null),
                  ],
                ),
              ),
            ],
          ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: isTab ? 4 : 12),
            child: const Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),

          // BOTTOM ROW: BALANCE & TOTAL
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BALANCE',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTab ? 10 : rs.sp(10),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF94A3B8),
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: isTab ? 2 : rs.s(2)),
                  Text(
                    formattedBalance,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTab ? 12 : rs.sp(13),
                      fontWeight: FontWeight.w600,
                      color: _navyText,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'TOTAL',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTab ? 10 : rs.sp(10),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF94A3B8),
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: isTab ? 2 : rs.s(2)),
                  Text(
                    formattedTotal,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTab ? 15 : rs.sp(16),
                      fontWeight: FontWeight.w600,
                      color: _navyText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statField(String label, String value, {bool isTab = false, Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: isTab ? 9.5 : 10,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor ?? _navyText,
          ),
        ),
      ],
    );
  }

  String _formatDate(String? dateStr, {bool includeOverdueDays = false, int? daysOverdue}) {
    if (dateStr == null || dateStr.trim().isEmpty) return '—';
    try {
      final DateTime parsed = DateTime.parse(dateStr).toLocal();
      final String formatted =
          '${parsed.day.toString().padLeft(2, '0')}.'
          '${parsed.month.toString().padLeft(2, '0')}.'
          '${parsed.year}';

      if (includeOverdueDays && (daysOverdue ?? 0) > 0) {
        return '$formatted (${daysOverdue}d)';
      }
      return formatted;
    } catch (_) {
      return dateStr;
    }
  }
}