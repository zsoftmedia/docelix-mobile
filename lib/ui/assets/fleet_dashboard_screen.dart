import 'package:docelix_mobileapp/controllers/vehicles_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/vehicle_model.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FleetDashboardScreen extends StatefulWidget {
  const FleetDashboardScreen({super.key});

  @override
  State<FleetDashboardScreen> createState() => _FleetDashboardScreenState();
}

class _FleetDashboardScreenState extends State<FleetDashboardScreen> {
  late final VehiclesController controller;

  static const Color _navyText = Color(0xFF0A2342);

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<VehiclesController>()
        ? Get.find<VehiclesController>()
        : Get.put(VehiclesController());
    controller.loadDashboard();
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
          'Fleet Dashboard',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: _navyText,
            fontSize: rs.sp(18),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // ==========================================================
      // BODY (RESPONSIVE FULL WIDTH)
      // ==========================================================
      body: Obx(() {
        if (controller.isLoadingDashboard.value &&
            controller.dashboard.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = controller.dashboard.value ?? const VehicleDashboard();

        return RefreshIndicator(
          onRefresh: controller.loadDashboard,
          child: ResponsivePage(
            maxWidth: rs.isPhone ? null : double.infinity,
            padding: EdgeInsets.zero,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(rs.pagePaddingH),
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = rs.isPhone ? 2 : 4;
                        const double gap = 12.0;
                        final itemWidth =
                            (constraints.maxWidth - gap * (columns - 1)) /
                            columns;

                        final cards = <Widget>[
                          _KpiCard(
                            title: 'Total Vehicles',
                            value: '${data.totalVehicles}',
                            subtitle: '${data.activeVehicles} active',
                            icon: Icons.local_shipping_outlined,
                            iconColor: const Color(0xFF3B82F6),
                          ),
                          _KpiCard(
                            title: 'Total Mileage',
                            value: controller.formatKm(data.totalMileage),
                            icon: Icons.speed_rounded,
                            iconColor: const Color(0xFF12B886),
                          ),
                          _KpiCard(
                            title: 'Fleet Value',
                            value: controller.formatMoney(data.totalFleetValue),
                            icon: Icons.account_balance_wallet_outlined,
                            iconColor: const Color(0xFFF59E0B),
                          ),
                          _KpiCard(
                            title: 'Total Expenses',
                            value: controller.formatMoney(data.totalExpenses),
                            icon: Icons.show_chart_rounded,
                            iconColor: const Color(0xFFEF4444),
                          ),
                        ];
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final card in cards)
                              SizedBox(
                                width: itemWidth,
                                child: card,
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Expense Breakdown',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: _navyText,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _ExpenseRow(
                            label: 'Fuel Costs',
                            value: controller.formatMoney(data.totalFuelCost),
                          ),
                          const Divider(
                            height: 20,
                            color: Color(0xFFF1F5F9),
                          ),
                          _ExpenseRow(
                            label: 'Maintenance & Services',
                            value: controller.formatMoney(
                              data.totalServiceCost,
                            ),
                          ),
                          const Divider(
                            height: 20,
                            color: Color(0xFFF1F5F9),
                          ),
                          _ExpenseRow(
                            label: 'Insurance Policies',
                            value: controller.formatMoney(
                              data.totalInsuranceCost,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    this.subtitle,
  });

  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color iconColor;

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
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: Color(0xFF64748B),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: Color(0xFF0A2342),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Roboto',
              color: Color(0xFF64748B),
              fontSize: 12,
              fontWeight: FontWeight.normal,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Roboto',
            color: Color(0xFF0A2342),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}