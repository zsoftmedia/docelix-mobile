import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/controllers/vehicle_details_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/vehicle_model.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/vehicle_details_widgets.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class InsuranceTab extends StatelessWidget {
  const InsuranceTab({super.key, required this.controller});

  final VehicleDetailsController controller;

  Future<void> _openAddPolicy(BuildContext context) async {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (_) {
        final sheetChild = Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: LogInsuranceSheet(controller: controller),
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

  Future<void> _confirmDeleteInsurance(
    BuildContext context,
    VehicleInsurance policy,
  ) async {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => ResponsiveDialogBody(
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.all(isTablet ? 24 : 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Delete Insurance Policy',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(16) : rs.sp(16),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0A2342),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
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
                const SizedBox(height: 14),
                Text(
                  'Are you sure you want to delete this insurance policy (${policy.titleLabel})?',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                    fontWeight: FontWeight.normal,
                    color: const Color(0xFF475569),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(90, 40),
                        foregroundColor: const Color(0xFF334155),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(100, 40),
                        backgroundColor: colorsList.red,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Delete',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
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

    if (confirmed == true) {
      await controller.deleteInsurancePolicy(policy);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Obx(() {
      if (controller.isLoadingInsurance.value &&
          controller.insurancePolicies.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final policies = controller.insurancePolicies;

      return RefreshIndicator(
        onRefresh: controller.loadInsurance,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            isTablet ? rs.s(20) : rs.s(16),
            isTablet ? rs.s(16) : rs.s(12),
            isTablet ? rs.s(20) : rs.s(16),
            rs.s(32),
          ),
          children: [
            // HEADER ROW
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Insurance Policies',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: const Color(0xFF0A2342),
                          fontSize: isTablet ? rs.sp(15) : rs.sp(15),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${policies.length} polic${policies.length == 1 ? 'y' : 'ies'}',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: const Color(0xFF64748B),
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openAddPolicy(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorsList.colorButton,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      horizontal: isTablet ? 18 : 14,
                      vertical: isTablet ? 12 : 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: Icon(
                    Icons.verified_user_outlined,
                    size: isTablet ? 20 : 18,
                  ),
                  label: Text(
                    'Add Policy',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isTablet ? 18 : 14),

            if (policies.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: isTablet ? 24 : 16),
                child: EmptyState(
                  icon: Icons.health_and_safety_outlined,
                  message: 'No insurance records',
                ),
              )
            else ...[
              if (isTablet)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: rs.isLandscape ? 3 : 2,
                    childAspectRatio: rs.isLandscape ? 2.8 : 2.5,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: policies.length,
                  itemBuilder: (context, index) {
                    final policy = policies[index];
                    return InsuranceCard(
                      policy: policy,
                      controller: controller,
                      onDeleteTap: () =>
                          _confirmDeleteInsurance(context, policy),
                    );
                  },
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: policies.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final policy = policies[index];
                    return InsuranceCard(
                      policy: policy,
                      controller: controller,
                      onDeleteTap: () =>
                          _confirmDeleteInsurance(context, policy),
                    );
                  },
                ),
            ],
          ],
        ),
      );
    });
  }
}

class InsuranceCard extends StatelessWidget {
  const InsuranceCard({
    super.key,
    required this.policy,
    required this.controller,
    required this.onDeleteTap,
  });

  final VehicleInsurance policy;
  final VehicleDetailsController controller;
  final VoidCallback onDeleteTap;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    final subtitle = [
      if (policy.policyNumber?.trim().isNotEmpty == true) policy.policyNumber!,
      '${controller.formatDate(policy.startDate)} → ${controller.formatDate(policy.endDate)}',
    ].join(' · ');

    return Container(
      padding: EdgeInsets.all(isTablet ? 16 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.verified_user_outlined,
              size: isTablet ? 22 : 20,
              color: colorsList.iconColor,
            ),
          ),
          SizedBox(width: isTablet ? 12 : 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  policy.titleLabel,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: const Color(0xFF0A2342),
                    fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: const Color(0xFF64748B),
                    fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                controller.formatMoney(policy.premium),
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: const Color(0xFF0A2342),
                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                onPressed: onDeleteTap,
                tooltip: 'Delete insurance policy',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: colorsList.red,
                  size: isTablet ? 20 : 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LogInsuranceSheet extends StatefulWidget {
  const LogInsuranceSheet({super.key, required this.controller});

  final VehicleDetailsController controller;

  @override
  State<LogInsuranceSheet> createState() => _LogInsuranceSheetState();
}

class _LogInsuranceSheetState extends State<LogInsuranceSheet> {
  final _formKey = GlobalKey<FormState>();
  final _providerController = TextEditingController();
  final _policyController = TextEditingController();
  final _costController = TextEditingController();

  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _providerController.dispose();
    _policyController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _close([bool saved = false]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (!mounted) return;
    Navigator.of(context).pop(saved);
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _pickEnd() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate.add(const Duration(days: 30)),
      firstDate: _startDate,
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _endDate = picked);
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final cost = double.tryParse(_costController.text.trim());
    if (cost == null) {
      AppSnackbar.error(
        title: 'Invalid cost',
        message: 'Enter a valid premium cost.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final ok = await widget.controller.createInsurancePolicy(
      provider: _providerController.text,
      policyNumber: _policyController.text,
      cost: cost,
      startDate: _startDate,
      endDate: _endDate,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (ok) await _close(true);
  }

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom +
        MediaQuery.of(context).padding.bottom;
    final currency = widget.controller.currencySymbol.trim();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isTablet ? rs.s(24) : rs.s(18),
        isTablet ? rs.s(20) : rs.s(16),
        isTablet ? rs.s(24) : rs.s(18),
        rs.s(18) + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Log Insurance Policy',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: const Color(0xFF0A2342),
                        fontSize: isTablet ? rs.sp(16) : rs.sp(16),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _close(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: colorsList.iconColor,
                      size: isTablet ? 22 : 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isTablet ? 18 : 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel(text: 'Provider', required: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _providerController,
                      textCapitalization: TextCapitalization.words,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        color: const Color(0xFF0A2342),
                      ),
                      decoration: _inputDecoration(context,
                          hint: 'e.g. Allianz Insurance'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    const FieldLabel(text: 'Policy Number'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _policyController,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        color: const Color(0xFF0A2342),
                      ),
                      decoration: _inputDecoration(context,
                          hint: 'e.g. POL-12345678'),
                    ),
                    const SizedBox(height: 12),
                    FieldLabel(
                      text: currency.isNotEmpty
                          ? 'Premium Cost ($currency)'
                          : 'Premium Cost',
                      required: true,
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _costController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        color: const Color(0xFF0A2342),
                      ),
                      decoration: _inputDecoration(context,
                          hint: 'e.g. 500.00'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Required';
                        if (double.tryParse(v.trim()) == null) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    const FieldLabel(text: 'Start Date', required: true),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _pickStart,
                      borderRadius: BorderRadius.circular(10),
                      child: InputDecorator(
                        decoration: _inputDecoration(context),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _fmt(_startDate),
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  color: const Color(0xFF0A2342),
                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.calendar_month_outlined,
                              size: 18,
                              color: colorsList.iconColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const FieldLabel(text: 'End Date'),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _pickEnd,
                      borderRadius: BorderRadius.circular(10),
                      child: InputDecorator(
                        decoration: _inputDecoration(context),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _endDate == null
                                    ? 'Select date'
                                    : _fmt(_endDate!),
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  color: _endDate != null
                                      ? const Color(0xFF0A2342)
                                      : const Color(0xFF94A3B8),
                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.calendar_month_outlined,
                              size: 18,
                              color: colorsList.iconColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting ? null : () => _close(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF334155),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 14 : 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorsList.colorButton,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 14 : 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Save',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                fontWeight: FontWeight.w500,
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
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    String? hint,
    Widget? suffixIcon,
  }) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontFamily: 'Roboto',
        color: colorsList.textHintColor,
        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
        fontWeight: FontWeight.normal,
      ),
      suffixIcon: suffixIcon,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(
        horizontal: isTablet ? 14 : 12,
        vertical: isTablet ? 12 : 10,
      ),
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
        borderSide: const BorderSide(color: colorsList.colorButton, width: 1.2),
      ),
    );
  }
}
