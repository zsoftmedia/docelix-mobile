import 'package:docelix_mobileapp/controllers/vehicle_details_controller.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/vehicle_details_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OverviewTab extends StatelessWidget {
  const OverviewTab({super.key, required this.controller});

  final VehicleDetailsController controller;

  @override
  Widget build(BuildContext context) {
    final width = designWidth(context);

    return Obx(() {
      final vehicle = controller.vehicle.value;

      return RefreshIndicator(
        onRefresh: controller.refreshAll,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            width * 0.04,
            width * 0.035,
            width * 0.04,
            width * 0.08,
          ),
          children: [
            SectionCard(
              title: 'Vehicle details',
              children: [
                MetaRow(label: 'Brand', value: _dash(vehicle.brand)),
                MetaRow(label: 'Model', value: _dash(vehicle.model)),
                MetaRow(label: 'Year', value: vehicle.year?.toString() ?? '—'),
                MetaRow(label: 'VIN', value: _dash(vehicle.vin)),
                MetaRow(label: 'Type', value: vehicle.typeLabel),
                MetaRow(
                  label: 'VAT class',
                  value: vehicle.vatClassificationLabel,
                ),
                MetaRow(
                  label: 'Insured',
                  value: vehicle.isInsured ? 'Yes' : 'No',
                ),
              ],
            ),
            SizedBox(height: width * 0.035),
            SectionCard(
              title: 'Purchase',
              children: [
                MetaRow(
                  label: 'Price',
                  value: controller.formatMoney(vehicle.purchasePrice),
                ),
                MetaRow(
                  label: 'Date',
                  value: controller.formatDate(vehicle.purchaseDate),
                ),
                MetaRow(
                  label: 'Linked asset',
                  value: vehicle.assetId != null ? '#${vehicle.assetId}' : '—',
                ),
              ],
            ),
            SizedBox(height: width * 0.035),
            SectionCard(
              title: 'Record',
              children: [
                MetaRow(
                  label: 'Created',
                  value: controller.formatDateTime(vehicle.createdAt),
                ),
                MetaRow(
                  label: 'Updated',
                  value: controller.formatDateTime(vehicle.updatedAt),
                ),
                MetaRow(label: 'Vehicle ID', value: '#${vehicle.id}'),
              ],
            ),
          ],
        ),
      );
    });
  }

  static String _dash(String? value) {
    if (value == null || value.trim().isEmpty) return '—';
    return value.trim();
  }
}
