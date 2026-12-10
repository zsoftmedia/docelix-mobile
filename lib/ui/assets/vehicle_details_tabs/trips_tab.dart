import 'package:docelix_mobileapp/controllers/vehicle_details_controller.dart';
import 'package:docelix_mobileapp/controllers/vehicles_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/vehicle_model.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/add_trip_screen.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/vehicle_details_widgets.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TripsTab extends StatelessWidget {
  const TripsTab({super.key, required this.controller});

  final VehicleDetailsController controller;

  Future<void> _openAddTrip(BuildContext context) async {
    await showAddTripBottomSheet(context, controller: controller);
  }

  /// Main method inside TripsTab to open the Add Trip bottom sheet immediately.
  static Future<bool?> showAddTripBottomSheet(
    BuildContext context, {
    VehicleDetailsController? controller,
    VehicleModel? vehicle,
  }) async {
    VehicleDetailsController targetController;
    bool isTemporaryController = false;
    String? tempTag;

    if (controller != null) {
      targetController = controller;
      if (targetController.drivers.isEmpty) {
        targetController.loadDrivers();
      }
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

      if (vehiclesCtrl.vehicles.isEmpty) {
        final ctrl = targetController;
        vehiclesCtrl.loadVehicles(showLoader: false).then((_) {
          if (ctrl.vehicle.value.id <= 0 &&
              vehiclesCtrl.vehicles.isNotEmpty) {
            ctrl.vehicle.value = vehiclesCtrl.vehicles.first;
            ctrl.resetTripForm();
            ctrl.loadDrivers();
          }
        });
      }

      if (targetController.drivers.isEmpty) {
        targetController.loadDrivers();
      }
    }

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddTripScreen(controller: targetController),
      ),
    );

    if (isTemporaryController && tempTag != null) {
      final tagToDelete = tempTag;
      Future.delayed(const Duration(milliseconds: 500), () {
        if (Get.isRegistered<VehicleDetailsController>(tag: tagToDelete)) {
          Get.delete<VehicleDetailsController>(tag: tagToDelete, force: true);
        }
      });
    }

    return result;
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

/// Helper to open the Add Trip screen from anywhere (e.g. Dashboard, Vehicle Details)
Future<bool?> showAddTripBottomSheet(
  BuildContext context, {
  VehicleDetailsController? controller,
  VehicleModel? vehicle,
}) {
  return TripsTab.showAddTripBottomSheet(
    context,
    controller: controller,
    vehicle: vehicle,
  );
}
