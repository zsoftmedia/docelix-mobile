import 'package:docelix_mobileapp/controllers/accounts_payable_details_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/accounts_payable_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AccountsPayableDetailsScreen extends StatefulWidget {
  const AccountsPayableDetailsScreen({super.key});

  @override
  State<AccountsPayableDetailsScreen> createState() =>
      _AccountsPayableDetailsScreenState();
}

class _AccountsPayableDetailsScreenState
    extends State<AccountsPayableDetailsScreen> {
  final AccountsPayableDetailsController controller =
      Get.put(AccountsPayableDetailsController());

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
          final billNum = controller.bill.value?.invoiceNumber ?? '';
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Payable Bill Details',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: _navyText,
                  fontSize: rs.sp(16),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                billNum.isNotEmpty ? '#$billNum' : 'Bill Details',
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
        final bill = controller.bill.value;

        if (bill == null) {
          return const Center(
            child: Text(
              'Payable bill information not available.',
              style: TextStyle(
                fontFamily: 'Roboto',
                color: _secondaryText,
                fontSize: 15,
                fontWeight: FontWeight.normal,
              ),
            ),
          );
        }

        final String statusStr = (bill.status ?? '').toLowerCase().trim();
        Color statusColor;
        if (statusStr == 'paid') {
          statusColor = const Color(0xFF16A34A);
        } else if (statusStr == 'overdue') {
          statusColor = const Color(0xFFDC2626);
        } else if (statusStr == 'pending' || statusStr == 'unpaid') {
          statusColor = const Color(0xFF2563EB);
        } else {
          statusColor = const Color(0xFF64748B);
        }

        final String displayStatus = statusStr.isNotEmpty
            ? statusStr[0].toUpperCase() + statusStr.substring(1)
            : 'Pending';

        final String supplierName =
            bill.supplierName?.trim().isNotEmpty == true
                ? bill.supplierName!
                : 'Supplier';

        final String supplierAddress = [
          bill.supplierAddressLine1,
          bill.supplierAddressLine2,
          bill.supplierCity,
          bill.supplierPostal,
          bill.supplierCountry,
        ].where((e) => e != null && e.trim().isNotEmpty).join(', ');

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
                        // 1. HEADER SUPPLIER & BILL CARD
                        // ====================================================
                        Container(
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFBFDBFE)),
                                ),
                                child: const Icon(
                                  Icons.receipt_long_rounded,
                                  color: Color(0xFF2563EB),
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      bill.invoiceNumber ?? 'No Bill Number',
                                      style: TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: isTab ? 16 : rs.sp(16),
                                        fontWeight: FontWeight.w500,
                                        color: _navyText,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      supplierName,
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
                                  color: statusColor.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  displayStatus,
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: isTab ? 11 : rs.sp(11),
                                    color: statusColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ====================================================
                        // 2. FINANCIAL SUMMARY GRID (4 BOXES)
                        // ====================================================
                        _sectionTitle('Financial Summary', isTab),
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: _statBox(
                                'Total Amount',
                                controller.formatCurrency(
                                    bill.totalAmount, bill.currency),
                                isTab,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _statBox(
                                'Balance Remaining',
                                controller.formatCurrency(
                                    bill.remainingAmount, bill.currency),
                                isTab,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: _statBox(
                                'Net Amount',
                                controller.formatCurrency(
                                    bill.netAmount, bill.currency),
                                isTab,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _statBox(
                                'VAT Amount',
                                controller.formatCurrency(
                                    bill.vatAmount, bill.currency),
                                isTab,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // ====================================================
                        // 3. BILL INFORMATION DETAILS CARD
                        // ====================================================
                        _sectionTitle('Bill Information', isTab),
                        const SizedBox(height: 8),

                        Container(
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
                              _detailRow('Issue Date', _formatDate(bill.invoiceDate ?? bill.date), isTab),
                              _detailRow('Due Date', _formatDate(bill.dueDate), isTab),
                              _detailRow('Expense Category', bill.expenseCategory ?? '—', isTab),
                              _detailRow('Expense Account', bill.expenseAccountCode ?? '—', isTab),
                              _detailRow(
                                'VAT Rate',
                                bill.vatRatePercent != null ? '${_formatNum(bill.vatRatePercent!)}%' : '—',
                                isTab,
                              ),
                              _detailRow('VAT Review Status', bill.vatReviewStatus ?? '—', isTab),
                              _detailRow('Days Overdue', bill.daysOverdue != null ? '${bill.daysOverdue} days' : '0 days', isTab),
                              _detailRow('File Name', bill.fileName ?? '—', isTab, showBorder: supplierAddress.isNotEmpty || (bill.supplierEmail ?? '').isNotEmpty),
                              if (supplierAddress.isNotEmpty)
                                _detailRow('Supplier Address', supplierAddress, isTab, showBorder: (bill.supplierEmail ?? '').isNotEmpty),
                              if ((bill.supplierEmail ?? '').isNotEmpty)
                                _detailRow('Supplier Email', bill.supplierEmail!, isTab, showBorder: (bill.supplierPhone ?? '').isNotEmpty),
                              if ((bill.supplierPhone ?? '').isNotEmpty)
                                _detailRow('Supplier Phone', bill.supplierPhone!, isTab, showBorder: false),
                            ],
                          ),
                        ),

                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ),

              // ==========================================================
              // BOTTOM ACTIONS BAR (DELETE & PAY BILL)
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
                      child: Obx(
                        () => ElevatedButton.icon(
                          onPressed: controller.isDeleting.value
                              ? null
                              : controller.deleteBill,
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
                                : 'Delete',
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

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showMakePaymentDialog(context, bill),
                        icon: const Icon(Icons.payments_outlined, size: 18),
                        label: const Text(
                          'Pay bill',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorsList.colorButton,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: rs.isPhone ? 12 : 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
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
  // MAKE PAYMENT DIALOG
  // ================================================================

  void _showMakePaymentDialog(BuildContext context, AccountsPayableModel bill) {
    Get.dialog(
      ResponsiveDialogBody(
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER WITH CLOSE BUTTON
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Make Payment',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: _navyText,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFF64748B),
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // SUMMARY GREY CARD
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      _dialogSummaryRow('Bill', bill.invoiceNumber ?? '—'),
                      const SizedBox(height: 8),
                      _dialogSummaryRow('Supplier', bill.supplierName ?? '—'),
                      const SizedBox(height: 8),
                      _dialogSummaryRow('Due date', _formatDate(bill.dueDate)),
                      const SizedBox(height: 8),
                      _dialogSummaryRow(
                        'Amount to pay',
                        controller.formatCurrency(
                            bill.remainingAmount ?? bill.totalAmount,
                            bill.currency),
                        isBold: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // PAYMENT METHOD LABEL
                const Text(
                  'Payment method',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 13,
                    fontWeight: FontWeight.normal,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 6),

                // PAYMENT METHOD DROPDOWN
                Obx(
                  () => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF2563EB), width: 1.2),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: controller.selectedPaymentMethod.value,
                        isExpanded: true,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF2563EB)),
                        items: AccountsPayableDetailsController.paymentMethodOptions
                            .map(
                              (method) => DropdownMenuItem<String>(
                                value: method,
                                child: Text(
                                  method,
                                  style: const TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 12,
                                    fontWeight: FontWeight.normal,
                                    color: _navyText,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            controller.selectedPaymentMethod.value = val;
                          }
                        },
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ACTION BUTTONS
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 46),
                          foregroundColor: const Color(0xFF334155),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Obx(
                        () => ElevatedButton(
                          onPressed: controller.isPaying.value
                              ? null
                              : controller.confirmPayBill,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 46),
                            backgroundColor: const Color(0xFF063C70),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: controller.isPaying.value
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Confirm Payment',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dialogSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 13,
            fontWeight: FontWeight.normal,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: isBold ? 14 : 13,
              fontWeight: isBold ? FontWeight.w500 : FontWeight.normal,
              color: _navyText,
            ),
          ),
        ),
      ],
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
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _statBox(String label, String value, bool isTab) {
    return Container(
      padding: EdgeInsets.all(isTab ? 14 : 14),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 11,
              fontWeight: FontWeight.normal,
              color: _secondaryText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: _navyText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value,
    bool isTab, {
    bool showBorder = true,
  }) {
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
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 13,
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
              style: const TextStyle(
                fontFamily: 'Roboto',
                fontSize: 13,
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
      return '${parsed.day.toString().padLeft(2, '0')}.${parsed.month.toString().padLeft(2, '0')}.${parsed.year}';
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