import 'package:docelix_mobileapp/controllers/vehicle_details_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OverviewTab extends StatelessWidget {
  const OverviewTab({super.key, required this.controller});

  final VehicleDetailsController controller;

  static String _dash(String? value) {
    if (value == null || value.trim().isEmpty) return '—';
    return value.trim();
  }

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Obx(() {
      final vehicle = controller.vehicle.value;

      final vehicleDetailsRows = [
        _OverviewRowData('Brand', _dash(vehicle.brand)),
        _OverviewRowData('Model', _dash(vehicle.model)),
        _OverviewRowData('Year', vehicle.year?.toString() ?? '—'),
        _OverviewRowData('VIN', _dash(vehicle.vin)),
        _OverviewRowData('Type', vehicle.typeLabel),
        _OverviewRowData('VAT class', vehicle.vatClassificationLabel),
        _OverviewRowData('Insured', vehicle.isInsured ? 'Yes' : 'No'),
      ];

      final purchaseRows = [
        _OverviewRowData('Price', controller.formatMoney(vehicle.purchasePrice)),
        _OverviewRowData('Date', controller.formatDate(vehicle.purchaseDate)),
        _OverviewRowData(
          'Linked asset',
          vehicle.assetId != null ? '#${vehicle.assetId}' : '—',
        ),
      ];

      final recordRows = [
        _OverviewRowData('Created', controller.formatDateTime(vehicle.createdAt)),
        _OverviewRowData('Updated', controller.formatDateTime(vehicle.updatedAt)),
        _OverviewRowData('Vehicle ID', '#${vehicle.id}'),
      ];

      final vehicleDetailsCard = _OverviewCard(
        title: 'Vehicle details',
        icon: Icons.directions_car_rounded,
        iconColor: const Color(0xFF2563EB),
        iconBgColor: const Color(0xFFEFF6FF),
        rows: vehicleDetailsRows,
      );

      final purchaseCard = _OverviewCard(
        title: 'Purchase',
        icon: Icons.shopping_bag_outlined,
        iconColor: const Color(0xFF16A34A),
        iconBgColor: const Color(0xFFF0FDF4),
        rows: purchaseRows,
      );

      final recordCard = _OverviewCard(
        title: 'Record',
        icon: Icons.history_rounded,
        iconColor: const Color(0xFF475569),
        iconBgColor: const Color(0xFFF1F5F9),
        rows: recordRows,
      );

      return RefreshIndicator(
        onRefresh: controller.refreshAll,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            isTablet ? rs.s(20) : rs.s(16),
            isTablet ? rs.s(16) : rs.s(12),
            isTablet ? rs.s(20) : rs.s(16),
            rs.s(32),
          ),
          children: [
            if (isTablet)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: vehicleDetailsCard),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        purchaseCard,
                        const SizedBox(height: 16),
                        recordCard,
                      ],
                    ),
                  ),
                ],
              )
            else ...[
              vehicleDetailsCard,
              const SizedBox(height: 14),
              purchaseCard,
              const SizedBox(height: 14),
              recordCard,
            ],
          ],
        ),
      );
    });
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.rows,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final List<_OverviewRowData> rows;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isTablet ? 18 : 16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: isTablet ? 20 : 18,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: const Color(0xFF0A2342),
                  fontSize: isTablet ? rs.sp(15) : rs.sp(15),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: isTablet ? 14 : 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          SizedBox(height: isTablet ? 12 : 8),
          ...rows.map((row) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: isTablet ? 8 : 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: isTablet ? 130 : 110,
                    child: Text(
                      row.label,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: const Color(0xFF64748B),
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.value,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: const Color(0xFF0A2342),
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _OverviewRowData {
  final String label;
  final String value;

  const _OverviewRowData(this.label, this.value);
}
