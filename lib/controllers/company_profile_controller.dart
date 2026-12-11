import 'dart:io';
import 'package:dio/dio.dart';
import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/models/company_model.dart';
import 'package:docelix_mobileapp/services/dio_client.dart';
import 'package:docelix_mobileapp/utils/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class CompanyProfileController extends GetxController {
  final DioClient dioClient = DioClient();

  // Observables
  final RxBool isLoading = true.obs;
  final RxBool isSaving = false.obs;

  final Rxn<CompanyModel> companyModel = Rxn<CompanyModel>();
  final RxString companyLogoUrl = ''.obs;
  final Rxn<File> selectedLogoFile = Rxn<File>();

  final RxString myRole = 'Owner'.obs;
  final RxString companyCurrency = 'EUR'.obs;
  final RxString companyNameHeader = ''.obs;

  // Form Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController legalNameController = TextEditingController();
  final TextEditingController contactEmailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController websiteController = TextEditingController();
  final TextEditingController addressLine1Controller = TextEditingController();
  final TextEditingController addressLine2Controller = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController vatNumberController = TextEditingController();
  final TextEditingController taxIdController = TextEditingController();
  final TextEditingController ibanController = TextEditingController();
  final TextEditingController bicController = TextEditingController();
  final TextEditingController footerController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchCompanyProfile();
  }

  @override
  void onClose() {
    nameController.dispose();
    legalNameController.dispose();
    contactEmailController.dispose();
    phoneController.dispose();
    websiteController.dispose();
    addressLine1Controller.dispose();
    addressLine2Controller.dispose();
    cityController.dispose();
    postalCodeController.dispose();
    countryController.dispose();
    vatNumberController.dispose();
    taxIdController.dispose();
    ibanController.dispose();
    bicController.dispose();
    footerController.dispose();
    super.onClose();
  }

  // =========================================================
  // FETCH COMPANY PROFILE
  // =========================================================
  Future<void> fetchCompanyProfile() async {
    try {
      isLoading.value = true;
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

        if (rawList.isNotEmpty) {
          final targetId = SessionManager.accessCompanyid ?? 0;
          Map<String, dynamic>? targetMap;

          for (final item in rawList) {
            if (item is Map) {
              final Map<String, dynamic> map = Map<String, dynamic>.from(item);
              final id = map['id'] is int ? map['id'] : int.tryParse(map['id']?.toString() ?? '0');
              if (id == targetId) {
                targetMap = map;
                break;
              }
            }
          }

          targetMap ??= Map<String, dynamic>.from(rawList.first);

          final company = CompanyModel.fromJson(targetMap);
          companyModel.value = company;
          _populateFormFields(company);
        }
      } else {
        AppSnackbar.error(title: 'Error', message: 'Failed to fetch company profile.');
      }
    } catch (e) {
      debugPrint('[CompanyProfileController] fetchCompanyProfile Error: $e');
      AppSnackbar.error(title: 'Error', message: 'An unexpected error occurred while loading company profile.');
    } finally {
      isLoading.value = false;
    }
  }

  void _populateFormFields(CompanyModel company) {
    companyNameHeader.value = company.name;
    myRole.value = (company.myRole?.isNotEmpty == true) ? company.myRole!.capitalizeFirst! : 'Owner';
    companyCurrency.value = (company.currencyCode?.isNotEmpty == true) ? company.currencyCode!.toUpperCase() : 'EUR';
    companyLogoUrl.value = company.logoUrl ?? '';

    nameController.text = company.name;
    legalNameController.text = company.legalName ?? '';
    contactEmailController.text = company.contactEmail ?? '';
    phoneController.text = company.phoneNumber ?? company.telNumber ?? '';
    websiteController.text = company.website ?? '';
    addressLine1Controller.text = company.addressLine1 ?? '';
    addressLine2Controller.text = company.addressLine2 ?? '';
    cityController.text = company.city ?? '';
    postalCodeController.text = company.postalCode ?? '';
    countryController.text = company.country ?? company.countryCode ?? '';
    vatNumberController.text = company.vatNumber ?? '';
    taxIdController.text = company.taxId ?? '';
    ibanController.text = company.iban ?? '';
    bicController.text = company.bic ?? '';
    footerController.text = company.footer ?? '';
  }

  // =========================================================
  // CHANGE LOGO
  // =========================================================
  Future<void> changeCompanyLogo() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        selectedLogoFile.value = File(image.path);
      }
    } catch (e) {
      debugPrint('[CompanyProfileController] Image Pick Error: $e');
      AppSnackbar.error(title: 'Error', message: 'Failed to pick image.');
    }
  }

  // =========================================================
  // SAVE CHANGES
  // =========================================================
  Future<void> saveChanges() async {
    final companyId = companyModel.value?.id ?? SessionManager.accessCompanyid;
    final accessToken = SessionManager.accessToken;

    if (accessToken == null || accessToken.isEmpty || companyId == null || companyId == 0) {
      AppSnackbar.error(title: 'Error', message: 'Session data invalid or missing.');
      return;
    }

    if (nameController.text.trim().isEmpty) {
      AppSnackbar.error(title: 'Required', message: 'Company name cannot be empty.');
      return;
    }

    try {
      isSaving.value = true;

      final Map<String, dynamic> updateData = {
        'name': nameController.text.trim(),
        'legal_name': legalNameController.text.trim(),
        'contact_email': contactEmailController.text.trim(),
        'phone_number': phoneController.text.trim(),
        'website': websiteController.text.trim(),
        'address_line1': addressLine1Controller.text.trim(),
        'address_line2': addressLine2Controller.text.trim(),
        'city': cityController.text.trim(),
        'postal_code': postalCodeController.text.trim(),
        'country': countryController.text.trim(),
        'vat_number': vatNumberController.text.trim(),
        'tax_id': taxIdController.text.trim(),
        'iban': ibanController.text.trim(),
        'bic': bicController.text.trim(),
        'footer': footerController.text.trim(),
      };

      final response = await dioClient.updateCompany(
        accessToken: accessToken,
        companyId: companyId,
        data: updateData,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        companyNameHeader.value = nameController.text.trim();
        await SessionManager.saveCompanyname(nameController.text.trim());
        AppSnackbar.success(title: 'Success', message: 'Company profile updated successfully.');
      } else {
        AppSnackbar.error(title: 'Error', message: 'Failed to update company profile.');
      }
    } on DioException catch (e) {
      debugPrint('[CompanyProfileController] Dio Error: ${e.response?.data}');
      final msg = e.response?.data?['message']?.toString() ?? 'Failed to update company profile.';
      AppSnackbar.error(title: 'Error', message: msg);
    } catch (e) {
      debugPrint('[CompanyProfileController] Save Error: $e');
      AppSnackbar.error(title: 'Error', message: 'An unexpected error occurred while saving.');
    } finally {
      isSaving.value = false;
    }
  }
}