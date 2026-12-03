import 'package:docelix_mobileapp/controllers/AccountsReceivableController.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/accounts_receivable_model.dart';
import 'package:docelix_mobileapp/models/invoices_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:docelix_mobileapp/utils/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AccountsReceivableScreen extends StatefulWidget {
  const AccountsReceivableScreen({super.key});

  @override
  State<AccountsReceivableScreen> createState() =>
      _AccountsReceivableScreenState();
}

class _AccountsReceivableScreenState extends State<AccountsReceivableScreen> {
  final AccountsReceivableController invoicesController = Get.put(
    AccountsReceivableController(),
  );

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
          'Accounts Receivable',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: const Color(0xFF0A2342),
            fontSize: rs.sp(18),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => invoicesController.refreshReceivableInvoices(),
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
                            'Receivable Invoices',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: const Color(0xFF0A2342),
                              fontSize: rs.sp(16),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: rs.s(2)),
                          Text(
                            'Track, review, and collect outstanding receivable invoices.',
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
                          '${invoicesController.totalReceivableInvoices.value} Invoices',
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
                          onChanged: invoicesController.searchReceivableInvoices,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: const Color(0xFF0A2342),
                            fontSize: rs.sp(12),
                            fontWeight: FontWeight.normal,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search receivable invoices...',
                            hintStyle: TextStyle(
                              fontFamily: 'Roboto',
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      Obx(() {
                        if (invoicesController.searchQuery.value.isNotEmpty) {
                          return IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18, color: Color(0xFF94A3B8)),
                            onPressed: () => invoicesController.closeSearch(),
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
              // 3. RECEIVABLE INVOICES LIST / GRID
              // ======================================================
              Expanded(
                child: Obx(() {
                  if (invoicesController.isLoading.value &&
                      invoicesController.receivableInvoices.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (invoicesController.filteredReceivableInvoices.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: invoicesController.refreshReceivableInvoices,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: rs.s(120)),
                          Center(
                            child: Text(
                              invoicesController.searchQuery.value.trim().isNotEmpty
                                  ? 'No matching receivable invoices found.'
                                  : 'No receivable invoices available.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                color: colorsList.textHintColor,
                                fontSize: rs.sp(12),
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final invoices = invoicesController.filteredReceivableInvoices;
                  final int cols = rs.listColumns;

                  if (cols <= 1) {
                    return RefreshIndicator(
                      onRefresh: invoicesController.refreshReceivableInvoices,
                      child: ListView.builder(
                        padding: EdgeInsets.only(
                          left: rs.pagePaddingH,
                          right: rs.pagePaddingH,
                          top: rs.s(4),
                          bottom: rs.s(96),
                        ),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: invoices.length,
                        itemBuilder: (context, index) {
                          return _invoiceTile(
                            context: context,
                            invoice: invoices[index],
                            asGridTile: false,
                          );
                        },
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: invoicesController.refreshReceivableInvoices,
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
                      itemCount: invoices.length,
                      itemBuilder: (context, index) {
                        return _invoiceTile(
                          context: context,
                          invoice: invoices[index],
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
  // RECEIVABLE INVOICE TILE
  // ================================================================
  Widget _invoiceTile({
    required BuildContext context,
    required AccountsReceivableModel invoice,
    required bool asGridTile,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        final invoicesModel = InvoicesModel(
          id: invoice.id ?? 0,
          companyId: int.tryParse(SessionManager.accessCompanyid?.toString() ?? '0') ?? 0,
          clientId: 0,
          userId: '',
          invoiceNumber: invoice.invoiceNumber ?? '',
          issueDate: invoice.issueDate ?? '',
          dueDate: invoice.dueDate,
          createdAt: invoice.issueDate ?? '',
          notesPre: '',
          notesPost: '',
          status: invoice.status ?? '',
          layoutOrder: const [],
          currencyCode: invoice.currencyCode ?? 'EUR',
          paidAmount: invoice.paidAmount ?? 0.0,
          grossAmount: invoice.totalAmount ?? 0.0,
          remainingAmount: invoice.remainingAmount,
          reminderCount: 0,
          vatReviewStatus: '',
          recurringInvoices: const [],
        );

        final result = await Get.toNamed(
          '/InvoicesDetailsScreen',
          arguments: invoicesModel,
        );

        if (result == true) {
          await invoicesController.refreshReceivableInvoices();
        }
      },
      child: _invoiceCard(
        context: context,
        invoice: invoice,
        asGridTile: asGridTile,
      ),
    );
  }

  // ================================================================
  // RECEIVABLE INVOICE CARD WIDGET
  // ================================================================
  Widget _invoiceCard({
    required BuildContext context,
    required AccountsReceivableModel invoice,
    bool asGridTile = false,
  }) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    final String status = invoice.status?.trim().toLowerCase() ?? '';

    Color pillBg;
    Color pillBorder;
    Color pillText;

    if (status == 'paid') {
      pillBg = const Color(0xFFECFDF5);
      pillBorder = const Color(0xFFA7F3D0);
      pillText = const Color(0xFF059669);
    } else if (status == 'pending' || status == 'unpaid' || status == 'sent') {
      pillBg = const Color(0xFFFFFBEB);
      pillBorder = const Color(0xFFFDE68A);
      pillText = const Color(0xFFD97706);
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

    final String invoiceNumber = invoice.invoiceNumber?.trim().isNotEmpty == true
        ? invoice.invoiceNumber!
        : 'INV-#${invoice.id}';

    final String customer = invoice.clientName?.trim().isNotEmpty == true
        ? invoice.clientName!
        : '—';

    final String issueDate = _formatDate(invoice.issueDate);
    final String dueDate = _formatDate(invoice.dueDate);

    final String formattedTotal = invoicesController.formatCurrency(
      invoice.totalAmount,
      invoice.currencyCode,
    );

    final String formattedBalance = invoicesController.formatCurrency(
      invoice.remainingAmount,
      invoice.currencyCode,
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
          // TOP ROW: INVOICE NUMBER + STATUS BADGE
          Row(
            children: [
              Expanded(
                child: Text(
                  invoiceNumber,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: const Color(0xFF0A2342),
                    fontSize: isTab ? 14 : rs.sp(16),
                    fontWeight: FontWeight.w500,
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
                        fontWeight: FontWeight.w500,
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

          // DETAILS ROW: CLIENT, ISSUE DATE, DUE DATE
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _statField('CLIENT', customer, isTab: isTab),
                    SizedBox(height: isTab ? 4 : rs.s(10)),
                    _statField('ISSUE DATE', issueDate, isTab: isTab),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _statField('DUE DATE', dueDate, isTab: isTab),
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
                      fontWeight: FontWeight.w500,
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
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF0A2342),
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
                      fontWeight: FontWeight.w500,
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
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF0A2342),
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

  Widget _statField(String label, String value, {bool isTab = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: isTab ? 9.5 : 10,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF0A2342),
          ),
        ),
      ],
    );
  }

  String _formatDate(String? date) {
    if (date == null || date.trim().isEmpty) return '—';
    try {
      final List<String> parts = date.split('-');
      if (parts.length == 3) {
        return '${parts[2]}.${parts[1]}.${parts[0]}';
      }
      return date;
    } catch (_) {
      return date;
    }
  }
}