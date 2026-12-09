import 'package:docelix_mobileapp/controllers/vehicle_details_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/vehicle_model.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/documents_tab.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/drivers_tab.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/fuel_tab.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/insurance_tab.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/overview_tab.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/services_tab.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/trips_tab.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/vehicle_details_widgets.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

export 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/trips_tab.dart';

class VehicleDetailsScreen extends StatefulWidget {
  const VehicleDetailsScreen({super.key});

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final VehicleDetailsController controller;
  late final TabController tabController;
  late final String _tag;

  static const _tabs = [
    'Overview',
    'Drivers',
    'Trip History',
    'Fuel Logs',
    'Services',
    'Insurance',
    'Documents',
  ];

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    final initial = arg is VehicleModel
        ? arg
        : const VehicleModel(
      id: 0,
      companyId: 0,
      name: 'Vehicle',
      vehicleType: 'car',
      status: 'active',
      currentKm: 0,
    );

    _tag = 'vehicle_${initial.id}';
    controller = Get.put(
      VehicleDetailsController(initialVehicle: initial),
      tag: _tag,
    );
    tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    Get.delete<VehicleDetailsController>(tag: _tag);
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
              color: Color(0xFF0A2342),
            ),
          ),
        ),
        title: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                controller.vehicle.value.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: const Color(0xFF0A2342),
                  fontSize: rs.sp(17),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                controller.vehicle.value.plateNumber?.isNotEmpty == true
                    ? controller.vehicle.value.plateNumber!
                    : 'No plate',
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
        actions: [
          Obx(
            () => controller.isLoading.value
                ? const Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    tooltip: 'Refresh',
                    onPressed: controller.refreshAll,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Color(0xFF0A2342),
                      size: 20,
                    ),
                  ),
          ),
          const SizedBox(width: 4),
        ],
      ),

      // ==========================================================
      // BODY (RESPONSIVE FULL WIDTH)
      // ==========================================================
      body: ResponsivePage(
        maxWidth: rs.isPhone ? null : double.infinity,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: const Color(0xFFF8FAFC),
              padding: EdgeInsets.fromLTRB(
                rs.pagePaddingH,
                rs.s(8),
                rs.pagePaddingH,
                rs.s(12),
              ),
              child: _SummaryCard(controller: controller),
            ),
            Container(
              width: double.infinity,
              color: Colors.white,
              child: TabBar(
                controller: tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                padding: EdgeInsets.symmetric(horizontal: rs.s(8)),
                labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                labelColor: colorsList.colorButton,
                unselectedLabelColor: const Color(0xFF64748B),
                indicatorColor: colorsList.colorButton,
                indicatorWeight: 2.5,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: const Color(0xFFE2E8F0),
                labelStyle: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 13,
                  fontWeight: FontWeight.normal,
                ),
                tabs: _tabs.map((t) => Tab(height: 40, text: t)).toList(),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: [
                  OverviewTab(controller: controller),
                  DriversTab(controller: controller),
                  TripsTab(controller: controller),
                  FuelTab(controller: controller),
                  ServicesTab(controller: controller),
                  InsuranceTab(controller: controller),
                  DocumentsTab(controller: controller),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.controller});

  final VehicleDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final width = designWidth(context);

    return Obx(() {
      final vehicle = controller.vehicle.value;
      final statusColor = vehicle.isActive
          ? const Color(0xFF16A34A)
          : colorsList.secondaryText;

      return Container(
        padding: EdgeInsets.all(width * 0.035),
        decoration: BoxDecoration(
          color: colorsList.colorBoxDecoration.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colorsList.borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: width * 0.1,
              height: width * 0.1,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: colorsList.borderColor),
              ),
              child: Icon(
                Icons.directions_car_outlined,
                color: colorsList.colorButton,
                size: width * 0.048,
              ),
            ),
            SizedBox(width: width * 0.03),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.brandModelLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                      MiniChip(label: vehicle.statusLabel, color: statusColor),
                      Text(
                        vehicle.typeLabel,
                        style: TextStyle(
                          color: colorsList.secondaryText,
                          fontSize: width.fontSizeW(0.026),
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      Text(
                        '·',
                        style: TextStyle(color: colorsList.mutedTextColor),
                      ),
                      Text(
                        vehicle.kmLabel,
                        style: TextStyle(
                          color: colorsList.secondaryText,
                          fontSize: width.fontSizeW(0.026),
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
