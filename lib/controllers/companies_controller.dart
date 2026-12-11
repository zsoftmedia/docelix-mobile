import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/models/company_model.dart';
import 'package:docelix_mobileapp/services/dio_client.dart';
import 'package:docelix_mobileapp/utils/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CompaniesController extends GetxController {
  final DioClient dioClient = DioClient();

  // Observables
  final RxBool isLoading = true.obs;
  final RxList<CompanyModel> companies = <CompanyModel>[].obs;
  final RxList<CompanyModel> filteredCompanies = <CompanyModel>[].obs;
  final RxString searchQuery = ''.obs;
  final RxInt selectedCompanyId = 0.obs;

  // Search Controller
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    selectedCompanyId.value = SessionManager.accessCompanyid ?? 0;
    fetchCompanies();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  // =========================================================
  // FETCH COMPANIES FROM API
  // =========================================================
  Future<void> fetchCompanies() async {
    try {
      isLoading.value = true;
      selectedCompanyId.value = SessionManager.accessCompanyid ?? 0;
      final accessToken = SessionManager.accessToken;

      if (accessToken == null || accessToken.isEmpty) {
        AppSnackbar.error(title: 'Error', message: 'User is not logged in.');
        isLoading.value = false;
        return;
      }

      final response = await dioClient.getCompanies(accessToken: accessToken);

      if (response.statusCode == 200 && response.data != null) {
        final dynamic data = response.data;
        List<dynamic> rawList = [];

        if (data is List) {
          rawList = data;
        } else if (data is Map && data.containsKey('data') && data['data'] is List) {
          rawList = data['data'];
        }

        final parsedList = rawList
            .whereType<Map>()
            .map((item) => CompanyModel.fromJson(Map<String, dynamic>.from(item)))
            .toList();

        companies.assignAll(parsedList);
        _applySearchFilter();
      } else {
        AppSnackbar.error(title: 'Error', message: 'Failed to fetch companies list.');
      }
    } catch (e) {
      debugPrint('[CompaniesController] fetchCompanies Error: $e');
      AppSnackbar.error(title: 'Error', message: 'An unexpected error occurred while loading companies.');
    } finally {
      isLoading.value = false;
    }
  }

  // =========================================================
  // SEARCH FILTER
  // =========================================================
  void onSearchChanged(String query) {
    searchQuery.value = query;
    _applySearchFilter();
  }

  void clearSearch() {
    searchController.clear();
    onSearchChanged('');
  }

  void _applySearchFilter() {
    final query = searchQuery.value.trim().toLowerCase();

    if (query.isEmpty) {
      filteredCompanies.assignAll(companies);
      return;
    }

    final filtered = companies.where((c) {
      final name = c.name.toLowerCase();
      final legalName = c.legalName?.toLowerCase() ?? '';
      final city = c.city?.toLowerCase() ?? '';
      final country = c.country?.toLowerCase() ?? '';
      final email = c.contactEmail?.toLowerCase() ?? '';
      final vat = c.vatNumber?.toLowerCase() ?? '';

      return name.contains(query) ||
          legalName.contains(query) ||
          city.contains(query) ||
          country.contains(query) ||
          email.contains(query) ||
          vat.contains(query);
    }).toList();

    filteredCompanies.assignAll(filtered);
  }

  // =========================================================
  // SELECT / SWITCH ACTIVE COMPANY
  // =========================================================
  Future<void> selectActiveCompany(CompanyModel company) async {
    try {
      selectedCompanyId.value = company.id;
      await SessionManager.saveCompanyid(company.id);
      await SessionManager.saveCompanyname(company.name);

      if (company.currencyCode != null && company.currencyCode!.isNotEmpty) {
        await SessionManager.saveCorrencycode(company.currencyCode!);
      }

      AppSnackbar.success(
        title: 'Company Switched',
        message: 'Active company set to "${company.name}".',
      );
    } catch (e) {
      debugPrint('[CompaniesController] selectActiveCompany Error: $e');
      AppSnackbar.error(title: 'Error', message: 'Failed to switch active company.');
    }
  }

  // =========================================================
  // OPEN COMPANY PROFILE
  // =========================================================
  Future<void> openCompanyProfile(CompanyModel company) async {
    await selectActiveCompany(company);
    Get.toNamed('/CompanyProfileScreen');
  }
}