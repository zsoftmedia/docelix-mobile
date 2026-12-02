import 'package:docelix_mobileapp/controllers/general_ledger_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/general_ledger_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GeneralLedgerScreen extends StatelessWidget {
  const GeneralLedgerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GeneralLedgerController());
    final rs = context.rs;

    return Scaffold(
      backgroundColor: colorsList.backgroundColor,
      body: SafeArea(
        child: ResponsivePage(
          maxWidth: rs.isPhone ? null : double.infinity,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: rs.s(12)),

              // ======================================================
              // 1. TITLE & SUBTITLE SECTION WITH COUNT BADGE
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
                            'General Ledger',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: const Color(0xFF0A2342),
                              fontSize: rs.sp(16),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: rs.s(2)),
                          Text(
                            'Track, review, and organize your journal entries.',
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
                          '${controller.totalJournalEntriesCount.value > 0 ? controller.totalJournalEntriesCount.value : controller.journalEntries.length} entries',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: const Color(0xFF2563EB),
                            fontSize: rs.sp(11),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: rs.s(14)),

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
                          controller: controller.searchController,
                          onChanged: (val) {
                            controller.searchQuery.value = val;
                          },
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: const Color(0xFF0A2342),
                            fontSize: rs.sp(13),
                            fontWeight: FontWeight.normal,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search here',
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
                            onPressed: () {
                              controller.searchController.clear();
                              controller.searchQuery.value = '';
                            },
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
              // 3. JOURNAL ENTRIES LIST / GRID
              // ======================================================
              Expanded(
                child: Obx(() {
                  if (controller.isLoadingJournalEntries.value &&
                      controller.filteredJournalEntries.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (controller.filteredJournalEntries.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: controller.fetchJournalEntries,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: rs.s(120)),
                          Center(
                            child: Text(
                              controller.searchQuery.value.isNotEmpty
                                  ? 'No matching journal entries found.'
                                  : 'No journal entries available.',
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

                  final cols = rs.listColumns;
                  final entries = controller.filteredJournalEntries;

                  if (cols <= 1) {
                    return RefreshIndicator(
                      onRefresh: controller.fetchJournalEntries,
                      child: ListView.builder(
                        padding: EdgeInsets.only(
                          left: rs.pagePaddingH,
                          right: rs.pagePaddingH,
                          top: rs.s(4),
                          bottom: rs.s(96),
                        ),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: entries.length,
                        itemBuilder: (context, index) {
                          return _buildJournalEntryCard(
                            context: context,
                            entry: entries[index],
                            controller: controller,
                            asGridTile: false,
                          );
                        },
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.fetchJournalEntries,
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
                            ? (rs.isLandscape ? 2.10 : 1.95)
                            : (rs.isLandscape ? 2.6 : 1.8),
                      ),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        return _buildJournalEntryCard(
                          context: context,
                          entry: entries[index],
                          controller: controller,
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
  // JOURNAL ENTRY CARD WIDGET
  // ================================================================

  Widget _buildJournalEntryCard({
    required BuildContext context,
    required JournalEntryItem entry,
    required GeneralLedgerController controller,
    required bool asGridTile,
  }) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    final String paymentStatus = entry.paymentStatusLabel;
    Color payBg;
    Color payText;

    if (paymentStatus == 'Paid') {
      payBg = const Color(0xFFECFDF5);
      payText = const Color(0xFF059669);
    } else if (paymentStatus == 'Unpaid') {
      payBg = const Color(0xFFFEF2F2);
      payText = const Color(0xFFDC2626);
    } else if (paymentStatus == 'Settlement') {
      payBg = const Color(0xFFEFF6FF);
      payText = const Color(0xFF2563EB);
    } else {
      payBg = const Color(0xFFF1F5F9);
      payText = const Color(0xFF64748B);
    }

    final reconStatus = entry.reconciliation?.displayStatus ?? '—';
    final bool isNotReconciled = entry.reconciliation?.status == 'not_reconciled';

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
      child: Material(
        color: colorsList.colorWhite,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(isTab ? 12 : rs.s(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. TOP HEADER ROW (DATE + PAYMENT PILL + RECONCILIATION PILL)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.entryDate.isNotEmpty ? entry.entryDate : '—',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTab ? 12.5 : rs.sp(13),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                    if (paymentStatus != '—') ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: payBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          paymentStatus,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: isTab ? 10.5 : rs.sp(11),
                            fontWeight: FontWeight.w500,
                            color: payText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (reconStatus != '—') ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isNotReconciled ? const Color(0xFFFEF2F2) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isNotReconciled ? const Color(0xFFFECACA) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Text(
                          reconStatus,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: isTab ? 10.5 : rs.sp(11),
                            fontWeight: FontWeight.w500,
                            color: isNotReconciled ? const Color(0xFFDC2626) : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                Padding(
                  padding: EdgeInsets.symmetric(vertical: isTab ? 6 : 10),
                  child: const Divider(height: 1, color: Color(0xFFF1F5F9)),
                ),

                // 2. DESCRIPTION & LINES SUMMARY
                Text(
                  entry.description.isNotEmpty ? entry.description : 'Journal Entry #${entry.id}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTab ? 13.5 : rs.sp(15),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0A2342),
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  '${entry.lines.length} line${entry.lines.length == 1 ? '' : 's'} · Source: ${entry.sourceType.replaceAll('_', ' ')}',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTab ? 11.5 : rs.sp(11.5),
                    fontWeight: FontWeight.normal,
                    color: const Color(0xFF64748B),
                  ),
                ),

                if (entry.lines.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    entry.lines.map((l) => l.account?.displayLabel ?? '').where((s) => s.isNotEmpty).take(2).join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTab ? 11 : rs.sp(11),
                      fontWeight: FontWeight.normal,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                ],

                Padding(
                  padding: EdgeInsets.symmetric(vertical: isTab ? 6 : 10),
                  child: const Divider(height: 1, color: Color(0xFFF1F5F9)),
                ),

                // 3. BOTTOM AMOUNTS & ACTION ROW (DEBIT / CREDIT | ENTRY ID / RECONCILE)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DEBIT / CREDIT',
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
                          controller.formatMoney(entry.totalDebit > 0 ? entry.totalDebit : entry.totalCredit),
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: isTab ? 13.5 : rs.sp(14),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0A2342),
                          ),
                        ),
                      ],
                    ),

                    if (isNotReconciled)
                      OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF2563EB),
                          side: const BorderSide(color: Color(0xFFBFDBFE)),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Reconcile',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      Text(
                        'Entry #${entry.id}',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTab ? 11 : rs.sp(11),
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFF94A3B8),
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
}