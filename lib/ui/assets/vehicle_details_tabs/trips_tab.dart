import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/controllers/vehicle_details_controller.dart';
import 'package:docelix_mobileapp/controllers/vehicles_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/vehicle_model.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/vehicle_details_widgets.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class TripsTab extends StatelessWidget {
  const TripsTab({super.key, required this.controller});

  final VehicleDetailsController controller;

  Future<void> _openAddTrip(BuildContext context) async {
    await showAddTripBottomSheet(context, controller: controller);
  }

  void _openTripMenu(BuildContext context, VehicleTrip trip) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    showModalBottomSheet(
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
                        Icons.content_copy_rounded,
                        color: colorsList.iconColor,
                      ),
                      title: Text(
                        'Duplicate',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF0A2342),
                        ),
                      ),
                      subtitle: Text(
                        'Create a new trip with same route & details',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(11.5) : rs.sp(11.5),
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _duplicateTrip(context, trip);
                      },
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.swap_horiz_rounded,
                        color: Color(0xFF16A34A),
                      ),
                      title: Text(
                        'Add return trip',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF0A2342),
                        ),
                      ),
                      subtitle: Text(
                        'Swap start & destination addresses',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(11.5) : rs.sp(11.5),
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _addReturnTrip(context, trip);
                      },
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.block_rounded,
                        color: Color(0xFFDC2626),
                      ),
                      title: Text(
                        'Void trip',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                      subtitle: Text(
                        'Mark trip as void in logbook',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(11.5) : rs.sp(11.5),
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _showVoidTripDialog(context, trip);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _duplicateTrip(BuildContext context, VehicleTrip trip) {
    controller.tripFromController.text = trip.startLocation ?? '';
    controller.tripToController.text = trip.endLocation ?? '';
    controller.tripPurposeController.text = trip.purpose ?? '';
    _openAddTrip(context);
  }

  void _addReturnTrip(BuildContext context, VehicleTrip trip) {
    controller.tripFromController.text = trip.endLocation ?? '';
    controller.tripToController.text = trip.startLocation ?? '';
    controller.tripPurposeController.text = 'Return: ${trip.purpose ?? 'Trip'}';
    _openAddTrip(context);
  }

  void _showVoidTripDialog(BuildContext context, VehicleTrip trip) {
    final rs = context.rs;
    final isTablet = rs.isTablet;
    final reasonController = TextEditingController();

    showDialog(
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
                      'Void this trip?',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(16) : rs.sp(16),
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF0A2342),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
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
                  'The trip stays in the logbook, marked as void, and no longer counts in totals or Kilometergeld. This cannot be undone.',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                    fontWeight: FontWeight.normal,
                    color: const Color(0xFF475569),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Reason',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: reasonController,
                  maxLines: 3,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                    color: const Color(0xFF0A2342),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter reason for voiding',
                    hintStyle: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                      color: const Color(0xFF94A3B8),
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.all(12),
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
                      borderSide: const BorderSide(
                        color: Color(0xFF2563EB),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Optional, but recommended for the audit trail.',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTablet ? rs.sp(11) : rs.sp(11),
                    fontWeight: FontWeight.normal,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(),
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
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        await controller.voidTrip(
                          trip: trip,
                          reason: reasonController.text,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(100, 40),
                        backgroundColor: const Color(0xFFDC2626),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Void trip',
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
  }

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Obx(() {
      if (controller.isLoadingTrips.value && controller.trips.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final trips = controller.trips;
      final totalDistance = trips.fold<double>(
        0,
        (sum, trip) => sum + (trip.distanceKm ?? 0),
      );
      final totalDuration = trips.fold<int>(
        0,
        (sum, trip) => sum + (trip.durationMinutes ?? 0),
      );

      return RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            controller.loadLocations(),
            controller.loadTrips(),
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
            // HEADER
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Trip History',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: const Color(0xFF0A2342),
                          fontSize: isTablet ? rs.sp(15) : rs.sp(15),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${trips.length} trip${trips.length == 1 ? '' : 's'}',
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
                  onPressed: () => _openAddTrip(context),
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
                    'Add Trip',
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

            if (trips.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: isTablet ? 24 : 16),
                child: EmptyState(
                  icon: Icons.route_outlined,
                  message: 'No trip history',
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
                  itemCount: trips.length,
                  itemBuilder: (context, index) {
                    final trip = trips[index];
                    return TripCard(
                      trip: trip,
                      dateLabel: controller.formatDate(trip.date),
                      distanceLabel: controller.formatKm(trip.distanceKm),
                      reimbursementLabel: trip.reimbursement == null
                          ? null
                          : controller.formatMoney(trip.reimbursement),
                      onMenuTap: () => _openTripMenu(context, trip),
                    );
                  },
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: trips.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final trip = trips[index];
                    return TripCard(
                      trip: trip,
                      dateLabel: controller.formatDate(trip.date),
                      distanceLabel: controller.formatKm(trip.distanceKm),
                      reimbursementLabel: trip.reimbursement == null
                          ? null
                          : controller.formatMoney(trip.reimbursement),
                      onMenuTap: () => _openTripMenu(context, trip),
                    );
                  },
                ),

              SizedBox(height: isTablet ? 18 : 14),

              // TOTAL SUMMARY
              Container(
                padding: EdgeInsets.all(isTablet ? 16 : 14),
                decoration: BoxDecoration(
                  color: colorsList.colorBoxDecoration,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total (all trips)',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: const Color(0xFF0A2342),
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      '${controller.formatKm(totalDistance)} · $totalDuration min',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: const Color(0xFF0A2342),
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class TripCard extends StatelessWidget {
  const TripCard({
    super.key,
    required this.trip,
    required this.dateLabel,
    required this.distanceLabel,
    required this.reimbursementLabel,
    required this.onMenuTap,
  });

  final VehicleTrip trip;
  final String dateLabel;
  final String distanceLabel;
  final String? reimbursementLabel;
  final VoidCallback? onMenuTap;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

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
              Icons.route_rounded,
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
                  trip.routeLabel,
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
                  [
                    dateLabel,
                    if (trip.driverName?.trim().isNotEmpty == true)
                      trip.driverName!,
                    trip.durationLabel,
                    if (reimbursementLabel != null) reimbursementLabel,
                  ].join(' · '),
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    color: const Color(0xFF64748B),
                    fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                    fontWeight: FontWeight.normal,
                  ),
                ),
                if (trip.purpose?.trim().isNotEmpty == true) ...[
                  const SizedBox(height: 2),
                  Text(
                    trip.purpose!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      color: const Color(0xFF64748B),
                      fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                distanceLabel,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: const Color(0xFF0A2342),
                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                  fontWeight: FontWeight.w500,
                ),
              ),
              IconButton(
                onPressed: onMenuTap,
                tooltip: 'More actions',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: colorsList.iconColor,
                  size: isTablet ? 22 : 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Helper to open the Add Trip bottom sheet from anywhere (e.g. Dashboard, Vehicle Details)
Future<bool?> showAddTripBottomSheet(
  BuildContext context, {
  VehicleDetailsController? controller,
  VehicleModel? vehicle,
}) async {
  VehicleDetailsController targetController;
  bool isTemporaryController = false;
  String? tempTag;

  if (controller != null) {
    targetController = controller;
  } else {
    VehicleModel targetVehicle = vehicle ??
        const VehicleModel(
          id: 0,
          companyId: 0,
          name: 'Vehicle',
          vehicleType: 'car',
          status: 'active',
          currentKm: 0,
        );

    final VehiclesController vehiclesCtrl =
        Get.isRegistered<VehiclesController>()
            ? Get.find<VehiclesController>()
            : Get.put(VehiclesController());

    if (vehiclesCtrl.vehicles.isEmpty) {
      await vehiclesCtrl.loadVehicles(showLoader: false);
    }

    if (vehiclesCtrl.vehicles.isNotEmpty && targetVehicle.id <= 0) {
      targetVehicle = vehiclesCtrl.vehicles.first;
    }

    tempTag =
        'dashboard_add_trip_${targetVehicle.id}_${DateTime.now().millisecondsSinceEpoch}';
    targetController = Get.put(
      VehicleDetailsController(initialVehicle: targetVehicle),
      tag: tempTag,
    );
    isTemporaryController = true;
    await targetController.loadDrivers();
  }

  if (!context.mounted) return null;

  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ResponsiveSheetBody(
      padding: EdgeInsets.zero,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
        child: AddTripSheet(controller: targetController),
      ),
    ),
  );

  if (isTemporaryController && tempTag != null) {
    Get.delete<VehicleDetailsController>(tag: tempTag);
  }

  return result;
}

class AddTripSheet extends StatefulWidget {
  const AddTripSheet({super.key, required this.controller});

  final VehicleDetailsController controller;

  @override
  State<AddTripSheet> createState() => _AddTripSheetState();
}

class _AddTripSheetState extends State<AddTripSheet> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    widget.controller.resetTripForm();
  }

  Widget _buildHighlightedText(BuildContext context, PlaceSuggestion suggestion) {
    final rs = context.rs;
    final isTablet = rs.isTablet;
    final text = suggestion.mainText;

    if (suggestion.matches.isEmpty) {
      return Text(
        text,
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
          color: const Color(0xFF0A2342),
        ),
      );
    }

    final match = suggestion.matches.first;
    final start = match.start.clamp(0, text.length);
    final end = match.end.clamp(start, text.length);

    final before = text.substring(0, start);
    final matched = text.substring(start, end);
    final after = text.substring(end);

    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
          color: const Color(0xFF0A2342),
        ),
        children: [
          if (before.isNotEmpty) TextSpan(text: before),
          if (matched.isNotEmpty)
            TextSpan(
              text: matched,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          if (after.isNotEmpty) TextSpan(text: after),
        ],
      ),
    );
  }

  Widget _buildOdometerComparisonBanner(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Obx(() {
      final routeResult = widget.controller.calculatedDistance.value;
      final routeKm = routeResult?.distanceKm ?? 0.0;

      final startOdo = double.tryParse(
              widget.controller.tripStartOdometerController.text.trim()) ??
          0.0;
      final endOdo = double.tryParse(
              widget.controller.tripEndOdometerController.text.trim()) ??
          0.0;
      final odoKm = (endOdo > startOdo) ? (endOdo - startOdo) : 0.0;

      if (routeKm <= 0) {
        return const SizedBox.shrink();
      }

      if (odoKm <= 0) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  size: 16, color: colorsList.iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Calculated route: ${routeResult!.distanceText} (estimate only).',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                    color: const Color(0xFF0A2342),
                  ),
                ),
              ),
            ],
          ),
        );
      }

      final diffKm = (odoKm - routeKm).abs();
      final diffPercent = (diffKm / routeKm) * 100.0;

      if (diffPercent > 30.0) {
        final String formattedOdo = _formatNum(odoKm);
        final String formattedRoute = routeResult!.distanceText;
        final String formattedDiff = _formatNum(diffPercent);

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFEFCE8),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFFDE047)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 18, color: Color(0xFFA16207)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'The odometer shows $formattedOdo km, the calculated route $formattedRoute ($formattedDiff % difference). Please check the readings.',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                    color: const Color(0xFFA16207),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded,
                size: 16, color: colorsList.iconColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Calculated route: ${routeResult!.distanceText} (estimate only).',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                  color: const Color(0xFF0A2342),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _close([bool saved = false]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (!mounted) return;
    Navigator.of(context).pop(saved);
  }

  Future<void> _pickDate({bool isArrival = false}) async {
    final initial = isArrival
        ? (widget.controller.tripArrivalDate.value ??
            widget.controller.tripDate.value ??
            DateTime.now())
        : (widget.controller.tripDate.value ?? DateTime.now());

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      if (isArrival) {
        widget.controller.tripArrivalDate.value = picked;
      } else {
        widget.controller.tripDate.value = picked;
      }
    }
  }

  Future<void> _pickTime({bool isEnd = false}) async {
    final initial = isEnd
        ? (widget.controller.tripEndTime.value ?? TimeOfDay.now())
        : (widget.controller.tripStartTime.value ?? TimeOfDay.now());

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      if (isEnd) {
        widget.controller.tripEndTime.value = picked;
      } else {
        widget.controller.tripStartTime.value = picked;
      }
    }
  }

  Future<void> _calculate() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await widget.controller.calculateDistance(
      startAddress: widget.controller.tripFromController.text,
      destination: widget.controller.tripToController.text,
    );
    if (!mounted) return;
    widget.controller.calculatedDistance.value = result;
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (widget.controller.tripPurposeController.text.trim().isEmpty) {
      widget.controller.tripPurposeController.text =
          widget.controller.tripType.value == 'Private'
              ? 'Private Trip'
              : 'Business Trip';
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      AppSnackbar.error(
        title: 'Validation Error',
        message: 'Please enter starting and destination addresses.',
      );
      return;
    }

    final startOdo = double.tryParse(
            widget.controller.tripStartOdometerController.text.trim()) ??
        0;
    final endOdo = double.tryParse(
            widget.controller.tripEndOdometerController.text.trim()) ??
        0;
    final calculatedOdoDistance =
        (endOdo > startOdo) ? (endOdo - startOdo) : 0.0;

    final distanceResult = widget.controller.calculatedDistance.value ??
        VehicleDistanceResult(
          distanceKm: calculatedOdoDistance > 0 ? calculatedOdoDistance : 10.0,
          durationMinutes: 15,
          distanceText:
              '${calculatedOdoDistance > 0 ? _formatNum(calculatedOdoDistance) : 10} km',
          durationText: '15 mins',
        );

    setState(() => _isSubmitting = true);

    final ok = await widget.controller.createTrip(
      tripDate: widget.controller.tripDate.value ?? DateTime.now(),
      fromAddress: widget.controller.tripFromController.text.trim(),
      toAddress: widget.controller.tripToController.text.trim(),
      purpose: widget.controller.tripPurposeController.text.trim(),
      distance: distanceResult,
      driverId: widget.controller.selectedTripDriverId.value,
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
                      'Add Trip',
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

              // SECTION 1: VEHICLE & DRIVER
              _sectionCard(
                stepNumber: '1',
                title: 'Vehicle & driver',
                context: context,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel(text: 'Vehicle', required: true),
                    const SizedBox(height: 6),
                    Obx(() {
                      final currentVehicle = widget.controller.vehicle.value;
                      final vehiclesCtrl =
                          Get.isRegistered<VehiclesController>()
                              ? Get.find<VehiclesController>()
                              : null;
                      final vehicleList =
                          vehiclesCtrl?.vehicles ?? <VehicleModel>[];

                      if (vehicleList.length > 1) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: colorsList.borderColor),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: currentVehicle.id > 0 &&
                                      vehicleList
                                          .any((v) => v.id == currentVehicle.id)
                                  ? currentVehicle.id
                                  : (vehicleList.isNotEmpty
                                      ? vehicleList.first.id
                                      : null),
                              isExpanded: true,
                              icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded),
                              items: vehicleList.map((v) {
                                final label =
                                    '${v.name} · ${v.plateNumber ?? 'No Plate'}';
                                return DropdownMenuItem<int>(
                                  value: v.id,
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      fontFamily: 'Roboto',
                                      color: const Color(0xFF0A2342),
                                      fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  final selected = vehicleList
                                      .firstWhere((v) => v.id == val);
                                  widget.controller.vehicle.value = selected;
                                  widget.controller.resetTripForm();
                                  widget.controller.loadDrivers();
                                }
                              },
                            ),
                          ),
                        );
                      }

                      final String vehicleLabel =
                          '${currentVehicle.name} · ${currentVehicle.plateNumber ?? 'No Plate'}';

                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: colorsList.borderColor),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                vehicleLabel,
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  color: const Color(0xFF0A2342),
                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                ),
                              ),
                            ),
                            const Icon(Icons.keyboard_arrow_down_rounded,
                                color: colorsList.secondaryText),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    const FieldLabel(text: 'Driver', required: true),
                    const SizedBox(height: 6),
                    Obx(() {
                      final driversList = widget.controller.drivers;

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: colorsList.borderColor),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: widget.controller.selectedTripDriverId.value,
                            isExpanded: true,
                            hint: Text(
                              'Select driver',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                              ),
                            ),
                            icon: const Icon(Icons.keyboard_arrow_down_rounded),
                            items: driversList.map((driver) {
                              return DropdownMenuItem<int>(
                                value: driver.id,
                                child: Text(
                                  driver.name,
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                widget.controller.selectedTripDriverId.value =
                                    val;
                              }
                            },
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // SECTION 2: DATE & PURPOSE
              _sectionCard(
                stepNumber: '2',
                title: 'Date & purpose',
                context: context,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() {
                      final tripDateVal =
                          widget.controller.tripDate.value ?? DateTime.now();
                      final arrivalDateVal =
                          widget.controller.tripArrivalDate.value;
                      final startTimeVal =
                          widget.controller.tripStartTime.value;
                      final endTimeVal = widget.controller.tripEndTime.value;

                      final tripDateLabel = _formatDateUI(tripDateVal);
                      final arrivalDateLabel = arrivalDateVal != null
                          ? _formatDateUI(arrivalDateVal)
                          : 'dd/mm/yyyy';
                      final startTimeLabel = startTimeVal != null
                          ? startTimeVal.format(context)
                          : '--:-- --';
                      final endTimeLabel = endTimeVal != null
                          ? endTimeVal.format(context)
                          : '--:-- --';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const FieldLabel(
                                        text: 'Date', required: true),
                                    const SizedBox(height: 6),
                                    InkWell(
                                      onTap: () => _pickDate(isArrival: false),
                                      borderRadius: BorderRadius.circular(10),
                                      child: InputDecorator(
                                        decoration:
                                            _inputDecoration(context),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                tripDateLabel,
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
                                                color: colorsList.iconColor),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const FieldLabel(text: 'Arrival date'),
                                    const SizedBox(height: 6),
                                    InkWell(
                                      onTap: () => _pickDate(isArrival: true),
                                      borderRadius: BorderRadius.circular(10),
                                      child: InputDecorator(
                                        decoration:
                                            _inputDecoration(context),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                arrivalDateLabel,
                                                style: TextStyle(
                                                  fontFamily: 'Roboto',
                                                  color: arrivalDateVal != null
                                                      ? const Color(0xFF0A2342)
                                                      : const Color(0xFF94A3B8),
                                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                                ),
                                              ),
                                            ),
                                            const Icon(
                                                Icons.calendar_month_outlined,
                                                size: 18,
                                                color: colorsList.iconColor),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Only for trips that end after midnight.',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: isTablet ? rs.sp(11) : rs.sp(11),
                              color: const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const FieldLabel(text: 'Start time'),
                                    const SizedBox(height: 6),
                                    InkWell(
                                      onTap: () => _pickTime(isEnd: false),
                                      borderRadius: BorderRadius.circular(10),
                                      child: InputDecorator(
                                        decoration:
                                            _inputDecoration(context),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                startTimeLabel,
                                                style: TextStyle(
                                                  fontFamily: 'Roboto',
                                                  color: startTimeVal != null
                                                      ? const Color(0xFF0A2342)
                                                      : const Color(0xFF94A3B8),
                                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                                ),
                                              ),
                                            ),
                                            const Icon(
                                                Icons.access_time_rounded,
                                                size: 18,
                                                color: colorsList.iconColor),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const FieldLabel(text: 'End time'),
                                    const SizedBox(height: 6),
                                    InkWell(
                                      onTap: () => _pickTime(isEnd: true),
                                      borderRadius: BorderRadius.circular(10),
                                      child: InputDecorator(
                                        decoration:
                                            _inputDecoration(context),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                endTimeLabel,
                                                style: TextStyle(
                                                  fontFamily: 'Roboto',
                                                  color: endTimeVal != null
                                                      ? const Color(0xFF0A2342)
                                                      : const Color(0xFF94A3B8),
                                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                                ),
                                              ),
                                            ),
                                            const Icon(
                                                Icons.access_time_rounded,
                                                size: 18,
                                                color: colorsList.iconColor),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    }),
                    const SizedBox(height: 14),
                    const FieldLabel(text: 'Trip type'),
                    const SizedBox(height: 6),
                    Obx(
                      () => Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    widget.controller.setTripType('Business'),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: widget.controller.tripType.value ==
                                            'Business'
                                        ? Colors.white
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: widget.controller.tripType
                                                .value ==
                                            'Business'
                                        ? [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.04),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.business_center_outlined,
                                        size: 16,
                                        color: widget.controller.tripType
                                                    .value ==
                                                'Business'
                                            ? colorsList.iconColor
                                            : colorsList.secondaryText,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Business',
                                        style: TextStyle(
                                          fontFamily: 'Roboto',
                                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                          fontWeight: FontWeight.w500,
                                          color: widget.controller.tripType
                                                      .value ==
                                                  'Business'
                                              ? const Color(0xFF0A2342)
                                              : colorsList.secondaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    widget.controller.setTripType('Private'),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: widget.controller.tripType.value ==
                                            'Private'
                                        ? Colors.white
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: widget.controller.tripType
                                                .value ==
                                            'Private'
                                        ? [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.04),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.home_outlined,
                                        size: 16,
                                        color: widget.controller.tripType
                                                    .value ==
                                                'Private'
                                            ? colorsList.iconColor
                                            : colorsList.secondaryText,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Private',
                                        style: TextStyle(
                                          fontFamily: 'Roboto',
                                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                          fontWeight: FontWeight.w500,
                                          color: widget.controller.tripType
                                                      .value ==
                                                  'Private'
                                              ? const Color(0xFF0A2342)
                                              : colorsList.secondaryText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Obx(() {
                      final isBusiness =
                          widget.controller.tripType.value == 'Business';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isBusiness) ...[
                            const FieldLabel(text: 'Passengers'),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller:
                                  widget.controller.tripPassengersController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                color: const Color(0xFF0A2342),
                              ),
                              decoration: _inputDecoration(context, hint: '0'),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Only people whose ride is required for the business trip (passenger surcharge, cars only).',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: isTablet ? rs.sp(11) : rs.sp(11),
                                color: const Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          const FieldLabel(
                              text: 'Purpose of the trip *', required: true),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller:
                                widget.controller.tripPurposeController,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                              color: const Color(0xFF0A2342),
                            ),
                            decoration: _inputDecoration(context,
                                hint: 'e.g. Client meeting with Muster GmbH'),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Purpose is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'What the trip was for, e.g. installation of the accounting system.',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: isTablet ? rs.sp(11) : rs.sp(11),
                              color: const Color(0xFF64748B),
                            ),
                          ),
                          if (isBusiness) ...[
                            const SizedBox(height: 12),
                            const FieldLabel(
                                text: 'Visited customer / business partner'),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: widget
                                  .controller.tripVisitedCustomerController,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                color: const Color(0xFF0A2342),
                              ),
                              decoration: _inputDecoration(context,
                                  hint: 'Search customers or type a name'),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Optional. Who was visited — a customer, supplier or other business partner.',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: isTablet ? rs.sp(11) : rs.sp(11),
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ],
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // SECTION 3: ROUTE
              _sectionCard(
                stepNumber: '3',
                title: 'Route',
                context: context,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel(
                        text: 'Starting address *', required: true),
                    const SizedBox(height: 6),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: widget.controller.tripFromController,
                      builder: (context, value, _) {
                        return TextFormField(
                          controller: widget.controller.tripFromController,
                          textCapitalization: TextCapitalization.words,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                            color: const Color(0xFF0A2342),
                          ),
                          decoration: _inputDecoration(
                            context,
                            hint: 'Street, city or place',
                            suffixIcon: value.text.trim().isNotEmpty
                                ? const Icon(Icons.check_circle_rounded,
                                    color: Color(0xFF16A34A), size: 20)
                                : null,
                          ),
                          onChanged: (val) {
                            if (widget.controller.calculatedDistance.value !=
                                null) {
                              widget.controller.calculatedDistance.value =
                                  null;
                            }
                            widget.controller.searchPlaceAutocomplete(
                                input: val, isStart: true);
                          },
                          validator: (valStr) {
                            if (valStr == null || valStr.trim().isEmpty) {
                              return 'Starting address is required';
                            }
                            return null;
                          },
                        );
                      },
                    ),
                    Obx(() {
                      final isSearching =
                          widget.controller.isSearchingStartPlaces.value;
                      final suggestions =
                          widget.controller.startingAddressSuggestions;

                      if (isSearching) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 8),
                              Text('Searching places...',
                                  style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                      color: colorsList.secondaryText)),
                            ],
                          ),
                        );
                      }

                      if (suggestions.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return Container(
                        margin: const EdgeInsets.only(top: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: colorsList.borderColor),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: suggestions.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          itemBuilder: (context, index) {
                            final item = suggestions[index];
                            return ListTile(
                              dense: true,
                              visualDensity: VisualDensity.compact,
                              leading: const Icon(Icons.location_on_outlined,
                                  color: colorsList.iconColor, size: 18),
                              title: _buildHighlightedText(context, item),
                              subtitle: item.secondaryText.isNotEmpty
                                  ? Text(item.secondaryText,
                                      style: TextStyle(
                                          fontFamily: 'Roboto',
                                          fontSize: isTablet ? rs.sp(11) : rs.sp(11),
                                          color: colorsList.secondaryText))
                                  : null,
                              onTap: () => widget.controller
                                  .selectStartingSuggestion(item),
                            );
                          },
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    const FieldLabel(
                        text: 'Destination address *', required: true),
                    const SizedBox(height: 6),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: widget.controller.tripToController,
                      builder: (context, value, _) {
                        return TextFormField(
                          controller: widget.controller.tripToController,
                          textCapitalization: TextCapitalization.words,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                            color: const Color(0xFF0A2342),
                          ),
                          decoration: _inputDecoration(
                            context,
                            hint: 'Street, city or place',
                            suffixIcon: value.text.trim().isNotEmpty
                                ? const Icon(Icons.check_circle_rounded,
                                    color: Color(0xFF16A34A), size: 20)
                                : null,
                          ),
                          onChanged: (val) {
                            if (widget.controller.calculatedDistance.value !=
                                null) {
                              widget.controller.calculatedDistance.value =
                                  null;
                            }
                            widget.controller.searchPlaceAutocomplete(
                                input: val, isStart: false);
                          },
                          validator: (valStr) {
                            if (valStr == null || valStr.trim().isEmpty) {
                              return 'Destination address is required';
                            }
                            return null;
                          },
                        );
                      },
                    ),
                    Obx(() {
                      final isSearching =
                          widget.controller.isSearchingDestPlaces.value;
                      final suggestions =
                          widget.controller.destinationAddressSuggestions;

                      if (isSearching) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 8),
                              Text('Searching places...',
                                  style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                      color: colorsList.secondaryText)),
                            ],
                          ),
                        );
                      }

                      if (suggestions.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return Container(
                        margin: const EdgeInsets.only(top: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: colorsList.borderColor),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: suggestions.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          itemBuilder: (context, index) {
                            final item = suggestions[index];
                            return ListTile(
                              dense: true,
                              visualDensity: VisualDensity.compact,
                              leading: const Icon(Icons.location_on_outlined,
                                  color: colorsList.iconColor, size: 18),
                              title: _buildHighlightedText(context, item),
                              subtitle: item.secondaryText.isNotEmpty
                                  ? Text(item.secondaryText,
                                      style: TextStyle(
                                          fontFamily: 'Roboto',
                                          fontSize: isTablet ? rs.sp(11) : rs.sp(11),
                                          color: colorsList.secondaryText))
                                  : null,
                              onTap: () => widget.controller
                                  .selectDestinationSuggestion(item),
                            );
                          },
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                    Obx(() {
                      final dist = widget.controller.calculatedDistance.value;
                      final isCalculating =
                          widget.controller.isCalculatingDistance.value;
                      final from =
                          widget.controller.tripFromController.text.trim();
                      final to =
                          widget.controller.tripToController.text.trim();

                      if (isCalculating) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2)),
                              const SizedBox(width: 10),
                              Text('Calculating distance and route...',
                                  style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                      color: colorsList.secondaryText)),
                            ],
                          ),
                        );
                      }

                      if (dist == null || from.isEmpty || to.isEmpty) {
                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.outlined_flag_rounded,
                                  size: 18, color: colorsList.iconColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Enter a starting and a destination address to see the route.',
                                  style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                      color: colorsList.textHintColor),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: const Color(0xFF16A34A),
                                        width: 2.5),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    from,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                      fontWeight: FontWeight.normal,
                                      color: const Color(0xFF0A2342),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFFDC2626),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    to,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                      fontWeight: FontWeight.normal,
                                      color: const Color(0xFF0A2342),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: Divider(
                                  height: 1, color: Color(0xFFF1F5F9)),
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'DISTANCE',
                                        style: TextStyle(
                                          fontFamily: 'Roboto',
                                          fontSize: isTablet ? rs.sp(11) : rs.sp(10),
                                          fontWeight: FontWeight.normal,
                                          color: const Color(0xFF64748B),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        dist.distanceText,
                                        style: TextStyle(
                                          fontFamily: 'Roboto',
                                          fontSize: isTablet ? rs.sp(15) : rs.sp(15),
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF0A2342),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'EST. DURATION',
                                        style: TextStyle(
                                          fontFamily: 'Roboto',
                                          fontSize: isTablet ? rs.sp(11) : rs.sp(10),
                                          fontWeight: FontWeight.normal,
                                          color: const Color(0xFF64748B),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        dist.durationText,
                                        style: TextStyle(
                                          fontFamily: 'Roboto',
                                          fontSize: isTablet ? rs.sp(15) : rs.sp(15),
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF0A2342),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: Divider(
                                  height: 1, color: Color(0xFFF1F5F9)),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Map preview unavailable.',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: isTablet ? rs.sp(11) : rs.sp(11),
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    final mapsUrl =
                                        'https://www.google.com/maps/dir/?api=1&origin=${Uri.encodeComponent(from)}&destination=${Uri.encodeComponent(to)}';
                                    launchUrl(Uri.parse(mapsUrl),
                                        mode: LaunchMode.externalApplication);
                                  },
                                  child: Row(
                                    children: [
                                      Text(
                                        'Open in Google Maps',
                                        style: TextStyle(
                                          fontFamily: 'Roboto',
                                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                          color: colorsList.textColor,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.open_in_new_rounded,
                                          size: 14, color: colorsList.iconColor),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // SECTION 4: ODOMETER & DISTANCE
              _sectionCard(
                stepNumber: '4',
                title: 'Odometer & distance',
                context: context,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const FieldLabel(text: 'Starting odometer (km)'),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: widget.controller
                                    .tripStartOdometerController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                  color: const Color(0xFF0A2342),
                                ),
                                decoration: _inputDecoration(context, hint: '1000'),
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const FieldLabel(text: 'Ending odometer (km)'),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: widget
                                    .controller.tripEndOdometerController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                  color: const Color(0xFF0A2342),
                                ),
                                decoration: _inputDecoration(context, hint: '2500'),
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'From the last verified trip.',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(11) : rs.sp(11),
                        color: colorsList.textHintColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const FieldLabel(text: 'Actual distance (km)'),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(10),
                                  border:
                                      Border.all(color: colorsList.borderColor),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Builder(
                                        builder: (_) {
                                          final start = double.tryParse(widget
                                                  .controller
                                                  .tripStartOdometerController
                                                  .text
                                                  .trim()) ??
                                              0.0;
                                          final end = double.tryParse(widget
                                                  .controller
                                                  .tripEndOdometerController
                                                  .text
                                                  .trim()) ??
                                              0.0;
                                          final odoKm = (end > start)
                                              ? (end - start)
                                              : 0.0;
                                          final displayText = odoKm > 0
                                              ? _formatNum(odoKm)
                                              : (widget
                                                      .controller
                                                      .calculatedDistance
                                                      .value
                                                      ?.distanceText ??
                                                  '—');

                                          return Text(
                                            displayText,
                                            style: TextStyle(
                                              fontFamily: 'Roboto',
                                              color: const Color(0xFF0A2342),
                                              fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    Text(
                                      'ODOMETER',
                                      style: TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: isTablet ? rs.sp(10) : rs.sp(10),
                                        color: colorsList.textHintColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Obx(() {
                          final loading =
                              widget.controller.isCalculatingDistance.value;
                          return Padding(
                            padding: const EdgeInsets.only(top: 22),
                            child: OutlinedButton.icon(
                              onPressed: loading ? null : _calculate,
                              icon: const Icon(Icons.alt_route_rounded,
                                  size: 16),
                              label: Text(
                                loading ? 'Calculating…' : 'Calculate route',
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: colorsList.textColor,
                                side: BorderSide(
                                    color: colorsList.borderColor),
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ending minus starting odometer. This is the recorded distance.',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(11) : rs.sp(11),
                        color: colorsList.textHintColor,
                      ),
                    ),
                    _buildOdometerComparisonBanner(context),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // SECTION 5: NOTES
              _sectionCard(
                stepNumber: '5',
                title: 'Notes',
                context: context,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel(text: 'Notes'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: widget.controller.tripNotesController,
                      maxLines: 3,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        color: const Color(0xFF0A2342),
                      ),
                      decoration: _inputDecoration(context,
                          hint: 'Add trip notes...'),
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
                              'Save Trip',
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

  Widget _sectionCard({
    required String stepNumber,
    required String title,
    required BuildContext context,
    required Widget child,
  }) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Container(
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
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    stepNumber,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: colorsList.textColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: isTablet ? rs.sp(14) : rs.sp(13.5),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF0A2342),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(BuildContext context,
      {String? hint, Widget? suffixIcon}) {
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

  String _formatDateUI(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatNum(double num) {
    if (num == num.roundToDouble()) {
      return num.toInt().toString();
    }
    return num.toStringAsFixed(1);
  }
}
