import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/controllers/create_asset_controller.dart';
import 'package:docelix_mobileapp/controllers/fixed_assets_controller.dart';
import 'package:docelix_mobileapp/models/asset_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FixedAssetsScreen extends StatelessWidget {
  const FixedAssetsScreen({super.key});

  static const Color _navyText = Color(0xFF0A2342);

  Future<void> _openCreateAsset(FixedAssetsController controller) async {
    final created = await Get.toNamed('/CreateAssetScreen');

    await Future<void>.delayed(const Duration(milliseconds: 400));

    if (Get.isRegistered<CreateAssetController>()) {
      Get.delete<CreateAssetController>(force: true);
    }

    if (created != true) return;

    await controller.refreshAssets();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppSnackbar.success(
        title: 'Success',
        message: 'Asset created successfully.',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FixedAssetsController());
    final rs = context.rs;
    final columns = rs.listColumns;
    final gap = rs.s(12.0);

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
          'Assets',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: _navyText,
            fontSize: rs.sp(18),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateAsset(controller),
        backgroundColor: colorsList.colorButton,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Create Asset',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: rs.sp(12),
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ),

      // ==========================================================
      // BODY (RESPONSIVE FULL WIDTH)
      // ==========================================================
      body: Obx(() {
        if (controller.isLoading.value && controller.assets.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return ResponsivePage(
          maxWidth: rs.isPhone ? null : double.infinity,
          padding: EdgeInsets.zero,
          child: RefreshIndicator(
            onRefresh: controller.refreshAssets,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      rs.pagePaddingH,
                      rs.s(12.0),
                      rs.pagePaddingH,
                      0,
                    ),
                    child: Column(
                      children: [
                        _SearchAndFilterBar(controller: controller),
                        SizedBox(height: rs.s(14.0)),
                        _KpiGrid(controller: controller),
                      ],
                    ),
                  ),
                ),
                if (controller.filteredAssets.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      hasFilters: controller.hasActiveFilters,
                      onAdd: () => _openCreateAsset(controller),
                      onClearFilters: controller.clearFilters,
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      rs.pagePaddingH,
                      rs.s(14.0),
                      rs.pagePaddingH,
                      rs.s(96.0),
                    ),
                    sliver: SliverList.separated(
                      itemCount: (controller.filteredAssets.length / columns).ceil(),
                      separatorBuilder: (_, _) => SizedBox(height: gap),
                      itemBuilder: (context, rowIndex) {
                        final start = rowIndex * columns;
                        Widget cardAt(int index) {
                          final asset = controller.filteredAssets[index];
                          return _AssetCard(
                            asset: asset,
                            money: controller.formatMoney,
                            onTap: () {
                              Get.toNamed(
                                '/AssetDetailsScreen',
                                arguments: asset,
                              );
                            },
                          );
                        }

                        if (columns == 1) return cardAt(start);

                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var c = 0; c < columns; c++) ...[
                                if (c > 0) SizedBox(width: gap),
                                Expanded(
                                  child: start + c < controller.filteredAssets.length
                                      ? cardAt(start + c)
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _SearchAndFilterBar extends StatelessWidget {
  const _SearchAndFilterBar({required this.controller});

  final FixedAssetsController controller;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Row(
      children: [
        Expanded(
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
                    onChanged: controller.search,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: const Color(0xFF0A2342),
                      fontSize: rs.sp(13),
                      fontWeight: FontWeight.normal,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search by name or number...',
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
              ],
            ),
          ),
        ),
        SizedBox(width: rs.s(10)),
        Material(
          color: colorsList.colorButton,
          borderRadius: BorderRadius.circular(30),
          child: InkWell(
            onTap: () => _openFilters(context),
            borderRadius: BorderRadius.circular(30),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: rs.s(16),
                vertical: rs.s(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.tune_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  SizedBox(width: rs.s(6)),
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: rs.sp(13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _openFilters(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (context) {
        final bottomInset = MediaQuery.of(context).padding.bottom;

        final sheetChild = Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          padding: EdgeInsets.fromLTRB(
            isTablet ? rs.s(24) : 20,
            isTablet ? rs.s(20) : 16,
            isTablet ? rs.s(24) : 20,
            (isTablet ? rs.s(20) : 20) + bottomInset,
          ),
          child: Obx(
            () => SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD7DDE5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFF0A2342),
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Category',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int?>(
                    key: ValueKey(
                      'category_${controller.selectedCategoryId.value}',
                    ),
                    initialValue: controller.selectedCategoryId.value,
                    isExpanded: true,
                    decoration: _dropdownDecoration(),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All Categories',
                            style:
                                TextStyle(fontFamily: 'Roboto', fontSize: 12)),
                      ),
                      ...controller.categories.map(
                        (category) => DropdownMenuItem<int?>(
                          value: category.id,
                          child: Text(
                            category.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontFamily: 'Roboto', fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                    onChanged: controller.setCategoryFilter,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Status',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFF64748B),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String?>(
                    key: ValueKey(
                      'status_${controller.selectedStatus.value}',
                    ),
                    initialValue: controller.selectedStatus.value,
                    isExpanded: true,
                    decoration: _dropdownDecoration(),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Filter by Status',
                            style:
                                TextStyle(fontFamily: 'Roboto', fontSize: 12)),
                      ),
                      ...controller.availableStatuses.map(
                        (status) => DropdownMenuItem<String?>(
                          value: status,
                          child: Text(status,
                              style: const TextStyle(
                                  fontFamily: 'Roboto', fontSize: 12)),
                        ),
                      ),
                    ],
                    onChanged: controller.setStatusFilter,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Account',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFF64748B),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int?>(
                    key: ValueKey(
                      'account_${controller.selectedAccountId.value}',
                    ),
                    initialValue: controller.selectedAccountId.value,
                    isExpanded: true,
                    decoration: _dropdownDecoration(),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All Accounts',
                            style:
                                TextStyle(fontFamily: 'Roboto', fontSize: 12)),
                      ),
                      ...controller.accounts.map(
                        (account) => DropdownMenuItem<int?>(
                          value: account.id,
                          child: Text(
                            account.displayLabel,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontFamily: 'Roboto', fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                    onChanged: controller.setAccountFilter,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            controller.clearFilters();
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 46),
                            side: const BorderSide(
                              color: colorsList.borderColor,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Clear',
                              style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorsList.colorButton,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 46),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Apply',
                              style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        if (isTablet) {
          return Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: rs.isLandscape ? rs.width * 0.92 : rs.width * 0.95,
              ),
              child: Padding(
                padding: EdgeInsets.zero,
                child: sheetChild,
              ),
            ),
          );
        }

        return ResponsiveSheetBody(
          padding: EdgeInsets.zero,
          child: sheetChild,
        );
      },
    );
  }

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.controller});

  final FixedAssetsController controller;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final columns = rs.isPhone ? 2 : 4;
    final gap = 12.0;

    return Obx(() {
      controller.assets.length;
      final totalAssets = '${controller.totalAssetsCount}';
      final bookValue = controller.formatMoney(controller.totalBookValue);
      final annualDep = controller.formatMoney(controller.annualDepreciation);
      final nearEol = '${controller.nearEndOfLifeCount}';

      return LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;

          final cards = <Widget>[
            _KpiCard(
              title: 'Total Assets',
              value: totalAssets,
              subtitle: 'All active assets',
              icon: Icons.inventory_2_outlined,
              iconColor: const Color(0xFF3B82F6),
            ),
            _KpiCard(
              title: 'Current Book Value',
              value: bookValue,
              subtitle: 'Total depreciated value',
              icon: Icons.payments_outlined,
              iconColor: const Color(0xFF12B886),
            ),
            _KpiCard(
              title: 'Annual Depreciation',
              value: annualDep,
              subtitle: 'This year',
              icon: Icons.pie_chart_outline_rounded,
              iconColor: const Color(0xFFF59E0B),
            ),
            _KpiCard(
              title: 'Near End of Life',
              value: nearEol,
              subtitle: 'In next 12 months',
              icon: Icons.warning_amber_rounded,
              iconColor: const Color(0xFF8B5CF6),
            ),
          ];

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final card in cards)
                SizedBox(width: itemWidth, child: card),
            ],
          );
        },
      );
    });
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: Color(0xFF64748B),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(icon, color: iconColor, size: 18),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFF0A2342),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFF94A3B8),
              fontSize: 12,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _AssetCard extends StatelessWidget {
  const _AssetCard({
    required this.asset,
    required this.money,
    required this.onTap,
  });

  final AssetModel asset;
  final String Function(num value) money;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTab = rs.isTablet;
    final statusColor = _statusColor(asset.status);

    return Container(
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(isTab ? 14 : rs.s(16)),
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
                          Text(
                            asset.name,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: const Color(0xFF0A2342),
                              fontSize: isTab ? 15 : rs.sp(16),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            asset.assetNumber ?? 'No asset number',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: const Color(0xFF64748B),
                              fontSize: isTab ? 12 : rs.sp(12),
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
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
                        const SizedBox(height: 4),
                        Text(
                          asset.usefulLifeYears == null
                              ? 'Life —'
                              : 'Life ${asset.usefulLifeYears} yrs',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: const Color(0xFF64748B),
                            fontSize: isTab ? 10.5 : rs.sp(11),
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _MetaChip(
                      icon: Icons.category_outlined,
                      label: asset.categoryName,
                    ),
                    if (asset.location != null && asset.location!.isNotEmpty)
                      _MetaChip(
                        icon: Icons.place_outlined,
                        label: asset.location!,
                      ),
                    if (asset.ownershipType != null)
                      _MetaChip(
                        icon: Icons.handshake_outlined,
                        label: asset.ownershipType!,
                      ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: isTab ? 8 : 12),
                  child: const Divider(height: 1, color: Color(0xFFF1F5F9)),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _ValueBlock(
                              label: 'Cost',
                              value: money(asset.purchasePrice),
                            ),
                          ),
                          Expanded(
                            child: _ValueBlock(
                              label: 'Accum. Depreciation',
                              value: money(asset.accumulatedDepreciation),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFE2E8F0),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _ValueBlock(
                              label: 'Book Value',
                              value: money(asset.currentBookValue),
                              emphasize: true,
                            ),
                          ),
                          Expanded(
                            child: _ValueBlock(
                              label: 'Annual Depr.',
                              value: money(asset.estimatedAnnualDepreciation),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF12B886);
      case 'under repair':
        return const Color(0xFFF59E0B);
      case 'sold':
      case 'scrapped':
      case 'archived':
        return const Color(0xFF64748B);
      case 'lost':
      case 'stolen':
        return colorsList.red;
      default:
        return colorsList.secondaryText;
    }
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF2563EB)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFF2563EB),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ValueBlock extends StatelessWidget {
  const _ValueBlock({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Roboto',
            color: const Color(0xFF0A2342),
            fontSize: emphasize ? 13 : 12,
            fontWeight: FontWeight.w200,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasFilters,
    required this.onAdd,
    required this.onClearFilters,
  });

  final bool hasFilters;
  final VoidCallback onAdd;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: Checkbox.width == 0 ? MainAxisAlignment.start : MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.computer_rounded,
              size: 50,
              color: Color(0xFFCBD5E1),
            ),
            const SizedBox(height: 16),
            Text(
              'No assets found',
              style: TextStyle(
                fontFamily: 'Roboto',
                color: const Color(0xFF0A2342),
                fontSize: rs.sp(16),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasFilters ? 'No assets match your current filters.' : "You haven't added any assets yet, or none match your filters.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Roboto',
                color: const Color(0xFF64748B),
                fontSize: rs.sp(13),
                height: 1.4,
                fontWeight: FontWeight.normal,
              ),
            ),
            const SizedBox(height: 20),
            if (hasFilters)
              OutlinedButton(
                onPressed: onClearFilters,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 46),
                  side: const BorderSide(color: colorsList.borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Clear Filters',
                    style: TextStyle(
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.w500)),
              )
            else
              ElevatedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add First Asset',
                    style: TextStyle(
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.w500)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorsList.colorButton,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(0, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}