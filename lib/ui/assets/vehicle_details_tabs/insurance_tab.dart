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
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ResponsiveSheetBody(
        padding: EdgeInsets.zero,
        child: Container(
          decoration: BoxDecoration(
            color: colorsList.colorWhite,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: LogInsuranceSheet(controller: controller),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteInsurance(
      BuildContext context,
      VehicleInsurance policy,
      ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => ResponsiveDialogBody(
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Delete Insurance Policy'),
          content: Text(
            'Are you sure you want to delete this insurance policy (${policy.titleLabel})?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorsList.red,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await controller.deleteInsurancePolicy(policy);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = designWidth(context);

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
            width * 0.04,
            width * 0.035,
            width * 0.04,
            width * 0.08,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Insurance Policies',
                        style: TextStyle(
                          color: colorsList.primaryText,
                          fontSize: width.fontSizeW(0.036),
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      SizedBox(height: width * 0.008),
                      Text(
                        '${policies.length} polic${policies.length == 1 ? 'y' : 'ies'}',
                        style: TextStyle(
                          color: colorsList.secondaryText,
                          fontSize: width.fontSizeW(0.028),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openAddPolicy(context),
                  icon: Icon(
                    Icons.verified_user_outlined,
                    size: width * 0.045,
                    color: colorsList.colorButton,
                  ),
                  label: Text(
                    'Add Policy',
                    style: TextStyle(
                      color: colorsList.colorButton,
                      fontWeight: FontWeight.normal,
                      fontSize: width.fontSizeW(0.03),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: width * 0.02),
            if (policies.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: width * 0.12),
                child: const EmptyState(
                  icon: Icons.health_and_safety_outlined,
                  message: 'No insurance records',
                ),
              )
            else
              ...policies.map((policy) {
                return Padding(
                  padding: EdgeInsets.only(bottom: width * 0.03),
                  child: ListCard(
                    title: policy.titleLabel,
                    subtitle: [
                      if (policy.policyNumber?.trim().isNotEmpty == true)
                        policy.policyNumber!,
                      '${controller.formatDate(policy.startDate)} → ${controller.formatDate(policy.endDate)}',
                    ].join(' · '),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          controller.formatMoney(policy.premium),
                          style: TextStyle(
                            color: colorsList.primaryText,
                            fontSize: width.fontSizeW(0.032),
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          onPressed: () => _confirmDeleteInsurance(context, policy),
                          tooltip: 'Delete insurance policy',
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            color: colorsList.red,
                            size: width * 0.05,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      );
    });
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
    final width = designWidth(context);
    final bottomInset =
        MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom;
    final currency = widget.controller.currencySymbol.trim();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        width * 0.045,
        width * 0.035,
        width * 0.045,
        width * 0.04 + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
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
                        color: colorsList.primaryText,
                        fontSize: width.fontSizeW(0.042),
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _close(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: colorsList.iconColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: width * 0.02),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(width * 0.04),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colorsList.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel(text: 'Provider', required: true),
                    SizedBox(height: width * 0.015),
                    TextFormField(
                      controller: _providerController,
                      textCapitalization: TextCapitalization.words,
                      decoration: sheetInputDecoration(width),
                      validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    SizedBox(height: width * 0.03),
                    const FieldLabel(text: 'Policy Number'),
                    SizedBox(height: width * 0.015),
                    TextFormField(
                      controller: _policyController,
                      decoration: sheetInputDecoration(width),
                    ),
                    SizedBox(height: width * 0.03),
                    FieldLabel(
                      text: 'Premium Cost ($currency)',
                      required: true,
                    ),
                    SizedBox(height: width * 0.015),
                    TextFormField(
                      controller: _costController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: sheetInputDecoration(width),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Required';
                        if (double.tryParse(v.trim()) == null) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: width * 0.03),
                    const FieldLabel(text: 'Start Date', required: true),
                    SizedBox(height: width * 0.015),
                    DateField(
                      label: _fmt(_startDate),
                      onTap: _pickStart,
                      width: width,
                    ),
                    SizedBox(height: width * 0.03),
                    const FieldLabel(text: 'End Date'),
                    SizedBox(height: width * 0.015),
                    DateField(
                      label: _endDate == null ? 'Select date' : _fmt(_endDate!),
                      onTap: _pickEnd,
                      width: width,
                      muted: _endDate == null,
                    ),
                  ],
                ),
              ),
              SizedBox(height: width * 0.035),
              SheetActions(
                isSubmitting: _isSubmitting,
                onCancel: () => _close(),
                onSave: _save,
                saveLabel: 'Save',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
