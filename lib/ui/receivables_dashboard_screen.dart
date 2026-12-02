import 'package:docelix_mobileapp/controllers/receivables_dashboard_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/receivables_dashboard_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ReceivablesDashboardScreen extends StatelessWidget {
  ReceivablesDashboardScreen({super.key});

  final ReceivablesDashboardController dashboardController = Get.put(
    ReceivablesDashboardController(),
  );

  static const Color _navyText = Color(0xFF0A2342);
  static const Color _secondaryText = Color(0xFF64748B);
  static const Color _cardBorder = Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      // ========================================================
      // APP BAR (POLISHED DESIGN)
      // ========================================================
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
              size: 16,
              color: _navyText,
            ),
          ),
        ),
        title: Text(
          'Receivables Dashboard',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: _navyText,
            fontSize: rs.sp(16),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Obx(
            () => IconButton(
              onPressed: dashboardController.isLoading.value
                  ? null
                  : dashboardController.getReceivablesDashboard,
              icon: const Icon(Icons.refresh_rounded, color: _navyText, size: 22),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // ========================================================
      // BODY (RESPONSIVE FULL WIDTH)
      // ========================================================
      body: Obx(() {
        if (dashboardController.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          );
        }

        final data = dashboardController.receivablesDashboard.value;

        return RefreshIndicator(
          color: _navyText,
          onRefresh: dashboardController.getReceivablesDashboard,
          child: ResponsivePage(
            maxWidth: rs.isPhone ? null : double.infinity,
            padding: EdgeInsets.fromLTRB(
              rs.isPhone ? rs.pagePaddingH : 16.0,
              rs.s(8),
              rs.isPhone ? rs.pagePaddingH : 16.0,
              rs.s(32),
            ),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ==================================================
                  // DATE FILTER ROW
                  // ==================================================
                  Row(
                    children: [
                      Expanded(
                        child: Obx(
                          () => _headerDropdown(
                            context,
                            icon: Icons.calendar_today_outlined,
                            text: "From: ${dashboardController.fromDateText.value}",
                            onTap: dashboardController.selectFromDate,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Obx(
                          () => _headerDropdown(
                            context,
                            icon: Icons.calendar_today_outlined,
                            text: "To: ${dashboardController.toDateText.value}",
                            onTap: dashboardController.selectToDate,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ==================================================
                  // NO DATA / EMPTY STATE
                  // ==================================================
                  if (data == null)
                    _emptyState(context)
                  else ...[
                    // ==============================================
                    // KPI SECTION
                    // ==============================================
                    _sectionTitle('Receivables Overview'),
                    const SizedBox(height: 12),
                    _buildKpiGrid(context, data),

                    const SizedBox(height: 20),

                    // ==============================================
                    // AGING
                    // ==============================================
                    _sectionTitle('Receivables Aging'),
                    const SizedBox(height: 12),
                    _buildAging(context, data),

                    const SizedBox(height: 20),

                    // ==============================================
                    // ATTENTION INVOICES
                    // ==============================================
                    _sectionTitle('Invoices Requiring Attention'),
                    const SizedBox(height: 12),
                    _buildAttentionInvoices(context, data),

                    const SizedBox(height: 20),

                    // ==============================================
                    // COLLECTION PERFORMANCE
                    // ==============================================
                    _sectionTitle('Collection Performance'),
                    const SizedBox(height: 12),
                    _buildCollectionPerformance(context, data),

                    const SizedBox(height: 20),

                    // ==============================================
                    // COLLECTION RISK
                    // ==============================================
                    _sectionTitle('Collection Risk'),
                    const SizedBox(height: 12),
                    _buildCollectionRisk(context, data),

                    const SizedBox(height: 20),

                    // ==============================================
                    // RECONCILIATION
                    // ==============================================
                    _sectionTitle('Reconciliation'),
                    const SizedBox(height: 12),
                    _buildReconciliation(context, data),

                    const SizedBox(height: 40),
                  ],
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  // ============================================================
  // HEADER DATE DROPDOWN
  // ============================================================
  Widget _headerDropdown(
    BuildContext context, {
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: _secondaryText),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: _navyText,
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: _secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'Roboto',
        color: _navyText,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  // ============================================================
  // KPI GRID
  // ============================================================
  Widget _buildKpiGrid(BuildContext context, ReceivablesDashboardModel data) {
    final kpis = data.kpis;

    if (kpis == null) {
      return const SizedBox();
    }

    final cards = <Widget>[
      _kpiCard(
        context,
        title: 'Total Receivables',
        amount: kpis.totalReceivables.amount,
        count: kpis.totalReceivables.count,
        icon: Icons.account_balance_wallet_outlined,
      ),
      _kpiCard(
        context,
        title: 'Overdue',
        amount: kpis.overdueReceivables.amount,
        count: kpis.overdueReceivables.count,
        icon: Icons.warning_amber_rounded,
        amountColor: const Color(0xFFDC2626),
      ),
      _kpiCard(
        context,
        title: 'Not Due',
        amount: kpis.notDueReceivables.amount,
        count: kpis.notDueReceivables.count,
        icon: Icons.schedule_rounded,
      ),
      _kpiCard(
        context,
        title: 'Customers Past Due',
        amount: kpis.customersPastDue.amount,
        count: kpis.customersPastDue.count,
        icon: Icons.people_outline_rounded,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final rs = context.rs;
        final int cols = rs.isPhone ? 2 : 4;
        const double gap = 12.0;
        final double cardWidth =
            ((constraints.maxWidth - gap * (cols - 1)) / cols).floorToDouble();

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: cardWidth, child: card),
          ],
        );
      },
    );
  }

  // ============================================================
  // KPI CARD
  // ============================================================
  Widget _kpiCard(
    BuildContext context, {
    required String title,
    required double amount,
    required int count,
    required IconData icon,
    Color? amountColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: _secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(icon, size: 16, color: _navyText),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            dashboardController.formatAmount(amount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Roboto',
              color: amountColor ?? _navyText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$count invoice${count == 1 ? '' : 's'}',
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: _secondaryText,
              fontSize: 11,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // AGING
  // ============================================================
  Widget _buildAging(BuildContext context, ReceivablesDashboardModel data) {
    final aging = data.aging;

    if (aging == null) {
      return const SizedBox();
    }

    return _sectionContainer(
      child: Column(
        children: [
          _agingRow('Not Due', aging.notDue),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _agingRow('1 - 30 Days', aging.days1to30),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _agingRow('31 - 60 Days', aging.days31to60),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _agingRow('61 - 90 Days', aging.days61to90),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _agingRow('90+ Days', aging.days90Plus),
        ],
      ),
    );
  }

  Widget _agingRow(String title, AgingItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Roboto',
                color: _navyText,
                fontSize: 13,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
          Text(
            dashboardController.formatAmount(item.amount),
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: _navyText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 45,
            child: Text(
              '${item.percentage}%',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontFamily: 'Roboto',
                color: _secondaryText,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ATTENTION INVOICES
  // ============================================================
  Widget _buildAttentionInvoices(
    BuildContext context,
    ReceivablesDashboardModel data,
  ) {
    if (data.attentionInvoices.isEmpty) {
      return _emptyBox('No invoices require attention.');
    }

    return Column(
      children: data.attentionInvoices
          .map(
            (invoice) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          invoice.customer,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            color: _navyText,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        dashboardController.formatAmount(invoice.balance),
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          color: _navyText,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    invoice.invoiceNo,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      color: _secondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _statusBadge(invoice.status),
                      const Spacer(),
                      Text(
                        '${invoice.daysOverdue} days overdue',
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          color: Color(0xFFDC2626),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  // ============================================================
  // COLLECTION PERFORMANCE
  // ============================================================
  Widget _buildCollectionPerformance(
    BuildContext context,
    ReceivablesDashboardModel data,
  ) {
    final performance = data.collectionPerformance;

    if (performance == null) {
      return const SizedBox();
    }

    return _sectionContainer(
      child: Column(
        children: [
          _infoRow(
            'DSO',
            '${performance.dso.toStringAsFixed(0)} days',
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _infoRow(
            'Average Days Overdue',
            performance.avgDaysOverdue == null
                ? 'N/A'
                : '${performance.avgDaysOverdue!.toStringAsFixed(0)} days',
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _infoRow(
            'Overdue Share',
            '${performance.overdueShare.toStringAsFixed(1)}%',
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _infoRow(
            'Period Sales',
            dashboardController.formatAmount(performance.periodSales),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // COLLECTION RISK
  // ============================================================
  Widget _buildCollectionRisk(
    BuildContext context,
    ReceivablesDashboardModel data,
  ) {
    final risk = data.collectionRisk;

    if (risk == null) {
      return const SizedBox();
    }

    return _sectionContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.shield_outlined,
                size: 20,
                color: _navyText,
              ),
              const SizedBox(width: 8),
              const Text(
                'Risk Level',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: _secondaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              _riskBadge(risk.level),
            ],
          ),

          const SizedBox(height: 14),

          ...risk.reasons.map(
            (reason) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    reason.tone == 'positive'
                        ? Icons.check_circle_outline
                        : Icons.info_outline,
                    size: 16,
                    color: reason.tone == 'positive'
                        ? const Color(0xFF059669)
                        : const Color(0xFFD97706),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      reason.text,
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        color: _navyText,
                        fontSize: 12.5,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // RECONCILIATION
  // ============================================================
  Widget _buildReconciliation(
    BuildContext context,
    ReceivablesDashboardModel data,
  ) {
    final reconciliation = data.reconciliation;

    if (reconciliation == null) {
      return const SizedBox();
    }

    return _sectionContainer(
      child: Column(
        children: [
          _infoRow(
            'Subledger',
            dashboardController.formatAmount(reconciliation.subledger),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _infoRow(
            'GL 1100',
            dashboardController.formatAmount(reconciliation.gl1100),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _infoRow(
            'Difference',
            dashboardController.formatAmount(reconciliation.difference),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          _infoRow('As Of', reconciliation.asOf),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION CONTAINER
  // ============================================================
  Widget _sectionContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
      child: child,
    );
  }

  // ============================================================
  // INFO ROW
  // ============================================================
  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: _secondaryText,
              fontSize: 13,
              fontWeight: FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: _navyText,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STATUS BADGE
  // ============================================================
  Widget _statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Text(
        status,
        style: const TextStyle(
          fontFamily: 'Roboto',
          color: Color(0xFF2563EB),
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // ============================================================
  // RISK BADGE
  // ============================================================
  Widget _riskBadge(String level) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Text(
        level.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: Color(0xFF059669),
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY BOX
  // ============================================================
  Widget _emptyBox(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: _secondaryText,
            fontSize: 13,
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================
  Widget _emptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 50),
      child: const Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 50,
            color: Color(0xFF94A3B8),
          ),
          SizedBox(height: 12),
          Text(
            'No receivables data available.',
            style: TextStyle(
              fontFamily: 'Roboto',
              color: _secondaryText,
              fontSize: 14,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}