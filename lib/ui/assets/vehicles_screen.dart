import 'package:docelix_mobileapp/controllers/vehicles_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/vehicle_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({super.key});

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  late final VehiclesController controller;

  static const Color _navyText = Color(0xFF0A2342);

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<VehiclesController>()) {
      Get.delete<VehiclesController>(force: true);
    }
    controller = Get.put(VehiclesController());
  }

  @override
  void dispose() {
    if (Get.isRegistered<VehiclesController>()) {
      Get.delete<VehiclesController>(force: true);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          'Vehicles & Logbook',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: _navyText,
            fontSize: rs.sp(18),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Get.toNamed('/FleetDashboardScreen'),
            icon: const Icon(
              Icons.bar_chart_rounded,
              size: 18,
              color: colorsList.textColor,
            ),
            label: const Text(
              'Dashboard',
              style: TextStyle(
                fontFamily: 'Roboto',
                color: colorsList.textColor,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddVehicleSheet(context),
        backgroundColor: colorsList.colorButton,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Add Vehicle',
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
      body: Column(
        children: [
          ResponsivePage(
            maxWidth: rs.isPhone ? null : double.infinity,
            padding: EdgeInsets.fromLTRB(
              rs.pagePaddingH,
              rs.s(12),
              rs.pagePaddingH,
              rs.s(8),
            ),
            child: _SearchHeader(controller: controller),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.vehicles.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final columns = rs.listColumns;
              final listPadding = EdgeInsets.fromLTRB(
                rs.pagePaddingH,
                0,
                rs.pagePaddingH,
                rs.s(96),
              );

              return RefreshIndicator(
                onRefresh: controller.refreshVehicles,
                child: controller.filteredVehicles.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: rs.s(120)),
                          ResponsivePage(
                            maxWidth: rs.isPhone ? null : double.infinity,
                            padding: EdgeInsets.zero,
                            child: _EmptyState(
                              hasSearch: controller.searchQuery.value.isNotEmpty,
                              onClear: controller.clearSearch,
                              onAdd: () => _openAddVehicleSheet(context),
                            ),
                          ),
                        ],
                      )
                    : ResponsivePage(
                        maxWidth: rs.isPhone ? null : double.infinity,
                        padding: EdgeInsets.zero,
                        child: columns > 1
                            ? GridView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: listPadding,
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: rs.s(12),
                                  mainAxisSpacing: rs.s(12),
                                  childAspectRatio: rs.isTablet
                                      ? (rs.isLandscape ? 1.75 : 1.82)
                                      : (rs.isLandscape ? 2.6 : 1.8),
                                ),
                                itemCount: controller.filteredVehicles.length,
                                itemBuilder: (context, index) {
                                  final vehicle = controller.filteredVehicles[index];
                                  return _VehicleCard(
                                    vehicle: vehicle,
                                    onTap: () => Get.toNamed(
                                      '/VehicleDetailsScreen',
                                      arguments: vehicle,
                                    ),
                                  );
                                },
                              )
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: listPadding,
                                itemCount: controller.filteredVehicles.length,
                                separatorBuilder: (context, index) => SizedBox(height: rs.s(12)),
                                itemBuilder: (context, index) {
                                  final vehicle = controller.filteredVehicles[index];
                                  return _VehicleCard(
                                    vehicle: vehicle,
                                    onTap: () => Get.toNamed(
                                      '/VehicleDetailsScreen',
                                      arguments: vehicle,
                                    ),
                                  );
                                },
                              ),
                      ),
              );
            }),
          ),
        ],
      ),
    );
  }

  void _openAddVehicleSheet(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (_) {
        final sheetChild = Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: _AddVehicleSheet(controller: controller),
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
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({required this.controller});

  final VehiclesController controller;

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
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Obx(
            () => Row(
              children: [
                Text(
                  '${controller.filteredVehicles.length} vehicle${controller.filteredVehicles.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: Color(0xFF0A2342),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                if (controller.isSearching.value)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else if (controller.searchQuery.value.isNotEmpty)
                  TextButton(
                    onPressed: controller.clearSearch,
                    child: const Text('Clear', style: TextStyle(
                        fontFamily: 'Roboto',
                        color: colorsList.textColor)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF94A3B8),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller.searchController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (value) {
                      controller.searchQuery.value = value;
                      controller.loadVehicles(showLoader: false);
                    },
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xFF0A2342),
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search by name, plate, brand...',
                      hintStyle: TextStyle(
                        fontFamily: 'Roboto',
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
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
        ],
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.onTap});

  final VehicleModel vehicle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: EdgeInsets.all(isTab ? 14 : rs.s(16)),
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
                          vehicle.name,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            color: const Color(0xFF0A2342),
                            fontSize: isTab ? 12 : rs.sp(12),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          vehicle.plateNumber?.isNotEmpty == true
                              ? vehicle.plateNumber!
                              : 'No plate',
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: vehicle.isActive
                          ? const Color(0xFF12B886).withValues(alpha: 0.12)
                          : const Color(0xFF64748B).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      vehicle.statusLabel,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: vehicle.isActive
                            ? const Color(0xFF12B886)
                            : const Color(0xFF64748B),
                        fontSize: isTab ? 10.5 : rs.sp(11),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Chip(
                    label: vehicle.typeLabel,
                    color: colorsList.textColor,
                  ),
                  _Chip(
                    label: vehicle.isInsured ? 'Insured' : 'Not insured',
                    color: vehicle.isInsured
                        ? const Color(0xFF12B886)
                        : const Color(0xFF64748B),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: isTab ? 8 : 10),
                child: const Divider(height: 1, color: Color(0xFFF1F5F9)),
              ),
              Row(
                children: [
                  Expanded(
                    child: _MetaBlock(
                      label: 'Brand / Model',
                      value: vehicle.brandModelLabel,
                    ),
                  ),
                  Expanded(
                    child: _MetaBlock(
                      label: 'Current KM',
                      value: vehicle.kmLabel,
                    ),
                  ),
                ],
              ),
              if (vehicle.year != null) ...[
                const SizedBox(height: 8),
                _MetaBlock(label: 'Year', value: '${vehicle.year}'),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Roboto',
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _MetaBlock extends StatelessWidget {
  const _MetaBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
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
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: Color(0xFF0A2342),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasSearch,
    required this.onClear,
    required this.onAdd,
  });

  final bool hasSearch;
  final VoidCallback onClear;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const Icon(
              Icons.directions_car_outlined,
              size: 50,
              color: Color(0xFFCBD5E1),
            ),
            const SizedBox(height: 16),
            Text(
              'No vehicles found',
              style: TextStyle(
                fontFamily: 'Roboto',
                color: const Color(0xFF0A2342),
                fontSize: rs.sp(16),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              hasSearch
                  ? 'No vehicles match your search.'
                  : 'Add your first vehicle to start tracking the fleet.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Roboto',
                color: const Color(0xFF64748B),
                fontSize: rs.sp(12),
                height: 1.4,
                fontWeight: FontWeight.normal,
              ),
            ),
            const SizedBox(height: 20),
            if (hasSearch)
              OutlinedButton(
                onPressed: onClear,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  side: const BorderSide(color: colorsList.borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Clear Search', style: TextStyle(
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w500)),
              )
            else
              ElevatedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Vehicle', style: TextStyle(
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w500)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorsList.colorButton,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(0, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddVehicleSheet extends StatefulWidget {
  const _AddVehicleSheet({required this.controller});

  final VehiclesController controller;

  @override
  State<_AddVehicleSheet> createState() => _AddVehicleSheetState();
}

class _AddVehicleSheetState extends State<_AddVehicleSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _plateController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController(text: '${DateTime.now().year}');
  final _vinController = TextEditingController();
  final _kmController = TextEditingController(text: '0');

  String _vehicleType = 'car';
  bool _isInsured = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _plateController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _vinController.dispose();
    _kmController.dispose();
    super.dispose();
  }

  Future<void> _close([bool saved = false]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (!mounted) return;
    Navigator.of(context).pop(saved);
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final ok = await widget.controller.createVehicle(
      name: _nameController.text,
      plateNumber: _plateController.text,
      vehicleType: _vehicleType,
      brand: _brandController.text,
      model: _modelController.text,
      year: int.tryParse(_yearController.text.trim()),
      vin: _vinController.text,
      currentKm: double.tryParse(_kmController.text.trim()) ?? 0,
      isInsured: _isInsured,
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
        isTablet ? rs.s(24) : 20,
        isTablet ? rs.s(20) : 16,
        isTablet ? rs.s(24) : 20,
        (isTablet ? rs.s(20) : 20) + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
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
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Add New Vehicle',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: Color(0xFF0A2342),
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _isSubmitting ? null : () => _close(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Vehicle Details',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: Color(0xFF0A2342),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 14),
              _label('Vehicle Name', required: true),
              _field(
                controller: _nameController,
                hint: 'e.g. civic',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              _label('Plate Number', required: true),
              _field(
                controller: _plateController,
                hint: 'e.g. BH636',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              _label('Vehicle Type'),
              DropdownButtonFormField<String>(
                key: ValueKey(_vehicleType),
                initialValue: _vehicleType,
                isExpanded: true,
                decoration: _decoration(),
                items: vehicleTypeOptions
                    .map(
                      (option) => DropdownMenuItem<String>(
                        value: option.value,
                        child: Text(option.label, style: const TextStyle(fontFamily: 'Roboto', fontSize: 13)),
                      ),
                    )
                    .toList(),
                onChanged: _isSubmitting
                    ? null
                    : (value) {
                        if (value == null) return;
                        setState(() => _vehicleType = value);
                      },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Brand (Make)'),
                        _field(controller: _brandController, hint: 'Toyota'),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Model'),
                        _field(controller: _modelController, hint: 'X'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Year'),
                        _field(
                          controller: _yearController,
                          hint: '2026',
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('VIN'),
                        _field(
                          controller: _vinController,
                          hint: 'Chassis number',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Status & Mileage',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: Color(0xFF0A2342),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              _label('Current KM (Odometer)'),
              _field(
                controller: _kmController,
                hint: '0',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Insured',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: Color(0xFF0A2342),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
                value: _isInsured,
                activeTrackColor: colorsList.colorButton,
                onChanged: _isSubmitting
                    ? null
                    : (value) => setState(() => _isInsured = value),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting ? null : () => _close(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        side: const BorderSide(color: colorsList.borderColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Cancel',
                          style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 12, fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorsList.colorButton,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 48),
                        elevation: 0,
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
                          : const Text(
                              'Save',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 12,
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

  Widget _label(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: Color(0xFF475569),
            fontSize: 12,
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

  Widget _field({
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_isSubmitting,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      decoration: _decoration(hint: hint),
      style: const TextStyle(
        fontFamily: 'Roboto',
        color: Color(0xFF0A2342),
        fontWeight: FontWeight.normal,
        fontSize: 13,
      ),
    );
  }

  InputDecoration _decoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'Roboto',
        color: Color(0xFF94A3B8),
        fontSize: 12,
        fontWeight: FontWeight.normal,
      ),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
            color: colorsList.textColor, width: 1.2),
      ),
    );
  }
}