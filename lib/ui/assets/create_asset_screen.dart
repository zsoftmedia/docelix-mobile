import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/controllers/create_asset_controller.dart';
import 'package:docelix_mobileapp/models/asset_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class CreateAssetScreen extends StatelessWidget {
  const CreateAssetScreen({super.key});

  static const Color _navyText = Color(0xFF0A2342);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CreateAssetController());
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
        title: Text(
          'Add New Asset',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: _navyText,
            fontSize: rs.sp(18),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ==========================================================
      // BODY (RESPONSIVE FULL WIDTH)
      // ==========================================================
      body: Obx(() {
        if (controller.isLoadingMeta.value &&
            controller.categories.isEmpty &&
            controller.accounts.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return ResponsivePage(
          maxWidth: rs.isPhone ? null : double.infinity,
          padding: EdgeInsets.zero,
          child: Form(
            key: controller.formKey,
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: rs.pagePaddingH,
                vertical: rs.s(16),
              ),
              children: [
                _SectionCard(
                  title: 'General Information',
                  children: [
                    const _FieldLabel(text: 'Asset Name', required: true),
                    _NameField(controller: controller),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Category'),
                              _DropdownField<int?>(
                                value: controller.selectedCategoryId.value,
                                hint: 'Select category',
                                items: [
                                  const DropdownMenuItem<int?>(
                                    value: null,
                                    child: Text('None', style: TextStyle(fontFamily: 'Roboto', fontSize: 13)),
                                  ),
                                  ...controller.categories.map(
                                    (category) => DropdownMenuItem<int?>(
                                      value: category.id,
                                      child: Text(
                                        category.name,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontFamily: 'Roboto', fontSize: 13),
                                      ),
                                    ),
                                  ),
                                ],
                                onChanged: (value) =>
                                    controller.selectedCategoryId.value = value,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Status'),
                              _DropdownField<String>(
                                value: controller.status.value,
                                items: CreateAssetController.statusOptions
                                    .map(
                                      (status) => DropdownMenuItem<String>(
                                        value: status,
                                        child: Text(status, style: const TextStyle(fontFamily: 'Roboto', fontSize: 13)),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    controller.status.value = value;
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel(text: 'Asset Number'),
                    _InputField(
                      controller: controller.assetNumberController,
                      hint: 'e.g. AST-2026-0001',
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Leave blank to auto-generate',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Financial Details',
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(
                                text: 'Purchase Date',
                                required: true,
                              ),
                              InkWell(
                                onTap: () =>
                                    controller.pickPurchaseDate(context),
                                borderRadius: BorderRadius.circular(10),
                                child: InputDecorator(
                                  decoration: _inputDecoration(),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          DateFormat('dd/MM/yyyy').format(
                                            controller.purchaseDate.value,
                                          ),
                                          style: const TextStyle(
                                            fontFamily: 'Roboto',
                                            color: _navyText,
                                            fontWeight: FontWeight.normal,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 16,
                                        color: Color(0xFF64748B),
                                      ),
                                    ],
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
                              _FieldLabel(
                                text:
                                    'Purchase Price (${controller.currencySymbol.trim()})',
                                required: true,
                              ),
                              _InputField(
                                controller: controller.purchasePriceController,
                                hint: '0.00',
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9.]'),
                                  ),
                                ],
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  if (double.tryParse(value.trim()) == null) {
                                    return 'Invalid';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel(text: 'Ledger Account', required: true),
                    _LedgerAccountField(controller: controller),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldLabel(
                                text:
                                    'Current Book Value (${controller.currencySymbol.trim()})',
                              ),
                              _InputField(
                                controller: controller.bookValueController,
                                hint: 'Optional',
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9.]'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Defaults to purchase price if left empty',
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Useful Life (Years)'),
                              _InputField(
                                controller: controller.usefulLifeController,
                                hint: 'e.g. 5',
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Official recommendation from Depreciation Engine',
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
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Annual Rate (%)'),
                              _InputField(
                                controller: controller.annualRateController,
                                hint: 'e.g. 33.33',
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9.]'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Auto-filled from Depreciation Engine',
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Depreciation Method'),
                              _DropdownField<String>(
                                value: controller.depreciationMethod.value,
                                items: CreateAssetController
                                    .depreciationMethodOptions
                                    .map(
                                      (method) => DropdownMenuItem<String>(
                                        value: method,
                                        child: Text(
                                          method == 'Linear'
                                              ? 'Linear (Straight Line)'
                                              : method,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontFamily: 'Roboto', fontSize: 13),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    controller.depreciationMethod.value = value;
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _LiveTaxCard(controller: controller),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Additional Details',
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Supplier'),
                              _InputField(
                                controller: controller.supplierController,
                                hint: 'Supplier name',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Serial Number'),
                              _InputField(
                                controller: controller.serialController,
                                hint: 'Serial number',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Location'),
                              _InputField(
                                controller: controller.locationController,
                                hint: 'Location',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel(text: 'Ownership Type'),
                              _DropdownField<String>(
                                value: controller.ownershipType.value,
                                items: CreateAssetController.ownershipOptions
                                    .map(
                                      (type) => DropdownMenuItem<String>(
                                        value: type,
                                        child: Text(type, style: const TextStyle(fontFamily: 'Roboto', fontSize: 13)),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    controller.ownershipType.value = value;
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel(text: 'Notes'),
                    _InputField(
                      controller: controller.notesController,
                      hint: 'Optional notes',
                      maxLines: 4,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: controller.isSubmitting.value
                            ? null
                            : Get.back,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: controller.isSubmitting.value
                            ? null
                            : () async {
                                final created = await controller.submit();
                                if (!created) return;
                                Get.back(result: true);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorsList.colorButton,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 48),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: controller.isSubmitting.value
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Create Asset',
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField({required this.controller});

  final CreateAssetController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: controller.nameController,
          onChanged: controller.onNameChanged,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Asset name is required';
            }
            return null;
          },
          decoration: _inputDecoration(
            hint: 'Start typing to search AI suggestions',
          ),
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: Color(0xFF0A2342),
            fontWeight: FontWeight.normal,
            fontSize: 13,
          ),
        ),
        Obx(() {
          if (!controller.isSearchingAi.value &&
              controller.suggestions.isEmpty) {
            return const SizedBox.shrink();
          }

          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: controller.isSearchingAi.value
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 16,
                          color: Color(0xFFF59E0B),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'AI is searching for matches...',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: Color(0xFF2563EB),
                            fontSize: 12,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: controller.suggestions
                        .map(
                          (suggestion) => _SuggestionTile(
                            suggestion: suggestion,
                            onTap: () =>
                                controller.selectSuggestion(suggestion),
                          ),
                        )
                        .toList(),
                  ),
          );
        }),
      ],
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({required this.suggestion, required this.onTap});

  final DepreciationSuggestion suggestion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              suggestion.assetName,
              style: const TextStyle(
                fontFamily: 'Roboto',
                color: Color(0xFF0A2342),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 14,
                  color: Color(0xFF12B886),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    [
                      if (suggestion.isIndustryMatch)
                        'Recommended for your Industry',
                      if (suggestion.usefulLifeYears != null)
                        '${suggestion.usefulLifeYears} Years Useful Life',
                    ].join(' • '),
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: FontWeight.normal,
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
}

class _LiveTaxCard extends StatelessWidget {
  const _LiveTaxCard({required this.controller});

  final CreateAssetController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final show =
          controller.purchasePrice.value > 0 &&
          (controller.annualRate.value > 0 ||
              controller.usefulLifeYears.value > 0);

      if (!show) return const SizedBox.shrink();

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFBFDBFE)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.calculate_outlined,
                  size: 18,
                  color: Color(0xFF2563EB),
                ),
                SizedBox(width: 8),
                Text(
                  'Live Tax Return Calculation',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: Color(0xFF0A2342),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _TaxStat(
                    label: 'Full Year Write-off',
                    value: controller.formatMoney(controller.fullYearWriteOff),
                  ),
                ),
                Expanded(
                  child: _TaxStat(
                    label:
                        'Tax Return ${controller.purchaseDate.value.year} (Pro-rata)',
                    value: controller.formatMoney(controller.taxReturnProRata),
                    valueColor: const Color(0xFF12B886),
                    subtitle:
                        '${controller.monthsActiveThisYear} months active',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _TaxStat(
              label: 'Remaining Useful Life',
              value: controller.remainingUsefulLife == null
                  ? '—'
                  : '${controller.remainingUsefulLife} Years',
              subtitle: controller.depreciationEndYear == null
                  ? null
                  : 'Ends in ${controller.depreciationEndYear}',
            ),
          ],
        ),
      );
    });
  }
}

class _TaxStat extends StatelessWidget {
  const _TaxStat({
    required this.label,
    required this.value,
    this.subtitle,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? subtitle;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: Color(0xFF64748B),
            fontSize: 11,
            fontWeight: FontWeight.normal,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Roboto',
            color: valueColor ?? const Color(0xFF0A2342),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFF94A3B8),
              fontSize: 11,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFF0A2342),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: Color(0xFF475569),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          children: [
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: Color(0xFFDC2626),
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      maxLines: maxLines,
      decoration: _inputDecoration(hint: hint),
      style: const TextStyle(
        fontFamily: 'Roboto',
        color: Color(0xFF0A2342),
        fontWeight: FontWeight.normal,
        fontSize: 13,
      ),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.validator,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final String? Function(T?)? validator;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      key: ValueKey(value),
      initialValue: value,
      isExpanded: true,
      items: items,
      onChanged: onChanged,
      validator: validator,
      decoration: _inputDecoration(hint: hint),
      style: const TextStyle(
        fontFamily: 'Roboto',
        color: Color(0xFF0A2342),
        fontWeight: FontWeight.normal,
        fontSize: 13,
      ),
    );
  }
}

class _LedgerAccountField extends StatelessWidget {
  const _LedgerAccountField({required this.controller});

  final CreateAssetController controller;

  Future<void> _openSheet(BuildContext context) async {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    final selectedId = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (_) {
        final sheetChild = _LedgerAccountSheet(
          accounts: controller.accounts.toList(),
          selectedId: controller.selectedAccountId.value,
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

        return sheetChild;
      },
    );

    if (selectedId != null) {
      controller.selectedAccountId.value = selectedId;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<int?>(
      validator: (_) {
        if (controller.selectedAccountId.value == null) {
          return 'Please select a ledger account';
        }
        return null;
      },
      builder: (field) {
        return Obx(() {
          final account = controller.selectedAccount;
          final hasValue = account != null;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    await _openSheet(context);
                    field.didChange(controller.selectedAccountId.value);
                    field.validate();
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Ink(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: field.hasError
                            ? const Color(0xFFDC2626)
                            : colorsList.borderColor,
                        width: field.hasError ? 1.2 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: hasValue
                                ? const Color(0xFFEFF6FF)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.account_balance_outlined,
                            size: 18,
                            color: hasValue
                                ? const Color(0xFF2563EB)
                                : const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hasValue && account.code.isNotEmpty) ...[
                                Text(
                                  account.code,
                                  style: const TextStyle(
                                    fontFamily: 'Roboto',
                                    color: Color(0xFF2563EB),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  account.name.isNotEmpty
                                      ? account.name
                                      : account.displayLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Roboto',
                                    color: Color(0xFF0A2342),
                                    fontSize: 13,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ] else
                                const Text(
                                  'Select ledger account',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    color: Color(0xFF94A3B8),
                                    fontSize: 13,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF64748B),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (field.hasError) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    field.errorText ?? '',
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFFDC2626),
                      fontSize: 11,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ],
          );
        });
      },
    );
  }
}

class _LedgerAccountSheet extends StatefulWidget {
  const _LedgerAccountSheet({required this.accounts, required this.selectedId});

  final List<LedgerAccount> accounts;
  final int? selectedId;

  @override
  State<_LedgerAccountSheet> createState() => _LedgerAccountSheetState();
}

class _LedgerAccountSheetState extends State<_LedgerAccountSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LedgerAccount> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.accounts;
    return widget.accounts.where((account) {
      return account.code.toLowerCase().contains(q) ||
          account.name.toLowerCase().contains(q) ||
          account.displayLabel.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final accounts = _filtered;

    final sheetContent = Container(
      constraints: BoxConstraints(maxHeight: rs.height * 0.78),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD7DDE5),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ledger Account',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: Color(0xFF0A2342),
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.accounts.length} account${widget.accounts.length == 1 ? '' : 's'} available',
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              color: Color(0xFF64748B),
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    autofocus: widget.accounts.length > 8,
                    onChanged: (value) => setState(() => _query = value),
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 13,
                      color: Color(0xFF0A2342),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search by code or name...',
                      hintStyle: const TextStyle(
                        fontFamily: 'Roboto',
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF94A3B8),
                        size: 20,
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(
                                Icons.clear_rounded,
                                size: 18,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: accounts.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 40,
                              color: Color(0xFF94A3B8),
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No matching ledger accounts',
                              textAlign: TextAlign.center,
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
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.fromLTRB(
                          18,
                          4,
                          18,
                          16 + MediaQuery.paddingOf(context).bottom,
                        ),
                        itemCount: accounts.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final account = accounts[index];
                          final selected = account.id == widget.selectedId;

                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => Navigator.pop(context, account.id),
                              borderRadius: BorderRadius.circular(12),
                              child: Ink(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFFEFF6FF)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFFBFDBFE)
                                        : const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? const Color(0xFF2563EB)
                                            : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        account.code.isNotEmpty
                                            ? account.code
                                            : '#${account.id}',
                                        style: TextStyle(
                                          fontFamily: 'Roboto',
                                          color: selected
                                              ? Colors.white
                                              : const Color(0xFF0A2342),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        account.name.isNotEmpty
                                            ? account.name
                                            : account.displayLabel,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Roboto',
                                          color: Color(0xFF0A2342),
                                          fontSize: 13,
                                          fontWeight: FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                    if (selected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: Color(0xFF2563EB),
                                        size: 20,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      );

    if (isTablet) {
      return sheetContent;
    }

    return ResponsiveSheetBody(
      padding: EdgeInsets.zero,
      child: sheetContent,
    );
  }
}

InputDecoration _inputDecoration({String? hint}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      fontFamily: 'Roboto',
      color: Color(0xFF94A3B8),
      fontSize: 13,
      fontWeight: FontWeight.normal,
    ),
    filled: true,
    fillColor: Colors.white,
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
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFDC2626)),
    ),
  );
}