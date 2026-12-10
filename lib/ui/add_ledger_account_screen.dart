import 'package:docelix_mobileapp/controllers/add_ledger_account_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddLedgerAccountScreen extends StatefulWidget {
  const AddLedgerAccountScreen({super.key});

  @override
  State<AddLedgerAccountScreen> createState() => _AddLedgerAccountScreenState();
}

class _AddLedgerAccountScreenState extends State<AddLedgerAccountScreen> {
  final AddLedgerAccountController controller = Get.put(AddLedgerAccountController());

  void _showAccountTypeSheet(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (ctx) {
        final sheetChild = Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Account type',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0A2342),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                ...AddLedgerAccountController.accountTypeOptions.map((opt) {
                  final isSelected = controller.selectedAccountType.value == opt;

                  return Container(
                    color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                      title: Text(
                        opt,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF0A2342),
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_rounded, color: Color(0xFF2563EB), size: 20)
                          : null,
                      onTap: () {
                        controller.selectAccountType(opt);
                        Navigator.of(ctx).pop();
                      },
                    ),
                  );
                }),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );

        if (isTablet) {
          final double horizontalMargin = rs.isLandscape ? 24.0 : 20.0;
          return Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1.0,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
              child: sheetChild,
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

  void _showNormalSideSheet(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (ctx) {
        final sheetChild = Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Normal side',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0A2342),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                ...AddLedgerAccountController.normalSideOptions.map((opt) {
                  final isSelected = controller.selectedNormalSide.value == opt;

                  return Container(
                    color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                      title: Text(
                        opt,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF0A2342),
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_rounded, color: Color(0xFF2563EB), size: 20)
                          : null,
                      onTap: () {
                        controller.selectNormalSide(opt);
                        Navigator.of(ctx).pop();
                      },
                    ),
                  );
                }),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );

        if (isTablet) {
          final double horizontalMargin = rs.isLandscape ? 24.0 : 20.0;
          return Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1.0,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalMargin),
              child: sheetChild,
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

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Scaffold(
      backgroundColor: colorsList.backgroundColor,

      // ============================================================
      // APP BAR (POLISHED DESIGN WITH CIRCULAR BACK BUTTON)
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
              color: colorsList.textColor,
            ),
          ),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add ledger account',
              style: TextStyle(
                fontFamily: 'Roboto',
                color: colorsList.textColor,
                fontSize: rs.sp(17),
                fontWeight: FontWeight.w600,
              ),
            ),
            const Text(
              'Create a custom account',
              style: TextStyle(
                fontFamily: 'Roboto',
                color: Color(0xFF64748B),
                fontSize: 11.5,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),

      // ============================================================
      // BODY (RESPONSIVE FULL WIDTH)
      // ============================================================
      body: SafeArea(
        child: ResponsivePage(
          maxWidth: rs.isPhone ? null : double.infinity,
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: rs.isPhone ? rs.pagePaddingH : 20.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ======================================================
                // ROW 1: CODE & ACCOUNT TYPE
                // ======================================================
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel(text: 'Code'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: controller.codeController,
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 12,
                              color: Color(0xFF0A2342),
                            ),
                            decoration: _inputDecoration('1200'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel(text: 'Account type'),
                          const SizedBox(height: 6),
                          Obx(
                            () => InkWell(
                              onTap: () => _showAccountTypeSheet(context),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: colorsList.borderColor),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      controller.selectedAccountType.value,
                                      style: const TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: 12,
                                        color: Color(0xFF0A2342),
                                      ),
                                    ),
                                    const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ======================================================
                // ROW 2: ACCOUNT NAME
                // ======================================================
                const _FieldLabel(text: 'Account name'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: controller.nameController,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 12,
                    color: Color(0xFF0A2342),
                  ),
                  decoration: _inputDecoration('Customer deposits'),
                ),

                const SizedBox(height: 16),

                // ======================================================
                // ROW 3: GERMAN NAME & ARABIC NAME
                // ======================================================
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel(text: 'German name (optional)'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: controller.germanNameController,
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 12,
                              color: Color(0xFF0A2342),
                            ),
                            decoration: _inputDecoration('Erhaltene Anzahlungen'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel(text: 'Arabic name (optional)'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: controller.arabicNameController,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 12,
                              color: Color(0xFF0A2342),
                            ),
                            decoration: _inputDecoration('دفعات العملاء المقدمة'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ======================================================
                // ROW 4: NORMAL SIDE & CURRENCY
                // ======================================================
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel(text: 'Normal side'),
                          const SizedBox(height: 6),
                          Obx(
                            () => InkWell(
                              onTap: () => _showNormalSideSheet(context),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: colorsList.borderColor),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      controller.selectedNormalSide.value,
                                      style: const TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: 12,
                                        color: Color(0xFF0A2342),
                                      ),
                                    ),
                                    const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _FieldLabel(text: 'Currency'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: controller.currencyController,
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 12,
                              color: Color(0xFF0A2342),
                            ),
                            decoration: _inputDecoration('EUR'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ======================================================
                // CHECKBOX: ACCOUNT IS ACTIVE
                // ======================================================
                Obx(
                  () => CheckboxListTile(
                    value: controller.isActive.value,
                    onChanged: (val) => controller.isActive.value = val ?? false,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: const Color(0xFF063C70),
                    title: const Text(
                      'Account is active',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 12,
                        color: Color(0xFF0A2342),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ======================================================
                // BOTTOM ACTION BUTTONS (CANCEL & CREATE ACCOUNT)
                // ======================================================
                Obx(() {
                  final isSubmitting = controller.isSubmitting.value;

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: isSubmitting ? null : () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF334155),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: isSubmitting ? null : controller.createAccount,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF063C70),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Create account',
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                      ),
                    ],
                  );
                }),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'Roboto',
        color: Color(0xFF94A3B8),
        fontSize: 12,
        fontWeight: FontWeight.normal,
      ),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: colorsList.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: colorsList.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.2),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 12,
        color: Color(0xFF475569),
        fontWeight: FontWeight.w500,
      ),
    );
  }
}