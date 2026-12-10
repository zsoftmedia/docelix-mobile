import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/controllers/vehicle_details_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/vehicle_model.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/vehicle_details_widgets.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class FuelTab extends StatelessWidget {
  const FuelTab({super.key, required this.controller});

  final VehicleDetailsController controller;

  Future<void> _openLogFuel(BuildContext context) async {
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
          child: LogFuelSheet(controller: controller),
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

  Future<void> _confirmDeleteFuelLog(
    BuildContext context,
    VehicleFuelLog log,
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
                      'Delete Fuel Log',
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
                  'Are you sure you want to delete this fuel log entry (${controller.formatLiters(log.liters)} on ${controller.formatDate(log.date)})?',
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
      await controller.deleteFuelLog(log);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Obx(() {
      if (controller.isLoadingFuel.value && controller.fuelLogs.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final logs = controller.fuelLogs;

      return RefreshIndicator(
        onRefresh: controller.loadFuelLogs,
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
                        'Fuel History',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: const Color(0xFF0A2342),
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${logs.length} fuel log${logs.length == 1 ? '' : 's'}',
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
                  onPressed: () => _openLogFuel(context),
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
                    Icons.local_gas_station_rounded,
                    size: isTablet ? 20 : 18,
                  ),
                  label: Text(
                    'Log Fuel',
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

            if (logs.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: isTablet ? 24 : 16),
                child: EmptyState(
                  icon: Icons.local_gas_station_outlined,
                  message: 'No fuel logs',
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
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return FuelCard(
                      log: log,
                      controller: controller,
                      onDeleteTap: () => _confirmDeleteFuelLog(context, log),
                    );
                  },
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: logs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return FuelCard(
                      log: log,
                      controller: controller,
                      onDeleteTap: () => _confirmDeleteFuelLog(context, log),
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

class FuelCard extends StatelessWidget {
  const FuelCard({
    super.key,
    required this.log,
    required this.controller,
    required this.onDeleteTap,
  });

  final VehicleFuelLog log;
  final VehicleDetailsController controller;
  final VoidCallback onDeleteTap;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;
    final costPerL = log.costPerLiter;

    final subtitle = [
      controller.formatLiters(log.liters),
      controller.formatKm(log.odometerKm),
      if (costPerL != null) '${controller.formatMoney(costPerL)}/L',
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
              Icons.local_gas_station_rounded,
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
                  controller.formatDate(log.date),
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
                controller.formatMoney(log.cost),
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: const Color(0xFF0A2342),
                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                onPressed: onDeleteTap,
                tooltip: 'Delete fuel log',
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

class LogFuelSheet extends StatefulWidget {
  const LogFuelSheet({super.key, required this.controller});

  final VehicleDetailsController controller;

  @override
  State<LogFuelSheet> createState() => _LogFuelSheetState();
}

class _LogFuelSheetState extends State<LogFuelSheet> {
  final _formKey = GlobalKey<FormState>();
  final _litersController = TextEditingController();
  final _costController = TextEditingController();
  final _odometerController = TextEditingController();

  DateTime _date = DateTime.now();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final km = widget.controller.vehicle.value.currentKm;
    _odometerController.text = km % 1 == 0
        ? km.toInt().toString()
        : km.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _litersController.dispose();
    _costController.dispose();
    _odometerController.dispose();
    super.dispose();
  }

  Future<void> _close([bool saved = false]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (!mounted) return;
    Navigator.of(context).pop(saved);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickReceiptSource() async {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return ResponsiveSheetBody(
          padding: EdgeInsets.zero,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(isTablet ? 20 : 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.photo_camera_outlined,
                        color: colorsList.iconColor,
                      ),
                      title: Text(
                        'Take Photo',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF0A2342),
                        ),
                      ),
                      onTap: () => Navigator.pop(context, ImageSource.camera),
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.photo_library_outlined,
                        color: colorsList.iconColor,
                      ),
                      title: Text(
                        'Upload from Gallery',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF0A2342),
                        ),
                      ),
                      onTap: () => Navigator.pop(context, ImageSource.gallery),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (source == null || !mounted) return;
    await _uploadReceipt(source);
  }

  Future<void> _uploadReceipt(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source, imageQuality: 85);
    if (file == null || !mounted) return;

    final ok = await widget.controller.uploadFuelReceipt(
      filePath: file.path,
      fileName: file.name,
    );
    if (!mounted) return;
    if (ok) await _close(true);
  }

  Future<void> _saveManual() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final liters = double.tryParse(_litersController.text.trim());
    final cost = double.tryParse(_costController.text.trim());
    final odometer = double.tryParse(_odometerController.text.trim());

    if (liters == null || cost == null || odometer == null) {
      AppSnackbar.error(
        title: 'Invalid values',
        message: 'Enter valid numbers for liters, cost, and odometer.',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final ok = await widget.controller.createFuelLog(
      date: _date,
      liters: liters,
      cost: cost,
      odometer: odometer,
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
    final dateLabel =
        '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}';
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
                      'Log Fuel',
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

              // SMART RECEIPT UPLOAD CARD
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isTablet ? 18 : 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colorsList.colorButton.withValues(alpha: 0.35),
                  ),
                  color: colorsList.colorButton.withValues(alpha: 0.04),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.photo_camera_outlined,
                      color: colorsList.colorButton,
                      size: isTablet ? 32 : 28,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Smart Receipt Upload',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: const Color(0xFF0A2342),
                        fontSize: isTablet ? rs.sp(13.5) : rs.sp(13),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Take a photo of your fuel receipt and we\'ll automatically extract the cost and date and save it to your incoming invoices ledger.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: const Color(0xFF64748B),
                        fontSize: isTablet ? rs.sp(11.5) : rs.sp(11.5),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Obx(() {
                      final uploading =
                          widget.controller.isUploadingFuelReceipt.value;
                      return ElevatedButton.icon(
                        onPressed: uploading || _isSubmitting
                            ? null
                            : _pickReceiptSource,
                        icon: uploading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.photo_camera_outlined, size: 18),
                        label: Text(
                          uploading
                              ? 'Uploading…'
                              : 'Take Photo / Upload Receipt',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorsList.colorButton,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: const Size(double.infinity, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'OR ENTER MANUALLY:',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: const Color(0xFF64748B),
                  fontSize: isTablet ? rs.sp(11) : rs.sp(10),
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),

              // MANUAL ENTRY CARD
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
                    const FieldLabel(text: 'Date', required: true),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(10),
                      child: InputDecorator(
                        decoration: _inputDecoration(context),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                dateLabel,
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  color: const Color(0xFF0A2342),
                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: colorsList.iconColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const FieldLabel(text: 'Amount (Liters)', required: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _litersController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        color: const Color(0xFF0A2342),
                      ),
                      decoration: _inputDecoration(context, hint: 'e.g. 45.5'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Liters are required';
                        }
                        if (double.tryParse(value.trim()) == null) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    FieldLabel(
                      text: currency.isNotEmpty
                          ? 'Total Cost ($currency)'
                          : 'Total Cost',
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
                      decoration: _inputDecoration(context, hint: 'e.g. 75.00'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Cost is required';
                        }
                        if (double.tryParse(value.trim()) == null) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    const FieldLabel(text: 'Odometer (KM)', required: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _odometerController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        color: const Color(0xFF0A2342),
                      ),
                      decoration: _inputDecoration(context, hint: 'e.g. 12500'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Odometer is required';
                        }
                        if (double.tryParse(value.trim()) == null) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // ACTIONS
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting ||
                              widget.controller.isUploadingFuelReceipt.value
                          ? null
                          : () => _close(),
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
                      onPressed: _isSubmitting ||
                              widget.controller.isUploadingFuelReceipt.value
                          ? null
                          : _saveManual,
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
                              'Save Manually',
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
