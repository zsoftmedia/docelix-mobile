import 'package:docelix_mobileapp/controllers/companies_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/company_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CompaniesScreen extends StatefulWidget {
  const CompaniesScreen({super.key});

  @override
  State<CompaniesScreen> createState() => _CompaniesScreenState();
}

class _CompaniesScreenState extends State<CompaniesScreen> {
  final CompaniesController controller = Get.put(CompaniesController());

  static const Color _navyText = Color(0xFF0A2342);
  static const Color _secondaryText = Color(0xFF64748B);
  static const Color _primaryBlue = Color(0xFF063C70);

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    return Scaffold(
      backgroundColor: colorsList.backgroundColor,
      body: SafeArea(
        child: ResponsivePage(
          maxWidth: rs.isPhone ? null : double.infinity,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: rs.s(12.0)),

              // ======================================================
              // 1. TOP HEADER BAR
              // ======================================================
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: rs.pagePaddingH,
                ),
                child: Row(
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFEFF6FF),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: _primaryBlue,
                          size: 20.0,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Companies',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: _navyText,
                          fontSize: rs.sp(18.0),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 40.0), // Balance back button
                  ],
                ),
              ),

              SizedBox(height: rs.s(14.0)),

              // ======================================================
              // 2. TITLE & SUBTITLE SECTION WITH COUNT BADGE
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
                            'My Companies',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: _navyText,
                              fontSize: rs.sp(20.0),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: rs.s(2.0)),
                          Text(
                            'Manage, switch, and view your company profiles.',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: _secondaryText,
                              fontSize: rs.sp(12.0),
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Obx(
                      () => Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: rs.s(12.0),
                          vertical: rs.s(6.0),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(20.0),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Text(
                          '${controller.companies.length} ${controller.companies.length == 1 ? 'Company' : 'Companies'}',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: const Color(0xFF2563EB),
                            fontSize: rs.sp(11.0),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: rs.s(14.0)),

              // ======================================================
              // 3. SEARCH BAR
              // ======================================================
              Padding(
                padding: EdgeInsets.symmetric(horizontal: rs.pagePaddingH),
                child: Container(
                  height: rs.s(44.0),
                  padding: EdgeInsets.symmetric(horizontal: rs.s(14.0)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30.0),
                    border: Border.all(color: const Color(0xFFE4EAF1)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10.0,
                        offset: const Offset(0.0, 3.0),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF94A3B8),
                        size: 20.0,
                      ),
                      SizedBox(width: rs.s(10.0)),
                      Expanded(
                        child: TextField(
                          controller: controller.searchController,
                          onChanged: controller.onSearchChanged,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: _navyText,
                            fontSize: rs.sp(12.0),
                            fontWeight: FontWeight.normal,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search companies by name, email, city...',
                            hintStyle: TextStyle(
                              fontFamily: 'Roboto',
                              color: Color(0xFF94A3B8),
                              fontSize: 12.0,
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
                            icon: const Icon(Icons.clear_rounded,
                                size: 18.0, color: Color(0xFF94A3B8)),
                            onPressed: controller.clearSearch,
                          );
                        }
                        return const Icon(
                          Icons.tune_rounded,
                          color: Color(0xFF94A3B8),
                          size: 18.0,
                        );
                      }),
                    ],
                  ),
                ),
              ),

              SizedBox(height: rs.s(14.0)),

              // ======================================================
              // 4. COMPANIES LIST / GRID CONTENT
              // ======================================================
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value && controller.filteredCompanies.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: _primaryBlue),
                    );
                  }

                  if (controller.filteredCompanies.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: controller.fetchCompanies,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: rs.s(100.0)),
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.business_outlined,
                                  size: 48.0,
                                  color: Color(0xFF94A3B8),
                                ),
                                const SizedBox(height: 12.0),
                                Text(
                                  controller.searchQuery.value.isNotEmpty
                                      ? 'No matching companies found.'
                                      : 'No companies found.',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    color: _secondaryText,
                                    fontSize: rs.sp(14.0),
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final cols = rs.listColumns;
                  final companiesList = controller.filteredCompanies;

                  if (cols <= 1) {
                    return RefreshIndicator(
                      onRefresh: controller.fetchCompanies,
                      child: ListView.builder(
                        padding: EdgeInsets.only(
                          left: (rs.pagePaddingH as num).toDouble(),
                          right: (rs.pagePaddingH as num).toDouble(),
                          top: rs.s(4.0),
                          bottom: rs.s(32.0),
                        ),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: companiesList.length,
                        itemBuilder: (context, index) {
                          return _buildCompanyCard(
                            context: context,
                            company: companiesList[index],
                            controller: controller,
                            asGridTile: false,
                          );
                        },
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.fetchCompanies,
                    child: GridView.builder(
                      padding: EdgeInsets.only(
                        left: (rs.pagePaddingH as num).toDouble(),
                        right: (rs.pagePaddingH as num).toDouble(),
                        top: rs.s(4.0),
                        bottom: rs.s(32.0),
                      ),
                      physics: const AlwaysScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: rs.s(12.0),
                        mainAxisSpacing: rs.s(12.0),
                        childAspectRatio: isTab ? 2.1 : 1.8,
                      ),
                      itemCount: companiesList.length,
                      itemBuilder: (context, index) {
                        return _buildCompanyCard(
                          context: context,
                          company: companiesList[index],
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

  // =========================================================
  // COMPANY CARD WIDGET
  // =========================================================
  Widget _buildCompanyCard({
    required BuildContext context,
    required CompanyModel company,
    required CompaniesController controller,
    required bool asGridTile,
  }) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    final isActive = controller.selectedCompanyId.value == company.id;

    final String logoUrl = company.logoUrl ?? '';
    final String location = [
      if (company.city?.isNotEmpty == true) company.city!,
      if (company.country?.isNotEmpty == true) company.country!,
    ].join(', ');

    return GestureDetector(
      onTap: () => controller.selectActiveCompany(company),
      child: Container(
        margin: EdgeInsets.only(bottom: asGridTile ? 0.0 : 12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: isActive ? _primaryBlue : const Color(0xFFE4EAF1),
            width: isActive ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isActive
                  ? _primaryBlue.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: 10.0,
              offset: const Offset(0.0, 3.0),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(isTab ? 16.0 : rs.s(16.0)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. TOP HEADER ROW (LOGO + NAME + ACTIVE STATUS PILL)
              Row(
                children: [
                  Container(
                    width: 44.0,
                    height: 44.0,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                      image: logoUrl.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(logoUrl),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: logoUrl.isEmpty
                        ? const Icon(
                            Icons.business_rounded,
                            color: Color(0xFF2563EB),
                            size: 22.0,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          company.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: isTab ? 14.0 : rs.sp(14.0),
                            fontWeight: FontWeight.bold,
                            color: _navyText,
                          ),
                        ),
                        if (company.legalName?.isNotEmpty == true) ...[
                          const SizedBox(height: 2.0),
                          Text(
                            company.legalName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: isTab ? 12.0 : rs.sp(12.0),
                              color: _secondaryText,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(
                        color: isActive ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6.0,
                          height: 6.0,
                          decoration: BoxDecoration(
                            color: isActive ? const Color(0xFF059669) : const Color(0xFF94A3B8),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4.0),
                        Text(
                          isActive ? 'Active' : 'Select',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                            color: isActive ? const Color(0xFF059669) : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              Padding(
                padding: EdgeInsets.symmetric(vertical: isTab ? 10.0 : 12.0),
                child: const Divider(height: 1.0, color: Color(0xFFF1F5F9)),
              ),

              // 2. CONTACT INFO ROW
              if (company.contactEmail?.isNotEmpty == true) ...[
                Row(
                  children: [
                    const Icon(Icons.email_outlined, size: 14.0, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 6.0),
                    Expanded(
                      child: Text(
                        company.contactEmail!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTab ? 12.0 : rs.sp(12.0),
                          color: _secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4.0),
              ],

              if (location.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 14.0, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 6.0),
                    Expanded(
                      child: Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTab ? 12.0 : rs.sp(12.0),
                          color: _secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4.0),
              ],

              // 3. BOTTOM BADGES & PROFILE ACTION BUTTON
              if (asGridTile) const Spacer() else const SizedBox(height: 12.0),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (company.myRole?.isNotEmpty == true) ...[
                            _badge(
                              text: company.myRole!.capitalizeFirst!,
                              bg: const Color(0xFFEFF6FF),
                              textCol: const Color(0xFF2563EB),
                            ),
                            const SizedBox(width: 6.0),
                          ],
                          if (company.currencyCode?.isNotEmpty == true)
                            _badge(
                              text: company.currencyCode!.toUpperCase(),
                              bg: const Color(0xFFF1F5F9),
                              textCol: _secondaryText,
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  OutlinedButton.icon(
                    onPressed: () => controller.openCompanyProfile(company),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 14.0),
                    label: const Text('Profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _primaryBlue,
                      side: const BorderSide(color: Color(0xFFBFDBFE)),
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      textStyle: const TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge({
    required String text,
    required Color bg,
    required Color textCol,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Roboto',
          color: textCol,
          fontSize: 11.0,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}