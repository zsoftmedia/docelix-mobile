import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/controllers/asset_details_controller.dart';
import 'package:docelix_mobileapp/controllers/general_ledger_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/asset_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class AssetDetailsScreen extends StatefulWidget {
  const AssetDetailsScreen({super.key});

  @override
  State<AssetDetailsScreen> createState() => _AssetDetailsScreenState();
}

class _AssetDetailsScreenState extends State<AssetDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final AssetDetailsController controller;
  late final TabController tabController;

  static const Color _navyText = Color(0xFF0A2342);
  static const Color _secondaryText = Color(0xFF64748B);

  static const _tabs = [
    'Overview',
    'Accounting',
    'Depreciation',
    'Journals',
    'Documents',
    'History',
  ];

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    final initial = arg is AssetModel
        ? arg
        : const AssetModel(
            id: 0,
            companyId: 0,
            name: 'Asset',
            status: 'Active',
            purchasePrice: 0,
            currentBookValue: 0,
          );

    controller = Get.put(
      AssetDetailsController(initialAsset: initial),
      tag: 'asset_${initial.id}',
    );
    tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    Get.delete<AssetDetailsController>(
      tag: 'asset_${controller.asset.value.id}',
    );
    super.dispose();
  }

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
        title: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                controller.asset.value.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: _navyText,
                  fontSize: rs.sp(17),
                  fontWeight: FontWeight.w600,
                ),
              ),
              if ((controller.asset.value.assetNumber ?? '').isNotEmpty)
                Text(
                  controller.asset.value.assetNumber!,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: _secondaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                  ),
                ),
            ],
          ),
        ),
      ),

      // ==========================================================
      // BODY (RESPONSIVE FULL WIDTH)
      // ==========================================================
      body: ResponsivePage(
        maxWidth: rs.isPhone ? null : double.infinity,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: const Color(0xFFF8FAFC),
              padding: EdgeInsets.fromLTRB(
                rs.pagePaddingH,
                rs.s(8),
                rs.pagePaddingH,
                rs.s(12),
              ),
              child: _SummaryCard(controller: controller),
            ),
            Container(
              color: Colors.white,
              child: TabBar(
                controller: tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: EdgeInsets.symmetric(horizontal: rs.s(8)),
                labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                labelColor: colorsList.colorButton,
                unselectedLabelColor: const Color(0xFF64748B),
                indicatorColor: colorsList.colorButton,
                indicatorWeight: 2.5,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: const Color(0xFFE2E8F0),
                labelStyle: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
                tabs: _tabs.map((t) => Tab(height: 40, text: t)).toList(),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: [
                  _OverviewTab(controller: controller),
                  _AccountingTab(controller: controller),
                  _DepreciationTab(controller: controller),
                  _JournalEntriesTab(controller: controller),
                  _DocumentsTab(controller: controller),
                  _HistoryTab(controller: controller),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.controller});

  final AssetDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    return Obx(() {
      final asset = controller.asset.value;
      final statusColor = _statusColor(asset.status);

      return Container(
        padding: EdgeInsets.all(isTab ? 16 : rs.s(16)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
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
            Row(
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
                    Icons.inventory_2_outlined,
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
                        asset.categoryName,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: const Color(0xFF0A2342),
                          fontSize: isTab ? 15 : rs.sp(16),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          asset.status,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: statusColor,
                            fontSize: isTab ? 10.5 : rs.sp(11),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _MetricCell(
                      label: 'Purchase Price',
                      value: controller.formatMoney(asset.purchasePrice),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 32,
                    color: const Color(0xFFE2E8F0),
                  ),
                  Expanded(
                    child: _MetricCell(
                      label: 'Book Value',
                      value: controller.formatMoney(asset.currentBookValue),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 32,
                    color: const Color(0xFFE2E8F0),
                  ),
                  Expanded(
                    child: _MetricCell(
                      label: 'Purchase Date',
                      value: controller.formatDate(asset.purchaseDate).isEmpty
                          ? '—'
                          : controller.formatDate(asset.purchaseDate),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: Color(0xFF64748B),
            fontSize: 11,
            fontWeight: FontWeight.normal,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: Color(0xFF0A2342),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.controller});

  final AssetDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Obx(() {
      final asset = controller.asset.value;
      final fields = <_DetailItem>[
        _DetailItem('Supplier', asset.supplierName),
        _DetailItem('Serial Number', asset.serialNumber),
        _DetailItem('Location', asset.location),
        _DetailItem('Ownership Type', asset.ownershipType),
        _DetailItem('Invoice Reference', asset.invoiceReference),
        _DetailItem(
          'Warranty Until',
          asset.warrantyUntil == null || asset.warrantyUntil!.trim().isEmpty
              ? null
              : controller.formatDate(asset.warrantyUntil),
        ),
        _DetailItem('Notes', asset.notes),
      ].where((item) => item.hasValue).toList();

      return ListView(
        padding: EdgeInsets.all(rs.pagePaddingH),
        children: [
          if (fields.isEmpty)
            const _EmptyDetailsCard(message: 'No overview details available.')
          else
            _DetailsPanel(
              children: [
                for (var i = 0; i < fields.length; i += 2)
                  _DetailRowPair(
                    left: fields[i],
                    right: i + 1 < fields.length ? fields[i + 1] : null,
                  ),
              ],
            ),
        ],
      );
    });
  }
}

class _AccountingTab extends StatelessWidget {
  const _AccountingTab({required this.controller});

  final AssetDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Obx(() {
      final asset = controller.asset.value;
      final ledger = controller.ledgerAccount;
      final depExpense = controller.depreciationExpenseAccount;
      final rate = asset.annualDepreciationRate;
      final startDate = controller.formatDate(asset.depreciationStartDate);
      final purchaseDate = controller.formatDate(asset.purchaseDate);

      final fullWidth = <_DetailItem>[
        _DetailItem('Ledger Account', ledger?.displayLabel),
        _DetailItem('Depreciation Expense Account', depExpense?.displayLabel),
      ].where((item) => item.hasValue).toList();

      final paired = <_DetailItem>[
        _DetailItem('Depreciation Method', asset.depreciationMethod),
        _DetailItem(
          'Depreciation Start',
          startDate.isNotEmpty
              ? startDate
              : (purchaseDate.isEmpty ? null : purchaseDate),
        ),
        _DetailItem(
          'Useful Life',
          asset.usefulLifeYears == null
              ? null
              : '${asset.usefulLifeYears} years',
        ),
        _DetailItem(
          'Annual Rate',
          rate == null ? null : '${rate.toStringAsFixed(2)}%',
        ),
        _DetailItem('Cost Center', asset.costCenter),
      ].where((item) => item.hasValue).toList();

      return ListView(
        padding: EdgeInsets.all(rs.pagePaddingH),
        children: [
          if (fullWidth.isEmpty && paired.isEmpty)
            const _EmptyDetailsCard(message: 'No accounting details available.')
          else
            _DetailsPanel(
              children: [
                ...fullWidth.map(
                  (item) => _DetailTile(item: item, fullWidth: true),
                ),
                for (var i = 0; i < paired.length; i += 2)
                  _DetailRowPair(
                    left: paired[i],
                    right: i + 1 < paired.length ? paired[i + 1] : null,
                  ),
              ],
            ),
        ],
      );
    });
  }
}

class _DepreciationTab extends StatelessWidget {
  const _DepreciationTab({required this.controller});

  final AssetDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Obx(() {
      final rows = controller.asset.value.depreciationSchedule;
      final total = rows.fold<double>(0, (sum, row) => sum + row.depreciation);

      return ListView(
        padding: EdgeInsets.all(rs.pagePaddingH),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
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
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Text(
                          'YEAR',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF94A3B8),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          'DEPRECIATION',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF94A3B8),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          'ENDING BOOK VALUE',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF94A3B8),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                if (rows.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No depreciation schedule available.',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: Color(0xFF64748B),
                        fontSize: 13,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  )
                else
                  ...rows.map((row) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Row(
                              children: [
                                Text(
                                  '${row.year}',
                                  style: const TextStyle(
                                    fontFamily: 'Roboto',
                                    color: Color(0xFF0A2342),
                                    fontSize: 13,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                                if (row.isCurrent) ...[
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'Current',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Roboto',
                                          color: Color(0xFF2563EB),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Text(
                              '-${controller.formatMoney(row.depreciation)}',
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontFamily: 'Roboto',
                                color: Color(0xFF0A2342),
                                fontSize: 13,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Text(
                              controller.formatMoney(row.endingBookValue),
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontFamily: 'Roboto',
                                color: Color(0xFF0A2342),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                if (rows.isNotEmpty) ...[
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        const Expanded(
                          flex: 4,
                          child: Text(
                            'Total',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: Color(0xFF0A2342),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 4,
                          child: Text(
                            '-${controller.formatMoney(total)}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              color: Color(0xFF0A2342),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Expanded(flex: 4, child: SizedBox()),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _JournalEntriesTab extends StatelessWidget {
  const _JournalEntriesTab({required this.controller});

  final AssetDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Obx(() {
      if (controller.isLoadingJournal.value &&
          controller.journalEntries.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.journalEntries.isEmpty) {
        return const Center(
          child: Text(
            'No journal entries for this asset.',
            style: TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFF64748B),
              fontSize: 14,
              fontWeight: FontWeight.normal,
            ),
          ),
        );
      }

      return ListView.separated(
        padding: EdgeInsets.all(rs.pagePaddingH),
        itemCount: controller.journalEntries.length,
        separatorBuilder: (_, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final entry = controller.journalEntries[index];
          return _JournalEntryCard(
            entry: entry,
            money: controller.formatMoney,
            date: controller.formatDate(entry.entryDate),
            onOpenLedger: () {
              if (Get.isRegistered<GeneralLedgerController>()) {
                Get.delete<GeneralLedgerController>(force: true);
              }
              Get.toNamed(
                '/GeneralLedgerScreen',
                arguments: {
                  'journalEntryId': entry.id,
                },
              );
            },
          );
        },
      );
    });
  }
}

class _JournalEntryCard extends StatelessWidget {
  const _JournalEntryCard({
    required this.entry,
    required this.money,
    required this.date,
    required this.onOpenLedger,
  });

  final AssetJournalEntry entry;
  final String Function(num value) money;
  final String date;
  final VoidCallback onOpenLedger;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            entry.sourceTypeLabel,
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              color: Color(0xFF64748B),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          entry.status,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            color: Color(0xFF16A34A),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entry.description,
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        color: Color(0xFF0A2342),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (date.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        date,
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          color: Color(0xFF64748B),
                          fontSize: 11,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    money(entry.totalAmount),
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFF0A2342),
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: onOpenLedger,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Icon(
                        Icons.open_in_new_rounded,
                        size: 16,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (entry.lines.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 8),
            ...entry.lines.map((line) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        line.accountLabel,
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          color: Color(0xFF0A2342),
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      child: Text(
                        line.debit > 0 ? money(line.debit) : '',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          color: Color(0xFF0A2342),
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 80,
                      child: Text(
                        line.credit > 0 ? money(line.credit) : '',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          color: Color(0xFF0A2342),
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _DocumentsTab extends StatelessWidget {
  const _DocumentsTab({required this.controller});

  final AssetDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Obx(() {
      return ListView(
        padding: EdgeInsets.all(rs.pagePaddingH),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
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
                const Text(
                  'Document type',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: Color(0xFF64748B),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                isExpanded: true,
                                value: controller.selectedDocumentType.value,
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  color: Color(0xFF0A2342),
                                  fontSize: 13,
                                  fontWeight: FontWeight.normal,
                                ),
                                items: AssetDetailsController.documentTypes
                                    .map(
                                      (type) => DropdownMenuItem(
                                        value: type,
                                        child: Text(
                                          type,
                                          style: const TextStyle(
                                            fontFamily: 'Roboto',
                                            color: Color(0xFF0A2342),
                                            fontSize: 13,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    controller.selectedDocumentType.value =
                                        value;
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Images, PDF, or any other file.',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: Color(0xFF94A3B8),
                              fontSize: 11,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: controller.isUploading.value
                          ? null
                          : controller.uploadDocument,
                      icon: controller.isUploading.value
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.cloud_upload_outlined,
                              size: 18,
                            ),
                      label: const Text(
                        'Upload',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorsList.colorButton,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (controller.isLoadingDocuments.value &&
              controller.documents.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (controller.documents.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.folder_outlined,
                    color: Color(0xFF94A3B8),
                    size: 40,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No documents attached.',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFF64748B),
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
            )
          else
            ...controller.documents.map((doc) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _DocumentCard(
                  document: doc,
                  date: controller.formatDate(doc.createdAt),
                  onPreview: () => _openPreview(context, doc),
                  onDelete: () => _confirmDelete(context, doc),
                ),
              );
            }),
        ],
      );
    });
  }

  void _openPreview(BuildContext context, AssetDocument document) {
    final url = document.previewUrl;
    if (url == null || url.isEmpty) {
      AppSnackbar.error(
          title: 'Unavailable',
          message: 'No preview URL for this document.');
      return;
    }

    Get.to(
      () => Scaffold(
        backgroundColor: colorsList.backgroundColor,
        appBar: AppBar(
          backgroundColor: const Color(0xFFF8FAFC),
          title: Text(
            document.documentType,
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFF0A2342),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        body: document.isPdf
            ? SfPdfViewer.network(url)
            : document.isImage
            ? InteractiveViewer(
                child: Center(
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Text(
                        'Unable to load preview.',
                        style: TextStyle(
                            fontFamily: 'Roboto',
                            color: Color(0xFF64748B)),
                      ),
                    ),
                  ),
                ),
              )
            : const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.insert_drive_file_outlined,
                        size: 48,
                        color: Color(0xFF94A3B8),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Preview is not available for this file type.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: Color(0xFF64748B),
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AssetDocument document,
  ) async {
    final confirmed = await Get.dialog<bool>(
      ResponsiveDialogBody(
        child: AlertDialog(
          title: const Text('Delete document?'),
          content: Text('Remove "${document.documentType}" from this asset?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              child: Text(
                'Delete',
                style: TextStyle(color: colorsList.red),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await controller.deleteDocument(document);
    }
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.document,
    required this.date,
    required this.onPreview,
    required this.onDelete,
  });

  final AssetDocument document;
  final String date;
  final VoidCallback onPreview;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              document.isPdf
                  ? Icons.picture_as_pdf_outlined
                  : document.isImage
                  ? Icons.image_outlined
                  : Icons.insert_drive_file_outlined,
              color: const Color(0xFF2563EB),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.documentType,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: Color(0xFF0A2342),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (date.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    date,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFF64748B),
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onPreview,
            icon: const Icon(
              Icons.visibility_outlined,
              color: Color(0xFF64748B),
              size: 20,
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFF64748B),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({required this.controller});

  final AssetDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Obx(() {
      if (controller.isLoadingHistory.value && controller.history.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.history.isEmpty) {
        return const Center(
          child: Text(
            'No history yet.',
            style: TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFF64748B),
              fontSize: 14,
              fontWeight: FontWeight.normal,
            ),
          ),
        );
      }

      return ListView(
        padding: EdgeInsets.all(rs.pagePaddingH),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: controller.history.map((entry) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF2563EB),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          entry.title,
                          style: const TextStyle(
                            fontFamily: 'Roboto',
                            color: Color(0xFF0A2342),
                            fontSize: 13,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                      Text(
                        controller.formatDateTime(entry.changedAt),
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          color: Color(0xFF64748B),
                          fontSize: 11,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    });
  }
}

class _DetailItem {
  const _DetailItem(this.label, this.rawValue);

  final String label;
  final String? rawValue;

  bool get hasValue {
    final value = rawValue?.trim();
    return value != null && value.isNotEmpty && value != '—';
  }

  String get value => rawValue!.trim();
}

class _EmptyDetailsCard extends StatelessWidget {
  const _EmptyDetailsCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: 'Roboto',
          color: Color(0xFF64748B),
          fontSize: 13,
          fontWeight: FontWeight.normal,
        ),
      ),
    );
  }
}

class _DetailsPanel extends StatelessWidget {
  const _DetailsPanel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(children: children),
    );
  }
}

class _DetailRowPair extends StatelessWidget {
  const _DetailRowPair({required this.left, this.right});

  final _DetailItem left;
  final _DetailItem? right;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFF1F5F9),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _DetailTile(item: left)),
          const SizedBox(width: 16),
          Expanded(
            child: right == null
                ? const SizedBox.shrink()
                : _DetailTile(item: right!),
          ),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.item, this.fullWidth = false});

  final _DetailItem item;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: fullWidth
          ? const EdgeInsets.symmetric(vertical: 12)
          : EdgeInsets.zero,
      decoration: fullWidth
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Color(0xFFF1F5F9),
                ),
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.label.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFF94A3B8),
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.value,
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFF0A2342),
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

Color _statusColor(String status) {
  switch (status.toLowerCase().replaceAll(' ', '_')) {
    case 'active':
      return const Color(0xFF12B886);
    case 'under_repair':
      return const Color(0xFFF59E0B);
    case 'sold':
      return const Color(0xFF2563EB);
    case 'scrapped':
    case 'archived':
      return const Color(0xFF64748B);
    default:
      return colorsList.colorButton;
  }
}