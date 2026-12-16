import 'package:docelix_mobileapp/components/app_button.dart';
import 'package:docelix_mobileapp/controllers/company_profile_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CompanyProfileScreen extends StatefulWidget {
  const CompanyProfileScreen({super.key});

  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  final CompanyProfileController controller = Get.put(CompanyProfileController());

  static const Color _navyText = Color(0xFF0A2342);
  static const Color _secondaryText = Color(0xFF64748B);
  static const Color _cardBorder = Color(0xFFE4EAF1);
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
            children: [
              // =========================================================
              // 1. TOP HEADER BAR
              // =========================================================
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: rs.pagePaddingH,
                  vertical: rs.s(12.0),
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
                        'Company Profile',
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

              const Divider(height: 1, color: Color(0xFFE2E8F0)),

              // =========================================================
              // 2. MAIN SCROLLABLE CONTENT
              // =========================================================
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(color: _primaryBlue),
                    );
                  }

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: rs.pagePaddingH,
                      vertical: rs.s(16.0),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isTab ? 950 : rs.sheetMaxWidth,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // COMPANY HEADER CARD
                            _buildCompanyHeaderCard(rs, isTab),

                            SizedBox(height: rs.s(20.0)),

                            // SECTION CARDS (2-COLUMN ON TABLET, STACKED ON MOBILE)
                            if (isTab) ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _sectionHeader('Basic Information', rs, isTab),
                                        const SizedBox(height: 8.0),
                                        _buildBasicInfoCard(rs, isTab),

                                        const SizedBox(height: 16.0),

                                        _sectionHeader('Contact Information', rs, isTab),
                                        const SizedBox(height: 8.0),
                                        _buildContactInfoCard(rs, isTab),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16.0),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _sectionHeader('Address Details', rs, isTab),
                                        const SizedBox(height: 8.0),
                                        _buildAddressCard(rs, isTab),

                                        const SizedBox(height: 16.0),

                                        _sectionHeader('Tax & Banking Details', rs, isTab),
                                        const SizedBox(height: 8.0),
                                        _buildTaxBankingCard(rs, isTab),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ] else ...[
                              _sectionHeader('Basic Information', rs, isTab),
                              const SizedBox(height: 8.0),
                              _buildBasicInfoCard(rs, isTab),

                              const SizedBox(height: 16.0),

                              _sectionHeader('Contact Information', rs, isTab),
                              const SizedBox(height: 8.0),
                              _buildContactInfoCard(rs, isTab),

                              const SizedBox(height: 16.0),

                              _sectionHeader('Address Details', rs, isTab),
                              const SizedBox(height: 8.0),
                              _buildAddressCard(rs, isTab),

                              const SizedBox(height: 16.0),

                              _sectionHeader('Tax & Banking Details', rs, isTab),
                              const SizedBox(height: 8.0),
                              _buildTaxBankingCard(rs, isTab),
                            ],

                            SizedBox(height: rs.s(24.0)),

                            // SAVE BUTTON
                           /* Obx(
                              () => AppButton(
                                text: 'Save changes',
                                isLoading: controller.isSaving.value,
                                onPressed: controller.saveChanges,
                                width: double.infinity,
                                height: isTab ? 50.0 : 48.0,
                                backgroundColor: _primaryBlue,
                                disabledBackgroundColor: _primaryBlue.withValues(alpha: 0.6),
                                foregroundColor: Colors.white,
                                loadingColor: Colors.white,
                                borderRadius: 10,
                                fontSize: isTab ? 15.0 : rs.sp(14.0),
                                fontWeight: FontWeight.bold,
                              ),
                            ),*/

                            SizedBox(height: rs.s(32.0)),
                          ],
                        ),
                      ),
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
  // COMPANY HEADER CARD WIDGET
  // =========================================================
  Widget _buildCompanyHeaderCard(ResponsiveMetrics rs, bool isTab) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTab ? 24.0 : 20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10.0,
            offset: const Offset(0.0, 3.0),
          ),
        ],
      ),
      child: Column(
        children: [
          // LOGO & CAMERA OVERLAY
          Stack(
            clipBehavior: Clip.none,
            children: [
              Obx(() {
                final selectedImage = controller.selectedLogoFile.value;
                final imageUrl = controller.companyLogoUrl.value;

                return Container(
                  width: isTab ? 104.0 : 96.0,
                  height: isTab ? 104.0 : 96.0,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFEFF3F7),
                    border: Border.all(
                      color: Colors.white,
                      width: 3.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10.0,
                        offset: const Offset(0.0, 4.0),
                      ),
                    ],
                    image: selectedImage != null
                        ? DecorationImage(
                            image: FileImage(selectedImage),
                            fit: BoxFit.cover,
                          )
                        : imageUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(imageUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                  ),
                  child: selectedImage == null && imageUrl.isEmpty
                      ? const Icon(
                          Icons.business_rounded,
                          size: 46.0,
                          color: Color(0xFF94A3B8),
                        )
                      : null,
                );
              }),

              Positioned(
                right: -2.0,
                bottom: 0.0,
                child: GestureDetector(
                  onTap: controller.changeCompanyLogo,
                  child: Container(
                    width: 32.0,
                    height: 32.0,
                    decoration: BoxDecoration(
                      color: _primaryBlue,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 15.0,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14.0),

          // COMPANY NAME
          Obx(
            () => Text(
              controller.companyNameHeader.value.isEmpty
                  ? 'Company Name'
                  : controller.companyNameHeader.value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: isTab ? 20.0 : rs.sp(20.0),
                fontWeight: FontWeight.bold,
                color: _navyText,
              ),
            ),
          ),

          const SizedBox(height: 4.0),

          // LEGAL NAME
          Obx(() {
            final legalName = controller.companyModel.value?.legalName ?? '';
            if (legalName.isEmpty) return const SizedBox.shrink();
            return Text(
              'Legal Name: $legalName',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: isTab ? 13.0 : rs.sp(13.0),
                color: _secondaryText,
              ),
            );
          }),

          const SizedBox(height: 12.0),

          // BADGES ROW (ROLE + CURRENCY)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Obx(
                () => _badge(
                  text: 'Role: ${controller.myRole.value}',
                  bg: const Color(0xFFEFF6FF),
                  textCol: const Color(0xFF2563EB),
                ),
              ),
              const SizedBox(width: 8.0),
              Obx(
                () => _badge(
                  text: 'Currency: ${controller.companyCurrency.value}',
                  bg: const Color(0xFFF1F5F9),
                  textCol: _secondaryText,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14.0),

          // ACTION LINK
          GestureDetector(
            onTap: controller.changeCompanyLogo,
            child: const Text(
              'Change Company Logo',
              style: TextStyle(
                fontFamily: 'Roboto',
                color: _primaryBlue,
                fontSize: 13.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // BASIC INFORMATION CARD
  // =========================================================
  Widget _buildBasicInfoCard(ResponsiveMetrics rs, bool isTab) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTab ? 20.0 : 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('Company Name', rs, isTab),
          const SizedBox(height: 6.0),
          TextField(
            controller: controller.nameController,
            style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
            decoration: _inputDecoration(hint: 'e.g. Docelix GmbH'),
          ),

          const SizedBox(height: 14.0),

          _fieldLabel('Legal Name', rs, isTab),
          const SizedBox(height: 6.0),
          TextField(
            controller: controller.legalNameController,
            style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
            decoration: _inputDecoration(hint: 'e.g. Docelix International LLC'),
          ),

          const SizedBox(height: 14.0),

          _fieldLabel('Website', rs, isTab),
          const SizedBox(height: 6.0),
          TextField(
            controller: controller.websiteController,
            keyboardType: TextInputType.url,
            style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
            decoration: _inputDecoration(hint: 'https://docelix.at'),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // CONTACT INFORMATION CARD
  // =========================================================
  Widget _buildContactInfoCard(ResponsiveMetrics rs, bool isTab) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTab ? 20.0 : 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('Contact Email', rs, isTab),
          const SizedBox(height: 6.0),
          TextField(
            controller: controller.contactEmailController,
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
            decoration: _inputDecoration(hint: 'info@docelix.at'),
          ),

          const SizedBox(height: 14.0),

          _fieldLabel('Phone Number', rs, isTab),
          const SizedBox(height: 6.0),
          TextField(
            controller: controller.phoneController,
            keyboardType: TextInputType.phone,
            style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
            decoration: _inputDecoration(hint: '+43 1 234 5678'),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ADDRESS DETAILS CARD
  // =========================================================
  Widget _buildAddressCard(ResponsiveMetrics rs, bool isTab) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTab ? 20.0 : 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('Address Line 1', rs, isTab),
          const SizedBox(height: 6.0),
          TextField(
            controller: controller.addressLine1Controller,
            style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
            decoration: _inputDecoration(hint: 'Hauptstraße 12'),
          ),

          const SizedBox(height: 14.0),

          _fieldLabel('Address Line 2 (optional)', rs, isTab),
          const SizedBox(height: 6.0),
          TextField(
            controller: controller.addressLine2Controller,
            style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
            decoration: _inputDecoration(hint: 'Suite 400'),
          ),

          const SizedBox(height: 14.0),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('City', rs, isTab),
                    const SizedBox(height: 6.0),
                    TextField(
                      controller: controller.cityController,
                      style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
                      decoration: _inputDecoration(hint: 'Vienna'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Postal Code', rs, isTab),
                    const SizedBox(height: 6.0),
                    TextField(
                      controller: controller.postalCodeController,
                      style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
                      decoration: _inputDecoration(hint: '1010'),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14.0),

          _fieldLabel('Country', rs, isTab),
          const SizedBox(height: 6.0),
          TextField(
            controller: controller.countryController,
            style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
            decoration: _inputDecoration(hint: 'Austria'),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // TAX & BANKING DETAILS CARD
  // =========================================================
  Widget _buildTaxBankingCard(ResponsiveMetrics rs, bool isTab) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTab ? 20.0 : 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('VAT Number', rs, isTab),
                    const SizedBox(height: 6.0),
                    TextField(
                      controller: controller.vatNumberController,
                      style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
                      decoration: _inputDecoration(hint: 'ATU12345678'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Tax ID', rs, isTab),
                    const SizedBox(height: 6.0),
                    TextField(
                      controller: controller.taxIdController,
                      style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
                      decoration: _inputDecoration(hint: '12-345/6789'),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14.0),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('IBAN', rs, isTab),
                    const SizedBox(height: 6.0),
                    TextField(
                      controller: controller.ibanController,
                      style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
                      decoration: _inputDecoration(hint: 'AT80 1502 2221 8569 4991'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('BIC', rs, isTab),
                    const SizedBox(height: 6.0),
                    TextField(
                      controller: controller.bicController,
                      style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.5 : rs.sp(13.5), color: _navyText),
                      decoration: _inputDecoration(hint: 'ABC1110235'),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14.0),

          _fieldLabel('Invoice & Offer Footer Text', rs, isTab),
          const SizedBox(height: 6.0),
          TextField(
            controller: controller.footerController,
            maxLines: 3,
            style: TextStyle(fontFamily: 'Roboto', fontSize: isTab ? 13.0 : rs.sp(13.0), color: _navyText),
            decoration: _inputDecoration(hint: 'Alle Beträge sind in EUR angegeben...'),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // HELPER WIDGETS
  // =========================================================
  Widget _sectionHeader(String title, ResponsiveMetrics rs, bool isTab) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Roboto',
        fontSize: isTab ? 15.0 : rs.sp(15.0),
        fontWeight: FontWeight.bold,
        color: _navyText,
      ),
    );
  }

  Widget _badge({
    required String text,
    required Color bg,
    required Color textCol,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Roboto',
          color: textCol,
          fontSize: 12.0,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _fieldLabel(String text, ResponsiveMetrics rs, bool isTab) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Roboto',
        fontSize: isTab ? 12.5 : rs.sp(12.5),
        fontWeight: FontWeight.w600,
        color: _secondaryText,
      ),
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 13.0,
        color: Color(0xFF94A3B8),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14.0,
        vertical: 12.0,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.0),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.2),
      ),
    );
  }
}