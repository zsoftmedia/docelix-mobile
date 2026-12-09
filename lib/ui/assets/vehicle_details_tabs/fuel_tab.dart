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
          child: LogFuelSheet(controller: controller),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteFuelLog(
      BuildContext context,
      VehicleFuelLog log,
      ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => ResponsiveDialogBody(
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Delete Fuel Log'),
          content: Text(
            'Are you sure you want to delete this fuel log entry (${controller.formatLiters(log.liters)} on ${controller.formatDate(log.date)})?',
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
      await controller.deleteFuelLog(log);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = designWidth(context);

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
                        'Fuel History',
                        style: TextStyle(
                          color: colorsList.primaryText,
                          fontSize: width.fontSizeW(0.036),
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      SizedBox(height: width * 0.008),
                      Text(
                        '${logs.length} fuel log${logs.length == 1 ? '' : 's'}',
                        style: TextStyle(
                          color: colorsList.secondaryText,
                          fontSize: width.fontSizeW(0.028),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openLogFuel(context),
                  icon: Icon(
                    Icons.local_gas_station_rounded,
                    size: width * 0.045,
                    color: colorsList.colorButton,
                  ),
                  label: Text(
                    'Log Fuel',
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
            if (logs.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: width * 0.12),
                child: const EmptyState(
                  icon: Icons.local_gas_station_outlined,
                  message: 'No fuel logs',
                ),
              )
            else
              ...logs.map((log) {
                final costPerL = log.costPerLiter;
                return Padding(
                  padding: EdgeInsets.only(bottom: width * 0.03),
                  child: ListCard(
                    title: controller.formatDate(log.date),
                    subtitle: [
                      controller.formatLiters(log.liters),
                      controller.formatKm(log.odometerKm),
                      if (costPerL != null)
                        '${controller.formatMoney(costPerL)}/L',
                    ].join(' · '),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          controller.formatMoney(log.cost),
                          style: TextStyle(
                            color: colorsList.primaryText,
                            fontSize: width.fontSizeW(0.032),
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          onPressed: () => _confirmDeleteFuelLog(context, log),
                          tooltip: 'Delete fuel log',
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
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final width = designWidth(context);
        return ResponsiveSheetBody(
          padding: EdgeInsets.zero,
          child: Container(
            decoration: BoxDecoration(
              color: colorsList.colorWhite,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(width * 0.04),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.photo_camera_outlined,
                        color: colorsList.colorButton,
                      ),
                      title: const Text('Take Photo'),
                      onTap: () => Navigator.pop(context, ImageSource.camera),
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.photo_library_outlined,
                        color: colorsList.colorButton,
                      ),
                      title: const Text('Upload from Gallery'),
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
    final width = designWidth(context);
    final bottomInset =
        MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom;
    final dateLabel =
        '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}';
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
                      'Log Fuel',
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
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colorsList.colorButton.withValues(alpha: 0.35),
                    style: BorderStyle.solid,
                  ),
                  color: colorsList.colorButton.withValues(alpha: 0.04),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.photo_camera_outlined,
                      color: colorsList.colorButton,
                      size: width * 0.08,
                    ),
                    SizedBox(height: width * 0.02),
                    Text(
                      'Smart Receipt Upload',
                      style: TextStyle(
                        color: colorsList.primaryText,
                        fontSize: width.fontSizeW(0.036),
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    SizedBox(height: width * 0.015),
                    Text(
                      'Take a photo of your fuel receipt and we\'ll automatically extract the cost and date and save it to your incoming invoices ledger.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colorsList.secondaryText,
                        fontSize: width.fontSizeW(0.028),
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: width * 0.03),
                    Obx(() {
                      final uploading =
                          widget.controller.isUploadingFuelReceipt.value;
                      return ElevatedButton.icon(
                        onPressed: uploading || _isSubmitting
                            ? null
                            : _pickReceiptSource,
                        icon: uploading
                            ? SizedBox(
                          width: width * 0.04,
                          height: width * 0.04,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(Icons.photo_camera_outlined),
                        label: Text(
                          uploading
                              ? 'Uploading…'
                              : 'Take Photo / Upload Receipt',
                          style: const TextStyle(fontWeight: FontWeight.normal),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorsList.colorButton,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          minimumSize: Size(double.infinity, width * 0.11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              SizedBox(height: width * 0.04),
              Text(
                'OR ENTER MANUALLY:',
                style: TextStyle(
                  color: colorsList.mutedTextColor,
                  fontSize: width.fontSizeW(0.028),
                  fontWeight: FontWeight.normal,
                  letterSpacing: 0.4,
                ),
              ),
              SizedBox(height: width * 0.025),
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
                    const FieldLabel(text: 'Date', required: true),
                    SizedBox(height: width * 0.015),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(10),
                      child: InputDecorator(
                        decoration: sheetInputDecoration(width),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                dateLabel,
                                style: TextStyle(
                                  color: colorsList.primaryText,
                                  fontSize: width.fontSizeW(0.033),
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.calendar_today_outlined,
                              size: width * 0.045,
                              color: colorsList.iconColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: width * 0.03),
                    const FieldLabel(text: 'Amount (Liters)', required: true),
                    SizedBox(height: width * 0.015),
                    TextFormField(
                      controller: _litersController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: sheetInputDecoration(width),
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
                    SizedBox(height: width * 0.03),
                    FieldLabel(text: 'Total Cost ($currency)', required: true),
                    SizedBox(height: width * 0.015),
                    TextFormField(
                      controller: _costController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: sheetInputDecoration(width),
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
                    SizedBox(height: width * 0.03),
                    const FieldLabel(text: 'Odometer (KM)', required: true),
                    SizedBox(height: width * 0.015),
                    TextFormField(
                      controller: _odometerController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: sheetInputDecoration(width),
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
              SizedBox(height: width * 0.035),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed:
                      _isSubmitting ||
                          widget.controller.isUploadingFuelReceipt.value
                          ? null
                          : () => _close(),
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
                      onPressed:
                      _isSubmitting ||
                          widget.controller.isUploadingFuelReceipt.value
                          ? null
                          : _saveManual,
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
                        'Save Manually',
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
