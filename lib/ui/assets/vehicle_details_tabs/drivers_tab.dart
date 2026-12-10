import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/controllers/vehicle_details_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/vehicle_model.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/vehicle_details_widgets.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DriversTab extends StatelessWidget {
  const DriversTab({super.key, required this.controller});

  final VehicleDetailsController controller;

  Future<void> _openAssignDriver(BuildContext context) async {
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
          child: AssignDriverSheet(controller: controller),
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

  Future<void> _confirmDelete(
    BuildContext context,
    VehicleDriverAssignment assignment,
  ) async {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    final name = assignment.driverName?.trim().isNotEmpty == true
        ? assignment.driverName!
        : 'this driver';

    final confirmed = await Get.dialog<bool>(
      ResponsiveDialogBody(
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Remove assignment',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: isTablet ? rs.sp(16) : rs.sp(16),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0A2342),
            ),
          ),
          content: Text(
            'Remove $name from this vehicle?',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: isTablet ? rs.sp(12) : rs.sp(12),
              fontWeight: FontWeight.normal,
              color: const Color(0xFF475569),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorsList.red,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Remove',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await controller.deleteAssignment(assignment);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Obx(() {
      final assignments = controller.vehicle.value.vehicleDriverAssignments;
      final countLabel =
          '${assignments.length} driver${assignments.length == 1 ? '' : 's'}';

      return RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            controller.loadVehicle(),
            controller.loadDrivers(),
          ]);
        },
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
                        'Assigned Drivers',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: const Color(0xFF0A2342),
                          fontSize: isTablet ? rs.sp(16) : rs.sp(16),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        countLabel,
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
                  onPressed: () => _openAssignDriver(context),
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
                    Icons.add_rounded,
                    size: isTablet ? 20 : 18,
                  ),
                  label: Text(
                    'Assign Driver',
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

            // CONTENT: GRID FOR TABLET, LIST FOR MOBILE
            if (assignments.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: isTablet ? 24 : 16),
                child: EmptyState(
                  icon: Icons.person_outline_rounded,
                  message: 'No driver assignments',
                ),
              )
            else if (isTablet)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: rs.isLandscape ? 3 : 2,
                  childAspectRatio: rs.isLandscape ? 3.4 : 3.0,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: assignments.length,
                itemBuilder: (context, index) {
                  final assignment = assignments[index];
                  final name = assignment.driverName?.trim().isNotEmpty == true
                      ? assignment.driverName!
                      : 'Driver #${assignment.driverId ?? assignment.id}';

                  return DriverAssignmentCard(
                    name: name,
                    assignedAt: controller.formatDate(
                      assignment.assignedAt ?? assignment.startDate,
                    ),
                    isPrimary: assignment.isPrimary,
                    onDelete: controller.isDeletingAssignment.value
                        ? null
                        : () => _confirmDelete(context, assignment),
                  );
                },
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: assignments.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final assignment = assignments[index];
                  final name = assignment.driverName?.trim().isNotEmpty == true
                      ? assignment.driverName!
                      : 'Driver #${assignment.driverId ?? assignment.id}';

                  return DriverAssignmentCard(
                    name: name,
                    assignedAt: controller.formatDate(
                      assignment.assignedAt ?? assignment.startDate,
                    ),
                    isPrimary: assignment.isPrimary,
                    onDelete: controller.isDeletingAssignment.value
                        ? null
                        : () => _confirmDelete(context, assignment),
                  );
                },
              ),
          ],
        ),
      );
    });
  }
}

class DriverAssignmentCard extends StatelessWidget {
  const DriverAssignmentCard({
    super.key,
    required this.name,
    required this.assignedAt,
    required this.isPrimary,
    required this.onDelete,
  });

  final String name;
  final String assignedAt;
  final bool isPrimary;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Container(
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
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 16 : 14),
        child: Row(
          children: [
            Container(
              width: isTablet ? 48 : 42,
              height: isTablet ? 48 : 42,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.person_outline_rounded,
                color: colorsList.iconColor,
                size: isTablet ? 24 : 22,
              ),
            ),
            SizedBox(width: isTablet ? 14 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: const Color(0xFF0A2342),
                      fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (isPrimary)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Primary',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: colorsList.colorButton,
                              fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ),
                      Text(
                        'Assigned $assignedAt',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: const Color(0xFF64748B),
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDelete,
              tooltip: 'Remove assignment',
              icon: Icon(
                Icons.delete_outline_rounded,
                color: colorsList.red,
                size: isTablet ? 22 : 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AssignDriverSheet extends StatefulWidget {
  const AssignDriverSheet({super.key, required this.controller});

  final VehicleDetailsController controller;

  @override
  State<AssignDriverSheet> createState() => _AssignDriverSheetState();
}

class _AssignDriverSheetState extends State<AssignDriverSheet> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _createNew = true;
  int? _selectedDriverId;
  bool _isPrimary = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    widget.controller.loadDrivers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _close([bool saved = false]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (!mounted) return;
    Navigator.of(context).pop(saved);
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (_createNew) {
      if (!(_formKey.currentState?.validate() ?? false)) return;
    } else if (_selectedDriverId == null) {
      AppSnackbar.error(
        title: 'Select a driver',
        message: 'Choose an existing driver to assign.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final ok = await widget.controller.assignDriver(
      existingDriverId: _createNew ? null : _selectedDriverId,
      newDriverName: _createNew ? _nameController.text : null,
      isPrimary: _isPrimary,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (ok) await _close(true);
  }

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;
    final bottomInset =
        MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom;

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Assign Driver',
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
              SizedBox(height: isTablet ? 14 : 10),

              // MODE TOGGLE
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ModeChip(
                        label: 'Select Existing',
                        selected: !_createNew,
                        onTap: () => setState(() => _createNew = false),
                      ),
                    ),
                    Expanded(
                      child: ModeChip(
                        label: 'Create New',
                        selected: _createNew,
                        onTap: () => setState(() => _createNew = true),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isTablet ? 16 : 12),

              // FORM CARD
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isTablet ? 20 : 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: _createNew
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FormLabel(text: 'Driver Name', required: true),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                              color: const Color(0xFF0A2342),
                            ),
                            decoration: _customInputDecoration(
                              context,
                              hint: 'e.g. John Doe',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Driver name is required';
                              }
                              return null;
                            },
                          ),
                        ],
                      )
                    : Obx(() {
                        final assignedIds = widget
                            .controller
                            .vehicle
                            .value
                            .vehicleDriverAssignments
                            .map((a) => a.driverId)
                            .whereType<int>()
                            .toSet();
                        final companyDrivers = widget.controller.drivers;

                        if (widget.controller.isLoadingDrivers.value &&
                            companyDrivers.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (companyDrivers.isEmpty) {
                          return Text(
                            'No drivers in the company yet. Create a new one.',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: const Color(0xFF64748B),
                              fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                              fontWeight: FontWeight.normal,
                            ),
                          );
                        }

                        return DropdownButtonFormField<int>(
                          initialValue: companyDrivers.any(
                            (d) => d.id == _selectedDriverId,
                          )
                              ? _selectedDriverId
                              : null,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                            color: const Color(0xFF0A2342),
                          ),
                          decoration: _customInputDecoration(context),
                          items: companyDrivers.map((d) {
                            final alreadyOnVehicle = assignedIds.contains(d.id);
                            return DropdownMenuItem<int>(
                              value: d.id,
                              enabled: !alreadyOnVehicle,
                              child: Text(
                                alreadyOnVehicle
                                    ? '${d.name} (already assigned)'
                                    : d.name,
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null && assignedIds.contains(value)) {
                              return;
                            }
                            setState(() => _selectedDriverId = value);
                          },
                        );
                      }),
              ),
              SizedBox(height: isTablet ? 12 : 8),

              // PRIMARY TOGGLE
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Primary driver',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: const Color(0xFF0A2342),
                    fontSize: isTablet ? rs.sp(13) : rs.sp(12.5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                value: _isPrimary,
                activeThumbColor: colorsList.colorButton,
                onChanged: (value) => setState(() => _isPrimary = value),
              ),
              SizedBox(height: isTablet ? 18 : 14),

              // ACTIONS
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
                      onPressed: _isSubmitting ? null : _submit,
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
                              'Assign Driver',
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

  InputDecoration _customInputDecoration(BuildContext context, {String? hint}) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontFamily: 'Roboto',
        color: const Color(0xFF94A3B8),
        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
        fontWeight: FontWeight.normal,
      ),
      isDense: true,
      contentPadding: EdgeInsets.symmetric(
        horizontal: isTablet ? 14 : 12,
        vertical: isTablet ? 14 : 12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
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
}

class _FormLabel extends StatelessWidget {
  const _FormLabel({required this.text, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Text.rich(
      TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Roboto',
          color: const Color(0xFF334155),
          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
          fontWeight: FontWeight.w500,
        ),
        children: [
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Color(0xFFDC2626)),
            ),
        ],
      ),
    );
  }
}

class ModeChip extends StatelessWidget {
  const ModeChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Material(
      color: selected ? colorsList.colorButton : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: isTablet ? 10 : 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Roboto',
              color: selected ? Colors.white : colorsList.colorButton,
              fontSize: isTablet ? rs.sp(12) : rs.sp(12),
              fontWeight: FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
