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
          child: AssignDriverSheet(controller: controller),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context,
      VehicleDriverAssignment assignment,
      ) async {
    final name = assignment.driverName?.trim().isNotEmpty == true
        ? assignment.driverName!
        : 'this driver';

    final confirmed = await Get.dialog<bool>(
      ResponsiveDialogBody(
        child: AlertDialog(
          title: const Text('Remove assignment'),
          content: Text('Remove $name from this vehicle?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              style: TextButton.styleFrom(foregroundColor: colorsList.red),
              child: const Text('Remove'),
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
    final width = designWidth(context);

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
                        'Assigned Drivers',
                        style: TextStyle(
                          color: colorsList.primaryText,
                          fontSize: width.fontSizeW(0.036),
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      SizedBox(height: width * 0.008),
                      Text(
                        countLabel,
                        style: TextStyle(
                          color: colorsList.secondaryText,
                          fontSize: width.fontSizeW(0.028),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openAssignDriver(context),
                  icon: Icon(
                    Icons.add_rounded,
                    size: width * 0.045,
                    color: colorsList.colorButton,
                  ),
                  label: Text(
                    'Assign Driver',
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
            if (assignments.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: width * 0.12),
                child: const EmptyState(
                  icon: Icons.person_outline_rounded,
                  message: 'No driver assignments',
                ),
              )
            else
              ...assignments.map((assignment) {
                final name = assignment.driverName?.trim().isNotEmpty == true
                    ? assignment.driverName!
                    : 'Driver #${assignment.driverId ?? assignment.id}';

                return Padding(
                  padding: EdgeInsets.only(bottom: width * 0.03),
                  child: DriverAssignmentCard(
                    name: name,
                    assignedAt: controller.formatDate(
                      assignment.assignedAt ?? assignment.startDate,
                    ),
                    isPrimary: assignment.isPrimary,
                    onDelete: controller.isDeletingAssignment.value
                        ? null
                        : () => _confirmDelete(context, assignment),
                  ),
                );
              }),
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
    final width = designWidth(context);

    return Container(
      padding: EdgeInsets.all(width * 0.035),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorsList.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: width * 0.1,
            height: width * 0.1,
            decoration: BoxDecoration(
              color: colorsList.colorBoxDecoration,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              Icons.person_outline_rounded,
              color: colorsList.colorButton,
              size: width * 0.05,
            ),
          ),
          SizedBox(width: width * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: colorsList.primaryText,
                    fontSize: width.fontSizeW(0.034),
                    fontWeight: FontWeight.normal,
                  ),
                ),
                SizedBox(height: width * 0.01),
                Wrap(
                  spacing: width * 0.02,
                  runSpacing: width * 0.01,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (isPrimary)
                      MiniChip(
                        label: 'Primary',
                        color: colorsList.colorButton,
                      ),
                    Text(
                      'Assigned $assignedAt',
                      style: TextStyle(
                        color: colorsList.secondaryText,
                        fontSize: width.fontSizeW(0.026),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: 'Remove',
            icon: Icon(
              Icons.delete_outline_rounded,
              color: colorsList.red,
              size: width * 0.055,
            ),
          ),
        ],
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
          message: 'Choose an existing driver to assign.');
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
    final width = designWidth(context);
    final bottomInset =
        MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom;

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
                      'Assign Driver',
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
                padding: EdgeInsets.all(width * 0.01),
                decoration: BoxDecoration(
                  color: colorsList.colorBoxDecoration,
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
              SizedBox(height: width * 0.035),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(width * 0.04),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colorsList.borderColor),
                ),
                child: _createNew
                    ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: 'Driver Name',
                        style: TextStyle(
                          color: colorsList.secondaryText,
                          fontSize: width.fontSizeW(0.03),
                          fontWeight: FontWeight.normal,
                        ),
                        children: const [
                          TextSpan(
                            text: '*',
                            style: TextStyle(color: Color(0xFFDC2626)),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: width * 0.02),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: 'e.g. John Doe',
                        hintStyle: TextStyle(
                          color: colorsList.mutedTextColor,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: colorsList.borderColor,
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: width * 0.035,
                          vertical: width * 0.03,
                        ),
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
                        color: colorsList.secondaryText,
                        fontSize: width.fontSizeW(0.032),
                      ),
                    );
                  }

                  return DropdownButtonFormField<int>(
                    initialValue:
                    companyDrivers.any(
                          (d) => d.id == _selectedDriverId,
                    )
                        ? _selectedDriverId
                        : null,
                    decoration: InputDecoration(
                      labelText: 'Driver',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: colorsList.borderColor,
                        ),
                      ),
                    ),
                    items: companyDrivers.map((d) {
                      final alreadyOnVehicle = assignedIds.contains(d.id);
                      return DropdownMenuItem<int>(
                        value: d.id,
                        enabled: !alreadyOnVehicle,
                        child: Text(
                          alreadyOnVehicle
                              ? '${d.name} (already assigned)'
                              : d.name,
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
              SizedBox(height: width * 0.025),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Primary driver',
                  style: TextStyle(
                    color: colorsList.primaryText,
                    fontSize: width.fontSizeW(0.033),
                    fontWeight: FontWeight.normal,
                  ),
                ),
                value: _isPrimary,
                activeThumbColor: colorsList.colorButton,
                onChanged: (value) => setState(() => _isPrimary = value),
              ),
              SizedBox(height: width * 0.03),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting ? null : () => _close(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorsList.primaryText,
                        side: BorderSide(color: colorsList.borderColor),
                        padding: EdgeInsets.symmetric(vertical: width * 0.035),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  SizedBox(width: width * 0.03),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorsList.colorButton,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: width * 0.035),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isSubmitting
                          ? SizedBox(
                        width: width * 0.05,
                        height: width * 0.05,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text(
                        'Assign Driver',
                        style: TextStyle(
                            fontWeight: FontWeight.normal),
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
    final width = designWidth(context);

    return Material(
      color: selected ? colorsList.colorButton : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: width * 0.028),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : colorsList.colorButton,
              fontSize: width.fontSizeW(0.03),
              fontWeight: FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
