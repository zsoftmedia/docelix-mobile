import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/controllers/create_purchase_invoice_controller.dart';
import 'package:docelix_mobileapp/controllers/dashboard_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/company_model.dart';
import 'package:docelix_mobileapp/models/dashboard_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardController dashboardController = Get.put(DashboardController());
  final CreatePurchaseInvoiceController incomingInvoiceController = Get.put(CreatePurchaseInvoiceController());

  final RxSet<int> _expandedTransactionIds = <int>{}.obs;

  int selectedTab = 0;

  final List<String> tabs = [
    "Overview",
    "Transactions",
  ];

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final width = rs.isPhone
        ? rs.width
        : ResponsiveBreakpoints.designWidth * rs.scale;
    final height = rs.isPhone
        ? rs.height
        : ResponsiveBreakpoints.designHeight * rs.scale;

    return Container(
      color: colorsList.backgroundColor,
      child: SafeArea(
        child: Obx(() {
          if (dashboardController.isLoading.value &&
              dashboardController.dashboardData.value == null) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return ResponsivePage(
            maxWidth: rs.isPhone ? null : double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: rs.isPhone ? width * 0.045 : 16.0,
              vertical: rs.isPhone ? height * 0.012 : 12.0,
            ),
            child: RefreshIndicator(
              onRefresh: dashboardController.getDashboard,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(
                      width: width,
                      height: height,
                    ),
                    SizedBox(height: height * 0.018),
                    _buildNetProfitMainCard(
                      width: width,
                      height: height,
                    ),
                    SizedBox(height: height * 0.018),
                    _buildTabs(
                      width: width,
                      height: height,
                    ),
                    SizedBox(height: height * 0.018),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (
                        Widget child,
                        Animation<double> animation,
                      ) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.02, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: _buildSelectedTab(
                        width: width,
                        height: height,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ================================================================
  // HEADER
  // ================================================================

  Widget _buildHeader({
    required double width,
    required double height,
  }) {
    final rs = context.rs;

    if (rs.isPhone) {
      // MOBILE HEADER (UNDISTURBED)
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. LOGO + NOTIFICATION BELL BUTTON
          Row(
            children: [
              Expanded(
                child: Image.asset(
                  'assets/main_logo.png',
                  height: width * 0.08,
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.contain,
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFE2ECF8),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: () {
                    AppSnackbar.info(title: 'Inprogress', message: 'Coming Soon');
                  },
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: colorsList.iconColor,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: height * 0.02),

          // 2. DATE + DYNAMIC GREETING + SUBTITLE
          Text(
            dashboardController.dateHeaderText,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: width.fontSizeW(0.025),
              fontWeight: FontWeight.normal,
              color: colorsList.secondaryText,
              letterSpacing: 0.8,
            ),
          ),
          SizedBox(height: height * 0.004),
          Text(
            dashboardController.greetingText,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: width.fontSizeW(0.047),
          //    fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colorsList.primaryText,
            ),
          ),
          SizedBox(height: height * 0.003),
          Text(
            "Here's what needs your attention today.",
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: width.fontSizeW(0.030),
              color: colorsList.secondaryText,
            ),
          ),

          SizedBox(height: height * 0.02),

          // 3. SEARCH BAR
          Container(
            height: width * 0.12,
            padding: EdgeInsets.symmetric(horizontal: width * 0.035),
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
                  color: colorsList.dashboardhintColor,
                  size: 20,
                ),
                SizedBox(width: width * 0.025),
                Expanded(
                  child: TextField(
                    controller: dashboardController.searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search here',
                      hintStyle: TextStyle(
                        fontFamily: 'Roboto',
                        color: colorsList.dashboardhintColor,
                        fontSize: 13,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onSubmitted: (query) {
                      if (query.trim().isNotEmpty) {
                        Get.toNamed('/SearchScreen', arguments: query.trim());
                      }
                    },
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Get.toNamed('/SearchScreen');
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.tune_rounded,
                    color: colorsList.dashboardhintColor,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: height * 0.015),

          // 4. COMPANY & PERIOD DROPDOWNS
          Row(
            children: [
              Expanded(
                child: _companyDropdown(width: width),
              ),
              SizedBox(width: width * 0.025),
              Expanded(
                child: _periodDropdown(width: width),
              ),
            ],
          ),

          Obx(() {
            if (dashboardController.selectedPeriod.value != 'custom') {
              return const SizedBox.shrink();
            }

            return Column(
              children: [
                SizedBox(height: height * 0.007),
                Row(
                  children: [
                    Expanded(
                      child: _headerDropdown(
                        width: width,
                        icon: Icons.calendar_today_outlined,
                        text: "From: ${dashboardController.fromDateText}",
                        onTap: dashboardController.selectFromDate,
                      ),
                    ),
                    SizedBox(width: width * 0.025),
                    Expanded(
                      child: _headerDropdown(
                        width: width,
                        icon: Icons.calendar_today_outlined,
                        text: "To: ${dashboardController.toDateText}",
                        onTap: dashboardController.selectToDate,
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
        ],
      );
    }

    // TABLET HEADER (MATCHING TABLET SCREENSHOT)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. TABLET TOP BAR: LOGO (Left), SEARCH BAR (Center), NOTIFICATIONS (Right)
        Row(
          children: [
            Image.asset(
              'assets/main_logo.png',
              height: 38,
              alignment: Alignment.centerLeft,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
                      color: colorsList.dashboardhintColor,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: dashboardController.searchController,
                        style: const TextStyle(fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'Search here',
                          hintStyle: TextStyle(
                            fontFamily: 'Roboto',
                            color: colorsList.dashboardhintColor,
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onSubmitted: (query) {
                          if (query.trim().isNotEmpty) {
                            Get.toNamed('/SearchScreen', arguments: query.trim());
                          }
                        },
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Get.toNamed('/SearchScreen');
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.tune_rounded,
                        color: colorsList.dashboardhintColor,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFFE2ECF8),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: () {
                  AppSnackbar.info(title: 'Inprogress', message: 'Coming Soon');
                },
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: colorsList.iconColor,
                  size: 22,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // 2. DROPDOWNS ROW (COMPANY, PERIOD, FROM DATE, TO DATE)
        Row(
          children: [
            Expanded(
              child: _companyDropdownTablet(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _periodDropdownTablet(),
            ),
            Obx(() {
              if (dashboardController.selectedPeriod.value != 'custom') {
                return const SizedBox.shrink();
              }

              return Row(
                children: [
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 160,
                    child: _headerDropdownTablet(
                      icon: Icons.calendar_today_outlined,
                      text: "From: ${dashboardController.fromDateText}",
                      onTap: dashboardController.selectFromDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 160,
                    child: _headerDropdownTablet(
                      icon: Icons.calendar_today_outlined,
                      text: "To: ${dashboardController.toDateText}",
                      onTap: dashboardController.selectToDate,
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ],
    );
  }

  // ================================================================
  // TABLET HEADER DROPDOWNS
  // ================================================================

  Widget _headerDropdownTablet({
    required IconData icon,
    required String text,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colorsList.cardColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: colorsList.borderColor),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: colorsList.primaryText),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: colorsList.primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: colorsList.secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _periodDropdownTablet() {
    return Obx(() {
      final controller = dashboardController;

      return Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colorsList.cardColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: colorsList.borderColor),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: controller.selectedPeriod.value,
            isExpanded: true,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: colorsList.secondaryText,
            ),
            dropdownColor: colorsList.cardColor,
            selectedItemBuilder: (context) {
              return DashboardController.periodOptions.map((entry) {
                return Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_outlined,
                      size: 18,
                      color: colorsList.primaryText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        entry.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          color: colorsList.primaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList();
            },
            items: DashboardController.periodOptions.map((entry) {
              return DropdownMenuItem<String>(
                value: entry.key,
                child: Text(
                  entry.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: colorsList.primaryText,
                    fontSize: 13,
                  ),
                ),
              );
            }).toList(),
            onChanged: (String? val) {
              if (val != null) {
                controller.selectPeriod(val);
              }
            },
          ),
        ),
      );
    });
  }

  Widget _companyDropdownTablet() {
    return Obx(() {
      final controller = dashboardController;
      final selectedCompany = controller.selectedCompany.value;

      return Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: colorsList.cardColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: colorsList.borderColor),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<CompanyModel>(
            value: selectedCompany,
            isExpanded: true,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: colorsList.secondaryText,
            ),
            dropdownColor: colorsList.cardColor,
            hint: const Row(
              children: [
                Icon(
                  Icons.business_outlined,
                  size: 18,
                  color: colorsList.primaryText,
                ),
                SizedBox(width: 8),
                Text(
                  "Select company",
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: colorsList.secondaryText,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            selectedItemBuilder: (context) {
              return controller.companies.map((company) {
                return Row(
                  children: [
                    const Icon(
                      Icons.business_outlined,
                      size: 18,
                      color: colorsList.primaryText,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        company.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          color: colorsList.primaryText,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList();
            },
            items: controller.companies.map((company) {
              return DropdownMenuItem<CompanyModel>(
                value: company,
                child: Text(
                  company.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: colorsList.primaryText,
                    fontSize: 13,
                  ),
                ),
              );
            }).toList(),
            onChanged: controller.isCompaniesLoading.value
                ? null
                : (CompanyModel? company) {
                    if (company == null) return;
                    controller.selectCompany(company);
                  },
          ),
        ),
      );
    });
  }

  // ================================================================
  // MOBILE HEADER DROPDOWNS
  // ================================================================

  Widget _headerDropdown({
    required double width,
    required IconData icon,
    required String text,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        height: width * 0.105,
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.030,
        ),
        decoration: BoxDecoration(
          color: colorsList.cardColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: colorsList.borderColor,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: width * 0.045,
              color: colorsList.primaryText,
            ),
            SizedBox(width: width * 0.025),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: colorsList.primaryText,
                  fontSize: width.fontSizeW(0.027),
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: width * 0.045,
              color: colorsList.secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _periodDropdown({
    required double width,
  }) {
    return Obx(() {
      final controller = dashboardController;

      return Container(
        height: width * 0.105,
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.030,
        ),
        decoration: BoxDecoration(
          color: colorsList.cardColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: colorsList.borderColor,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: controller.selectedPeriod.value,
            isExpanded: true,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: width * 0.045,
              color: colorsList.secondaryText,
            ),
            dropdownColor: colorsList.cardColor,
            selectedItemBuilder: (context) {
              return DashboardController.periodOptions.map(
                (entry) {
                  return Row(
                    children: [
                      Icon(
                        Icons.calendar_month_outlined,
                        size: width * 0.045,
                        color: colorsList.primaryText,
                      ),
                      SizedBox(width: width * 0.025),
                      Expanded(
                        child: Text(
                          entry.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: colorsList.primaryText,
                            fontSize: width.fontSizeW(0.027),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ).toList();
            },
            items: DashboardController.periodOptions.map(
              (entry) {
                return DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(
                    entry.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: colorsList.primaryText,
                      fontSize: width.fontSizeW(0.027),
                    ),
                  ),
                );
              },
            ).toList(),
            onChanged: (String? val) {
              if (val != null) {
                controller.selectPeriod(val);
              }
            },
          ),
        ),
      );
    });
  }

  Widget _companyDropdown({
    required double width,
  }) {
    return Obx(() {
      final controller = dashboardController;
      final selectedCompany = controller.selectedCompany.value;

      return Container(
        height: width * 0.105,
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.030,
        ),
        decoration: BoxDecoration(
          color: colorsList.cardColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: colorsList.borderColor,
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<CompanyModel>(
            value: selectedCompany,
            isExpanded: true,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: width * 0.045,
              color: colorsList.secondaryText,
            ),
            dropdownColor: colorsList.cardColor,
            hint: Row(
              children: [
                Icon(
                  Icons.business_outlined,
                  size: width * 0.045,
                  color: colorsList.primaryText,
                ),
                SizedBox(width: width * 0.025),
                Text(
                  "Select company",
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: colorsList.secondaryText,
                    fontSize: width.fontSizeW(0.027),
                  ),
                ),
              ],
            ),
            selectedItemBuilder: (context) {
              return controller.companies.map(
                (company) {
                  return Row(
                    children: [
                      Icon(
                        Icons.business_outlined,
                        size: width * 0.045,
                        color: colorsList.primaryText,
                      ),
                      SizedBox(width: width * 0.025),
                      Expanded(
                        child: Text(
                          company.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: colorsList.primaryText,
                            fontSize: width.fontSizeW(0.027),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ).toList();
            },
            items: controller.companies.map(
              (company) {
                return DropdownMenuItem<CompanyModel>(
                  value: company,
                  child: Text(
                    company.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: colorsList.primaryText,
                      fontSize: width.fontSizeW(0.027),
                    ),
                  ),
                );
              },
            ).toList(),
            onChanged: controller.isCompaniesLoading.value
                ? null
                : (CompanyModel? company) {
                    if (company == null) return;
                    controller.selectCompany(company);
                  },
          ),
        ),
      );
    });
  }

  // ================================================================
  // NET PROFIT MAIN CARD
  // ================================================================

  Widget _buildNetProfitMainCard({
    required double width,
    required double height,
  }) {
    final rs = context.rs;
    final netProfit =
        dashboardController.dashboardData.value?.kpis?.netResult?.value ?? 0;
    final profitPercent =
        dashboardController.dashboardData.value?.kpis?.netResult?.changePercent ?? 0;

    if (rs.isPhone) {
      // MOBILE CARD (UNDISTURBED)
      return InkWell(
        onTap: () {
          /*AppSnackbar.info(
            title: 'Coming Soon',
            message: 'Financial Overview feature is coming soon.',
          );*/
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(width * 0.045),
          decoration: BoxDecoration(
            color: colorsList.financialCardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colorsList.dashboardBorderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Financial Overview",
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: width.fontSizeW(0.028),
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.normal,
                ),
              ),
              SizedBox(height: height * 0.006),
              Text(
                "Net Profit",
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: width.fontSizeW(0.036),
                  fontWeight: FontWeight.normal,
                  color: colorsList.primaryText,
                ),
              ),
              SizedBox(height: height * 0.008),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      _formatCurrency(netProfit),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: width.fontSizeW(0.06),
                        fontWeight: FontWeight.normal,
                        color: colorsList.primaryText,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.028,
                      vertical: height * 0.006,
                    ),
                    decoration: BoxDecoration(
                      color: colorsList.lightGreenPillBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "$profitPercent% of profit margin",
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: width.fontSizeW(0.026),
                        fontWeight: FontWeight.normal,
                        color: colorsList.lightGreenPillText,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    // TABLET CARD (MATCHING TABLET SCREENSHOT)
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: colorsList.financialCardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorsList.dashboardBorderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // LEFT GREETING & OVERVIEW INFO
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${dashboardController.dateHeaderText} • FINANCIAL OVERVIEW",
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  dashboardController.greetingText,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0A2342),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Here's what needs your attention today.",
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          // RIGHT NET PROFIT WHITE CARD
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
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
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "NET PROFIT",
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(width: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        "$profitPercent% of profit margin",
                        style: const TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _formatCurrency(netProfit),
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF0A2342),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // TABS
  // ================================================================

  Widget _buildTabs({
    required double width,
    required double height,
  }) {
    final rs = context.rs;

    if (rs.isPhone) {
      // MOBILE TABS (UNDISTURBED)
      return Container(
        height: width * 0.11,
        padding: EdgeInsets.all(width * 0.010),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colorsList.borderColor),
        ),
        child: Row(
          children: List.generate(
            tabs.length,
            (index) {
              final bool isSelected = selectedTab == index;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedTab = index;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorsList.colorButton
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      tabs[index],
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: isSelected
                            ? Colors.white
                            : colorsList.secondaryText,
                        fontSize: width.fontSizeW(0.030),
                        fontWeight: isSelected
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    // TABLET TABS (WITH SYNC STATUS ON RIGHT)
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: 280,
          height: 42,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colorsList.borderColor),
          ),
          child: Row(
            children: List.generate(
              tabs.length,
              (index) {
                final bool isSelected = selectedTab == index;

                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedTab = index;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colorsList.colorButton
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tabs[index],
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: isSelected
                              ? Colors.white
                              : colorsList.secondaryText,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        Row(
          children: [
            const Icon(
              Icons.sync_rounded,
              color: Color(0xFF16A34A),
              size: 16,
            ),
            const SizedBox(width: 6),
            const Text(
              "Synced 2m ago",
              style: TextStyle(
                fontFamily: 'Roboto',
                color: Color(0xFF64748B),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ================================================================
  // SELECTED TAB
  // ================================================================

  Widget _buildSelectedTab({
    required double width,
    required double height,
  }) {
    switch (selectedTab) {
      case 0:
        return _buildOverviewTab(
          width: width,
          height: height,
        );

      case 1:
        return _buildTransactionsTab(
          width: width,
          height: height,
        );

      default:
        return _buildOverviewTab(
          width: width,
          height: height,
        );
    }
  }

  // ================================================================
  // OVERVIEW TAB
  // ================================================================

  Widget _buildOverviewTab({
    required double width,
    required double height,
  }) {
    final rs = context.rs;

    final revenue =
        dashboardController.dashboardData.value?.kpis?.revenue?.value ?? 0;
    final revenuePercent =
        dashboardController.dashboardData.value?.kpis?.revenue?.changePercent ?? 0;

    final expenses =
        dashboardController.dashboardData.value?.kpis?.expenses?.value ?? 0;
    final expensesPercent =
        dashboardController.dashboardData.value?.kpis?.expenses?.changePercent ?? 0.0;

    final cashBalance =
        dashboardController.dashboardData.value?.kpis?.cashBalance?.value ?? 0;
    final cashBalancePercent =
        dashboardController.dashboardData.value?.kpis?.cashBalance?.changePercent ?? 0;

    final netProfit =
        dashboardController.dashboardData.value?.kpis?.netResult?.value ?? 0;
    final netProfitPercent =
        dashboardController.dashboardData.value?.kpis?.netResult?.changePercent ?? 0;

    final outstandingAmountTotal =
        (dashboardController.dashboardData.value?.outstanding?.receivables?.amount ?? 0) +
        (dashboardController.dashboardData.value?.outstanding?.payables?.amount ?? 0);

    return Column(
      key: const ValueKey("overview_tab"),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // KPI CARDS
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = rs.isPhone ? 2 : 4;
            final gap = rs.isPhone ? width * 0.025 : 16.0;
            final itemW =
                (constraints.maxWidth - gap * (cols - 1)) / cols;

            final cards = <Widget>[
              _financialCard(
                width: width,
                height: height,
                title: "Revenue",
                value: _formatCurrency(revenue),
                percentage: "$revenuePercent%",
                subtitle: "vs last mo",
                icon: Icons.trending_up_rounded,
                iconColor: const Color(0xFF16A34A),
                iconBgColor: const Color(0xFFDCFCE7),
                onTap: () {
                  Get.toNamed(
                    '/ProfitLossScreen',
                    arguments: 'Profit Loss Screen',
                  );
                },
              ),
              _financialCard(
                width: width,
                height: height,
                title: "Expenses",
                value: _formatCurrency(expenses),
                percentage: "$expensesPercent%",
                subtitle: "vs last mo",
                icon: Icons.credit_card_outlined,
                iconColor: const Color(0xFFDC2626),
                iconBgColor: const Color(0xFFFEE2E2),
                onTap: () {
                  Get.toNamed(
                    '/ProfitLossScreen',
                    arguments: 'Profit Loss Screen',
                  );
                },
              ),
              _financialCard(
                width: width,
                height: height,
                title: "Cash balance",
                value: _formatCurrency(cashBalance),
                percentage: "$cashBalancePercent%",
                subtitle: "vs last mo",
                icon: Icons.account_balance_wallet_outlined,
                iconColor: const Color(0xFFD97706),
                iconBgColor: const Color(0xFFFEF3C7),
                onTap: () {
                  Get.toNamed(
                    '/LedgerScreen',
                    arguments: 'Ledger Screen',
                  );
                },
              ),
              _financialCard(
                width: width,
                height: height,
                title: rs.isPhone ? "Net Profit" : "Outstanding",
                value: _formatCurrency(rs.isPhone ? netProfit : outstandingAmountTotal),
                percentage: "$netProfitPercent%",
                subtitle: "vs last mo",
                icon: rs.isPhone
                    ? Icons.receipt_long_outlined
                    : Icons.description_outlined,
                iconColor: const Color(0xFF2563EB),
                iconBgColor: const Color(0xFFEFF6FF),
                onTap: () {
                  if (rs.isPhone) {
                    Get.toNamed(
                      '/ProfitLossScreen',
                      arguments: 'Profit Loss Screen',
                    );
                  } else {
                    Get.toNamed(
                      '/AccountReceivableScreen',
                      arguments: 'Receivable Screen',
                    );
                  }
                },
              ),
            ];

            return Wrap(
              spacing: gap,
              runSpacing: rs.isPhone ? height * 0.014 : 16.0,
              children: cards
                  .map((card) => SizedBox(width: itemW, child: card))
                  .toList(),
            );
          },
        ),

        SizedBox(height: rs.isPhone ? height * 0.018 : 18.0),

        // QUICK ACTIONS
        _buildQuickActions(
          width: width,
          height: height,
        ),

        SizedBox(height: rs.isPhone ? height * 0.018 : 18.0),

        // OUTSTANDING AMOUNT
        Obx(
          () => _buildOutStandingAmount(
            width: width,
            height: height,
          ),
        ),

        SizedBox(height: rs.isPhone ? height * 0.018 : 18.0),
      ],
    );
  }

  // ================================================================
  // FINANCIAL CARD
  // ================================================================

  Widget _financialCard({
    required double width,
    required double height,
    required String title,
    required String value,
    required String percentage,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    VoidCallback? onTap,
  }) {
    final rs = context.rs;
    final bool isNegative = percentage.startsWith("-");

    return InkWell(
      onTap: onTap ??
          () {
            AppSnackbar.info(
              title: 'Coming Soon',
              message: '$title feature is coming soon.',
            );
          },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.all(rs.isPhone ? width * 0.038 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colorsList.borderColor),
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
                Container(
                  width: rs.isPhone ? width * 0.08 : 36,
                  height: rs.isPhone ? width * 0.08 : 36,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: rs.isPhone ? width * 0.042 : 18,
                  ),
                ),
                SizedBox(width: rs.isPhone ? width * 0.020 : 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: colorsList.primaryText,
                      fontSize: rs.isPhone ? width.fontSizeW(0.032) : 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: rs.isPhone ? height * 0.012 : 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Roboto',
                color: colorsList.primaryText,
                fontSize: rs.isPhone ? width.fontSizeW(0.042) : 17,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: rs.isPhone ? height * 0.006 : 6),
            Row(
              children: [
                Text(
                  isNegative ? "⇣ $percentage" : "⇡ $percentage",
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: isNegative ? colorsList.lightRedPillText : colorsList.lightGreenPillText,
                    fontSize: rs.isPhone ? width.fontSizeW(0.026) : 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(width: rs.isPhone ? width * 0.012 : 6),
                Expanded(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: colorsList.secondaryText,
                      fontSize: rs.isPhone ? width.fontSizeW(0.025) : 11,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // QUICK ACTIONS
  // ================================================================

  Widget _buildQuickActions({
    required double width,
    required double height,
  }) {
    final rs = context.rs;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(rs.isPhone ? width * 0.040 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorsList.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Quick Actions",
            style: TextStyle(
              fontFamily: 'Roboto',
              color: colorsList.primaryText,
              fontSize: rs.isPhone ? width.fontSizeW(0.038) : 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: rs.isPhone ? height * 0.014 : 14),
          if (rs.isPhone)
            _quickActionButton(
              title: "Create invoice",
              onTap: () {
                Get.toNamed(
                  '/CreateInvoiceScreen',
                  arguments: 'Create Invoices Screen',
                );
              },
            )
          else
            Row(
              children: [
                Expanded(
                  child: _quickActionButton(
                    title: "Create invoice",
                    onTap: () {
                      Get.toNamed(
                        '/CreateInvoiceScreen',
                        arguments: 'Create Invoices Screen',
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _quickActionButton(
                    title: "Create invoice",
                    onTap: () {
                      Get.toNamed(
                        '/CreateIncomingInvoicesScreen',
                        arguments: 'Create Incoming Invoices Screen',
                      );
                    },
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _quickActionButton({
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFBBF7D0)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Color(0xFF16A34A),
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Roboto',
                color: Color(0xFF16A34A),
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // OUTSTANDING AMOUNT
  // ================================================================

  Widget _buildOutStandingAmount({
    required double width,
    required double height,
  }) {
    final rs = context.rs;
    final dashboard = dashboardController.dashboardData.value;

    final overdueInvoices = dashboard?.outstanding?.overdueInvoices;
    final overdueCount = overdueInvoices?.count ?? 0;
    final overdueAmount = overdueInvoices?.amount ?? 0;

    final recievableInvoices = dashboard?.outstanding?.receivables;
    final recievableCount = recievableInvoices?.count ?? 0;
    final recievableAmount = recievableInvoices?.amount ?? 0;

    final payableInvoices = dashboard?.outstanding?.payables;
    final payableCount = payableInvoices?.count ?? 0;
    final payableAmount = payableInvoices?.amount ?? 0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorsList.borderColor),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              rs.isPhone ? width * 0.040 : 20,
              rs.isPhone ? width * 0.035 : 16,
              rs.isPhone ? width * 0.040 : 20,
              rs.isPhone ? width * 0.020 : 12,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Outstanding Amount",
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: colorsList.primaryText,
                    fontSize: rs.isPhone ? width.fontSizeW(0.038) : 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "3 Categories",
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: const Color(0xFF16A34A),
                    fontSize: rs.isPhone ? width.fontSizeW(0.028) : 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // RECEIVABLES INVOICES
          _attentionItem(
            width: width,
            icon: Icons.arrow_downward_rounded,
            iconColor: const Color(0xFF16A34A),
            iconBgColor: const Color(0xFFDCFCE7),
            title: "$recievableCount receivables invoices",
            subtitle: "Total receivables amount ${_formatCurrency(recievableAmount)}",
            showDivider: true,
            onTap: () {
              Get.toNamed(
                '/AccountReceivableScreen',
                arguments: 'Receivable Screen',
              );
            },
          ),

          // PAYABLES INVOICES
          _attentionItem(
            width: width,
            icon: Icons.arrow_upward_rounded,
            iconColor: const Color(0xFFDC2626),
            iconBgColor: const Color(0xFFFEE2E2),
            title: "$payableCount payables invoices",
            subtitle: "Total payables amount ${_formatCurrency(payableAmount)}",
            showDivider: true,
            onTap: () {
              Get.toNamed(
                '/AccountsPayableScreen',
                arguments: 'Receivable Screen',
              );
            },
          ),

          // OVERDUE INVOICES
          _attentionItem(
            width: width,
            icon: Icons.warning_amber_rounded,
            iconColor: const Color(0xFFD97706),
            iconBgColor: const Color(0xFFFEF3C7),
            title: "$overdueCount overdue invoices",
            subtitle: "Total amount ${_formatCurrency(overdueAmount)}",
            showDivider: false,
            onTap: () {
              Get.toNamed(
                '/ReceivablesDashboardScreen',
                arguments: 'Receivables Invoices Screen',
              );
            },
          ),
        ],
      ),
    );
  }

  // ================================================================
  // ATTENTION ITEM
  // ================================================================

  Widget _attentionItem({
    required double width,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required bool showDivider,
    VoidCallback? onTap,
  }) {
    final rs = context.rs;

    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: rs.isPhone ? width * 0.040 : 20,
                vertical: rs.isPhone ? width * 0.030 : 14,
              ),
              child: Row(
                children: [
                  Container(
                    width: rs.isPhone ? width * 0.085 : 36,
                    height: rs.isPhone ? width * 0.085 : 36,
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: iconColor,
                      size: rs.isPhone ? width * 0.045 : 18,
                    ),
                  ),
                  SizedBox(width: rs.isPhone ? width * 0.030 : 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: colorsList.primaryText,
                            fontSize: rs.isPhone ? width.fontSizeW(0.034) : 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: rs.isPhone ? width * 0.006 : 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: colorsList.secondaryText,
                            fontSize: rs.isPhone ? width.fontSizeW(0.027) : 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colorsList.secondaryText,
                    size: rs.isPhone ? width * 0.045 : 20,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: colorsList.borderColor,
            indent: rs.isPhone ? width * 0.14 : 68,
          ),
      ],
    );
  }

  // ================================================================
  // TRANSACTIONS TAB
  // ================================================================

  Widget _buildTransactionsTab({
    required double width,
    required double height,
  }) {
    final rs = context.rs;
    final transactions =
        dashboardController.dashboardData.value?.recentTransactions ?? [];

    return Column(
      key: const ValueKey("transactions_tab"),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "RECENT TRANSACTIONS",
              style: TextStyle(
                fontFamily: 'Roboto',
                color: colorsList.secondaryText,
                fontSize: rs.isPhone ? width.fontSizeW(0.027) : 12,
                fontWeight: FontWeight.normal,
                letterSpacing: 1.1,
              ),
            ),
            GestureDetector(
              onTap: () {
                Get.toNamed(
                  '/TransactionScreen',
                  arguments: 'Transaction Screen',
                );
              },
              child: Row(
                children: [
                  Text(
                    "See all",
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: colorsList.secondaryTextColor,
                      fontSize: rs.isPhone ? width.fontSizeW(0.023) : 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colorsList.secondaryTextColor,
                    size: rs.isPhone ? width * 0.045 : 18,
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: rs.isPhone ? height * 0.012 : 12),
        if (transactions.isEmpty)
          _buildEmptyTransactions(
            width: width,
            height: height,
          )
        else
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: rs.isPhone ? width * 0.04 : 20,
              vertical: rs.isPhone ? height * 0.008 : 10,
            ),
            decoration: BoxDecoration(
              color: colorsList.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorsList.borderColor,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: transactions.length,
              separatorBuilder: (context, index) {
                return Divider(
                  height: 1,
                  color: colorsList.borderColor,
                );
              },
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                return _buildTransactionItem(
                  transaction: transaction,
                  width: width,
                  height: height,
                );
              },
            ),
          ),
      ],
    );
  }

  // ================================================================
  // EMPTY TRANSACTIONS
  // ================================================================

  Widget _buildEmptyTransactions({
    required double width,
    required double height,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: height * 0.07,
        horizontal: width * 0.05,
      ),
      decoration: BoxDecoration(
        color: colorsList.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorsList.borderColor,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: width * 0.16,
            height: width * 0.16,
            decoration: BoxDecoration(
              color: colorsList.green.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              color: colorsList.green,
              size: width * 0.075,
            ),
          ),
          SizedBox(height: height * 0.018),
          Text(
            "No transactions found",
            style: TextStyle(
              color: colorsList.primaryText,
              fontSize: width.fontSizeW(0.035),
              fontWeight: FontWeight.normal,
            ),
          ),
          SizedBox(height: height * 0.006),
          Text(
            "There are no recent transactions for this period.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorsList.secondaryText,
              fontSize: width.fontSizeW(0.026),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // TRANSACTION ITEM
  // ================================================================

  Widget _buildTransactionItem({
    required RecentTransactionModel transaction,
    required double width,
    required double height,
  }) {
    final rs = context.rs;
    final bool isIncome = _isIncomeTransaction(transaction.type);
    final Color transactionColor = isIncome ? colorsList.green : colorsList.red;
    final IconData transactionIcon = _getTransactionIcon(transaction.type);
    final int itemId = transaction.id ?? transaction.hashCode;

    return Obx(() {
      final bool isExpanded = _expandedTransactionIds.contains(itemId);

      final String statusStr = (transaction.status ?? '').trim().toLowerCase();
      Color statusBg = const Color(0xFFF1F5F9);
      Color statusText = const Color(0xFF64748B);
      Color statusBorder = const Color(0xFFE2E8F0);

      if (statusStr == 'completed' || statusStr == 'paid' || statusStr == 'posted' || statusStr == 'success') {
        statusBg = const Color(0xFFECFDF5);
        statusText = const Color(0xFF059669);
        statusBorder = const Color(0xFFA7F3D0);
      } else if (statusStr == 'pending' || statusStr == 'unpaid' || statusStr == 'draft') {
        statusBg = const Color(0xFFFFFBEB);
        statusText = const Color(0xFFD97706);
        statusBorder = const Color(0xFFFDE68A);
      } else if (statusStr == 'failed' || statusStr == 'cancelled' || statusStr == 'rejected') {
        statusBg = const Color(0xFFFEF2F2);
        statusText = const Color(0xFFDC2626);
        statusBorder = const Color(0xFFFECACA);
      }

      final String displayStatus = statusStr.isNotEmpty
          ? statusStr[0].toUpperCase() + statusStr.substring(1)
          : 'Completed';

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (isExpanded) {
              _expandedTransactionIds.remove(itemId);
            } else {
              _expandedTransactionIds.add(itemId);
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: rs.isPhone ? height * 0.014 : 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER ROW (COLLAPSED STATE)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: rs.isPhone ? width * 0.105 : 40,
                      height: rs.isPhone ? width * 0.105 : 40,
                      decoration: BoxDecoration(
                        color: transactionColor.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        transactionIcon,
                        color: transactionColor,
                        size: rs.isPhone ? width * 0.050 : 20,
                      ),
                    ),
                    SizedBox(width: rs.isPhone ? width * 0.030 : 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            transaction.description ?? "Transaction",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: colorsList.primaryText,
                              fontSize: rs.isPhone ? width.fontSizeW(0.032) : 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: rs.isPhone ? height * 0.004 : 4),
                          Row(
                            children: [
                              Text(
                                _formatTransactionType(transaction.type),
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  color: transactionColor,
                                  fontSize: rs.isPhone ? width.fontSizeW(0.024) : 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: Text(
                                  "•",
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    color: colorsList.secondaryText,
                                    fontSize: rs.isPhone ? width.fontSizeW(0.022) : 11,
                                  ),
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  _formatTransactionDate(transaction.date),
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    color: colorsList.secondaryText,
                                    fontSize: rs.isPhone ? width.fontSizeW(0.024) : 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "${isIncome ? '+' : '-'} ${_formatAmount(transaction.amount)}",
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: transactionColor,
                            fontSize: rs.isPhone ? width.fontSizeW(0.032) : 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 3),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: colorsList.secondaryText,
                            size: rs.isPhone ? width * 0.045 : 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // EXPANDABLE DETAILS CONTENT
                AnimatedCrossFade(
                  firstChild: const SizedBox(width: double.infinity),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(
                          height: 1,
                          color: Color(0xFFF1F5F9),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _detailField(
                                    label: 'TRANSACTION ID',
                                    value: transaction.id != null ? '#${transaction.id}' : '—',
                                    width: width,
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'STATUS',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF94A3B8),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: statusBg,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: statusBorder),
                                        ),
                                        child: Text(
                                          displayStatus,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w500,
                                            color: statusText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _detailField(
                                    label: 'ACCOUNT',
                                    value: (transaction.account != null && transaction.account!.trim().isNotEmpty)
                                        ? transaction.account!
                                        : 'General Ledger',
                                    width: width,
                                  ),
                                ),
                                Expanded(
                                  child: _detailField(
                                    label: 'SOURCE',
                                    value: (transaction.sourceType != null && transaction.sourceType!.trim().isNotEmpty)
                                        ? _formatTransactionType(transaction.sourceType)
                                        : _formatTransactionType(transaction.type),
                                    width: width,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  crossFadeState: isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 220),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _detailField({
    required String label,
    required String value,
    required double width,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Roboto',
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 3),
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

  // ================================================================
  // FORMAT CURRENCY
  // ================================================================

  String _formatCurrency(dynamic value) {
    double amount = 0;

    if (value is num) {
      amount = value.toDouble();
    } else {
      amount = double.tryParse(
            value?.toString().replaceAll(',', '') ?? '',
          ) ??
          0;
    }

    final parts = amount.toStringAsFixed(2).split('.');
    final integerPart = parts[0];
    final decimalPart = parts[1];

    final formattedInteger = integerPart.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );

    final symbol = dashboardController.currencySymbol;
    return '$symbol $formattedInteger.$decimalPart';
  }

  String _formatAmount(num? amount) {
    if (amount == null) return "0.00";
    return amount.toStringAsFixed(2);
  }

  bool _isIncomeTransaction(String? type) {
    final transactionType = (type ?? '').toLowerCase().trim();
    return transactionType == 'income' ||
        transactionType == 'sale' ||
        transactionType == 'sales' ||
        transactionType == 'revenue' ||
        transactionType == 'credit' ||
        transactionType == 'deposit';
  }

  String _formatTransactionDate(String? date) {
    if (date == null || date.trim().isEmpty) return "";
    try {
      final parsedDate = DateTime.parse(date);
      return DateFormat('dd MMM yyyy').format(parsedDate);
    } catch (e) {
      return date;
    }
  }

  IconData _getTransactionIcon(String? type) {
    final transactionType = (type ?? '').toLowerCase().trim();
    if (transactionType == 'income' ||
        transactionType == 'sale' ||
        transactionType == 'sales' ||
        transactionType == 'revenue') {
      return Icons.arrow_upward_rounded;
    }
    if (transactionType == 'expense' || transactionType == 'expenses') {
      return Icons.arrow_downward_rounded;
    }
    if (transactionType == 'purchase' || transactionType == 'purchases') {
      return Icons.shopping_cart_outlined;
    }
    if (transactionType == 'payment' || transactionType == 'payments') {
      return Icons.payments_outlined;
    }
    if (transactionType == 'bank') {
      return Icons.account_balance_outlined;
    }
    return Icons.receipt_long_outlined;
  }

  String _formatTransactionType(String? type) {
    if (type == null || type.trim().isEmpty) return "Transaction";
    final value = type.trim();
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? ''
              : word[0].toUpperCase() + word.substring(1).toLowerCase(),
        )
        .join(' ');
  }
}