import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:docelix_mobileapp/components/app_button.dart';
import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/components/app_textfield.dart';
import 'package:docelix_mobileapp/controllers/invoices_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/client_model.dart';
import 'package:docelix_mobileapp/models/invoice_item_model.dart';
import 'package:docelix_mobileapp/models/invoices_model.dart';
import 'package:docelix_mobileapp/services/dio_client.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:docelix_mobileapp/utils/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

class InvoicesDetailsController extends GetxController {
  final DioClient dioClient = DioClient();

  final RxBool isLoading = false.obs;
  final RxBool isSendingEmail = false.obs;
  final RxBool isDownloadingPdf = false.obs;
  final RxString downloadProgressMessage = 'Downloading PDF...'.obs;

  /// Selected invoice
  final Rxn<InvoicesModel> invoice = Rxn<InvoicesModel>();

  /// Selected client
  final Rxn<ClientModel> client = Rxn<ClientModel>();

  /// Invoice item list
  final RxList<InvoiceItemModel> invoiceItems =
      <InvoiceItemModel>[].obs;

  @override
  void onInit() {
    super.onInit();

    // ============================================================
    // RECEIVE INVOICE FROM PREVIOUS SCREEN
    // ============================================================

    if (Get.arguments is InvoicesModel) {
      invoice.value = Get.arguments as InvoicesModel;

      // Load invoice items
      getInvoiceItems();

      // Load client information
      getClient();
    }
  }

  // ============================================================
  // CURRENCY & FORMATTING
  // ============================================================

  String getCurrencySymbol(String? code) {
    final String rawCode = (code != null && code.trim().isNotEmpty)
        ? code.trim().toUpperCase()
        : (invoice.value?.currencyCode.trim().toUpperCase() ??
            SessionManager.accessCorrencycode?.trim().toUpperCase() ??
            'EUR');

    switch (rawCode) {
      case 'EUR':
        return '€';
      case 'USD':
        return '\$';
      case 'GBP':
        return '£';
      case 'INR':
        return '₹';
      case 'CAD':
        return 'CA\$';
      case 'AUD':
        return 'A\$';
      case 'CHF':
        return 'CHF';
      case 'JPY':
        return '¥';
      case 'PKR':
        return 'Rs.';
      default:
        return rawCode;
    }
  }

  String formatCurrency(num? amount, [String? currencyCode]) {
    final double value = (amount ?? 0).toDouble();
    final String symbol = getCurrencySymbol(currencyCode);

    final parts = value.toStringAsFixed(2).split('.');
    final integerPart = parts[0];
    final decimalPart = parts[1];

    final formattedInteger = integerPart.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );

    return '$symbol$formattedInteger.$decimalPart';
  }

  // ============================================================
  // SET INVOICE
  // ============================================================

  void setInvoice(InvoicesModel value) {
    invoice.value = value;

    // Load items for selected invoice
    getInvoiceItems();
  }

  // ============================================================
  // GET CLIENT
  // ============================================================

  Future<void> getClient() async {
    if (invoice.value == null) {
      return;
    }

    try {
      isLoading.value = true;

      final accessToken = SessionManager.accessToken;
      final companyId = SessionManager.accessCompanyid;

      if (accessToken == null || accessToken.isEmpty) {
        AppSnackbar.error(
          title: 'Error',
          message: 'Access token is not available.',
        );
        return;
      }

      if (companyId == null) {
        AppSnackbar.error(
          title: 'Error',
          message: 'Company ID is not available.',
        );
        return;
      }

      final int clientId = invoice.value!.clientId;
      final int companyIdInt = int.parse(companyId.toString());

      final response = await dioClient.getClients(
        companyId: companyIdInt,
        accessToken: accessToken,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;

        final List<ClientModel> clients = data
            .map(
              (json) => ClientModel.fromJson(
                json as Map<String, dynamic>,
              ),
            )
            .toList();

        final ClientModel? selectedClient = clients.cast<ClientModel?>().firstWhere(
              (item) => item!.id == clientId,
          orElse: () => null,
        );

        client.value = selectedClient;
      } else {
        client.value = null;
      }
    } catch (e) {
      client.value = null;
      debugPrint('Get Client Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // GET INVOICE ITEMS
  // ============================================================

  Future<void> getInvoiceItems() async {
    if (invoice.value == null) {
      return;
    }

    try {
      isLoading.value = true;

      final accessToken = SessionManager.accessToken;

      if (accessToken == null || accessToken.isEmpty) {
        AppSnackbar.error(
          title: 'Error',
          message: 'Access token is not available.',
        );
        return;
      }

      final int invoiceId = invoice.value!.id;

      final response = await dioClient.getInvoiceItems(
        invoiceId: invoiceId,
        accessToken: accessToken,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;

        invoiceItems.assignAll(
          data.map(
            (json) => InvoiceItemModel.fromJson(
              json as Map<String, dynamic>,
            ),
          ),
        );
      } else {
        invoiceItems.clear();
      }
    } catch (e) {
      invoiceItems.clear();
      debugPrint('Get Invoice Items Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> refreshInvoice() async {
    await getInvoiceItems();
  }

  // ============================================================
  // UPDATE INVOICE STATUS
  // ============================================================

  final RxBool isUpdatingStatus = false.obs;

  Future<void> updateInvoiceStatus(String newStatus) async {
    final selectedInvoice = invoice.value;

    if (selectedInvoice == null) {
      AppSnackbar.error(
        title: 'Error',
        message: 'No invoice selected.',
      );
      return;
    }

    try {
      isUpdatingStatus.value = true;

      final accessToken = SessionManager.accessToken;
      final companyId = SessionManager.accessCompanyid;

      if (accessToken == null || accessToken.isEmpty) {
        AppSnackbar.error(
          title: 'Error',
          message: 'Access token is not available.',
        );
        return;
      }

      if (companyId == null) {
        AppSnackbar.error(
          title: 'Error',
          message: 'Company ID is not available.',
        );
        return;
      }

      final int companyIdInt = int.parse(companyId.toString());
      final int invoiceId = selectedInvoice.id;
      final String targetStatus = newStatus.toLowerCase().trim();

      final response = await dioClient.updateInvoiceStatus(
        invoiceId: invoiceId,
        companyId: companyIdInt,
        status: targetStatus,
        accessToken: accessToken,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map && response.data['data'] is Map) {
          final updatedData =
              Map<String, dynamic>.from(response.data['data'] as Map);
          invoice.value = InvoicesModel.fromJson(updatedData);
        } else if (response.data is Map) {
          final updatedData =
              Map<String, dynamic>.from(response.data as Map);
          invoice.value = InvoicesModel.fromJson(updatedData);
        }

        AppSnackbar.success(
          title: 'Success',
          message:
              'Invoice status updated to ${invoice.value?.status ?? targetStatus}.',
        );

        if (Get.isRegistered<InvoicesController>()) {
          Get.find<InvoicesController>().refreshInvoices();
        }
      } else {
        AppSnackbar.error(
          title: 'Update Failed',
          message: 'Unable to update invoice status.',
        );
      }
    } on DioException catch (e) {
      String message = 'Unable to update invoice status.';

      if (e.response?.data is Map) {
        message = e.response?.data['message']?.toString() ??
            e.response?.data['error']?.toString() ??
            message;
      }

      AppSnackbar.error(
        title: 'Update Failed',
        message: message,
      );
    } catch (e) {
      AppSnackbar.error(
        title: 'Error',
        message: 'Something went wrong while updating invoice status.',
      );
    } finally {
      isUpdatingStatus.value = false;
    }
  }

  // ============================================================
  // SHOW STATUS SELECTION SHEET
  // ============================================================

  void showStatusSelectionSheet([BuildContext? context]) {
    final ctx = context ?? Get.context;
    if (ctx == null) return;

    final currentStatus =
        (invoice.value?.status ?? 'draft').toLowerCase().trim();

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (builderCtx) {
        final rs = builderCtx.rs;
        final isTablet = rs.isTabletOrLarger;

        final sheetChild = Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 25),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(22),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD0D5DD),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Change Invoice Status',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.normal,
                  color: Color(0xFF0A2342),
                ),
              ),
              const SizedBox(height: 14),
              _statusOptionTile(
                title: 'Sent',
                statusKey: 'sent',
                icon: Icons.send_rounded,
                color: const Color(0xFF2563EB),
                isCurrent: currentStatus == 'sent',
              ),
              _statusOptionTile(
                title: 'Paid',
                statusKey: 'paid',
                icon: Icons.check_circle_outline_rounded,
                color: const Color(0xFF16A34A),
                isCurrent: currentStatus == 'paid',
              ),
              _statusOptionTile(
                title: 'Overdue',
                statusKey: 'overdue',
                icon: Icons.priority_high_rounded,
                color: const Color(0xFFDC2626),
                isCurrent: currentStatus == 'overdue',
              ),
              _statusOptionTile(
                title: 'Cancelled',
                statusKey: 'cancelled',
                icon: Icons.cancel_outlined,
                color: const Color(0xFF64748B),
                isCurrent: currentStatus == 'cancelled',
              ),
            ],
          ),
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

  Widget _statusOptionTile({
    required String title,
    required String statusKey,
    required IconData icon,
    required Color color,
    required bool isCurrent,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCurrent ? color : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.normal,
            color: color,
          ),
        ),
        trailing:
            isCurrent ? Icon(Icons.check_rounded, color: color) : null,
        onTap: () {
          Get.back();
          if (!isCurrent) {
            updateInvoiceStatus(statusKey);
          }
        },
      ),
    );
  }

  // ==============================================================
  // DELETE INVOICE
  // ==============================================================

  Future<void> deleteInvoice() async {
    if (invoice.value == null) return;

    try {
      isLoading.value = true;

      final accessToken = SessionManager.accessToken;
      final companyId = SessionManager.accessCompanyid;

      if (accessToken == null || accessToken.isEmpty) {
        AppSnackbar.error(
          title: 'Error',
          message: 'Access token is not available.',
        );
        return;
      }

      if (companyId == null) {
        AppSnackbar.error(
          title: 'Error',
          message: 'Company ID is not available.',
        );
        return;
      }

      final int companyIdInt = int.parse(companyId.toString());
      final int invoiceId = invoice.value!.id;

      try {
        await dioClient.deleteInvoiceJournalEntries(
          companyId: companyIdInt,
          sourceId: invoiceId,
          sourceType: 'invoice_issue',
          accessToken: accessToken,
        );
      } catch (e) {
        debugPrint('Ledger journal entries delete warning: $e');
      }

      final invoiceResponse = await dioClient.deleteInvoice(
        invoiceId: invoiceId,
        accessToken: accessToken,
      );

      if (invoiceResponse.statusCode == 200 ||
          invoiceResponse.statusCode == 201 ||
          invoiceResponse.statusCode == 204) {

        while (Get.isDialogOpen == true || Get.isBottomSheetOpen == true) {
          Get.back();
        }

        Get.back(result: true);

        AppSnackbar.success(
          title: 'Success',
          message: 'Invoice deleted successfully.',
        );

        if (Get.isRegistered<InvoicesController>()) {
          Get.find<InvoicesController>().refreshInvoices();
        }
      } else {
        AppSnackbar.error(
          title: 'Delete Failed',
          message: 'Unable to delete invoice.',
        );
      }
    } on DioException catch (e) {
      String message = 'Unable to delete invoice.';

      if (e.response?.data is Map) {
        message = e.response?.data['message'] ??
            e.response?.data['error'] ??
            message;
      }

      AppSnackbar.error(
        title: 'Error',
        message: message,
      );
    } catch (e) {
      AppSnackbar.error(
        title: 'Error',
        message: 'Something went wrong while deleting the invoice.',
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // DELETE CONFIRMATION
  // ============================================================

  void showDeleteConfirmation() {
    Get.dialog(
      ResponsiveDialogBody(
        child: AlertDialog(
          title: const Text('Delete Invoice'),
          content: const Text(
            'Are you sure you want to delete this invoice?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Get.back();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Get.back();
                deleteInvoice();
              },
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SHOW SEND INVOICE EMAIL DIALOG
  // ============================================================

  void showSendInvoiceDialog() {
    final selectedInvoice = invoice.value;

    if (selectedInvoice == null) {
      AppSnackbar.error(
        title: 'Error',
        message: 'No invoice selected.',
      );
      return;
    }

    final toEmailController = TextEditingController(
      text: client.value?.email?.trim() ?? '',
    );

    final subjectController = TextEditingController(
      text: 'Invoice #${selectedInvoice.invoiceNumber}',
    );

    final companyName = SessionManager.accessCompanyname?.toString() ?? '';

    final bodyController = TextEditingController(
      text: 'Hello,\n\n'
          'Please find your invoice #${selectedInvoice.invoiceNumber}.\n\n'
          'Best regards,\n'
          '$companyName',
    );

    Get.dialog(
      ResponsiveDialogBody(
        child: Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.email_outlined,
                    color: colorsList.iconColor,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Send Invoice Email',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: colorsList.textColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: colorsList.iconColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const Text(
                'To Email *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colorsList.textColor,
                ),
              ),
              const SizedBox(height: 6),
              AppTextField(
                controller: toEmailController,
                hintText: 'client@example.com',
                prefixIcon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 14),

              const Text(
                'Subject *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colorsList.textColor,
                ),
              ),
              const SizedBox(height: 6),
              AppTextField(
                controller: subjectController,
                hintText: 'Email subject',
                prefixIcon: Icons.subject_rounded,
              ),

              const SizedBox(height: 14),

              const Text(
                'Message *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colorsList.textColor,
                ),
              ),
              const SizedBox(height: 6),
              AppTextField(
                controller: bodyController,
                hintText: 'Email message body...',
                prefixIcon: Icons.notes_rounded,
                maxLines: 4,
              ),

              const SizedBox(height: 22),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: const BorderSide(
                          color: colorsList.borderColor,
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(
                      () => AppButton(
                        text: isSendingEmail.value
                            ? 'Sending...'
                            : 'Send Email',
                        icon: Icons.send_rounded,
                        height: 48,
                        backgroundColor: colorsList.colorButton,
                        foregroundColor: Colors.white,
                        borderRadius: 10,
                        isLoading: isSendingEmail.value,
                        onPressed: () {
                          sendCustomInvoiceEmail(
                            invoiceId: selectedInvoice.id,
                            to: toEmailController.text.trim(),
                            subject: subjectController.text.trim(),
                            body: bodyController.text.trim(),
                          );
                        },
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
      barrierDismissible: false,
    );
  }

  // ============================================================
  // SEND INVOICE EMAIL API
  // ============================================================

  Future<void> sendCustomInvoiceEmail({
    required int invoiceId,
    required String to,
    required String subject,
    required String body,
  }) async {
    if (to.isEmpty || subject.isEmpty || body.isEmpty) {
      AppSnackbar.error(
        title: 'Validation Error',
        message: 'Missing email, subject OR message.',
      );
      return;
    }

    if (!GetUtils.isEmail(to)) {
      AppSnackbar.error(
        title: 'Validation Error',
        message: 'Please enter a valid email address.',
      );
      return;
    }

    final accessToken = SessionManager.accessToken;
    final companyId = SessionManager.accessCompanyid;

    if (accessToken == null || accessToken.isEmpty) {
      AppSnackbar.error(
        title: 'Error',
        message: 'Access token is not available.',
      );
      return;
    }

    if (companyId == null) {
      AppSnackbar.error(
        title: 'Error',
        message: 'Company ID is not available.',
      );
      return;
    }

    try {
      isSendingEmail.value = true;

      final int companyIdInt = int.parse(companyId.toString());

      final response = await dioClient.sendInvoice(
        invoiceId: invoiceId,
        companyId: companyIdInt,
        to: to,
        subject: subject,
        text: body,
        accessToken: accessToken,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 202 ||
          response.statusCode == 204) {
        Get.back();

        AppSnackbar.success(
          title: 'Success',
          message: 'Invoice email sent successfully.',
        );
      } else {
        AppSnackbar.error(
          title: 'Send Failed',
          message: 'Unable to send invoice email.',
        );
      }
    } on DioException catch (e) {
      String message = 'Unable to send invoice email.';

      if (e.response?.data is Map) {
        message = e.response?.data['message']?.toString() ??
            e.response?.data['error']?.toString() ??
            message;
      }

      AppSnackbar.error(
        title: 'Send Failed',
        message: message,
      );
    } catch (e) {
      AppSnackbar.error(
        title: 'Error',
        message: 'Something went wrong while sending invoice email.',
      );
    } finally {
      isSendingEmail.value = false;
    }
  }

  // ============================================================
  // DOWNLOAD INVOICE PDF
  // ============================================================

  Future<void> downloadInvoicePdf() async {
    final selectedInvoice = invoice.value;

    if (selectedInvoice == null) {
      AppSnackbar.error(
        title: 'Error',
        message: 'No invoice selected.',
      );
      return;
    }

    final accessToken = SessionManager.accessToken;

    if (accessToken == null || accessToken.isEmpty) {
      AppSnackbar.error(
        title: 'Error',
        message: 'Access token is not available.',
      );
      return;
    }

    try {
      isDownloadingPdf.value = true;
      downloadProgressMessage.value = 'Downloading PDF file...';
      isLoading.value = true;

      final invoiceId = selectedInvoice.id;

      debugPrint('Downloading PDF for invoice ID: $invoiceId');

      Uint8List? pdfBytes;

      try {
        final companyId = selectedInvoice.companyId > 0
            ? selectedInvoice.companyId
            : SessionManager.accessCompanyid;

        final response = await dioClient.downloadInvoicePdf(
          invoiceId: invoiceId,
          accessToken: accessToken,
          companyId: companyId,
        );

        debugPrint('PDF Response Status: ${response.statusCode}');
        debugPrint('PDF Response Data: ${response.data}');

        if (response.statusCode == 200 || response.statusCode == 201) {
          Map<String, dynamic>? jsonMap;

          if (response.data is Map) {
            jsonMap = Map<String, dynamic>.from(response.data as Map);
          } else if (response.data is String) {
            final String strData = (response.data as String).trim();
            if (strData.startsWith('{')) {
              jsonMap = Map<String, dynamic>.from(json.decode(strData) as Map);
            } else if (strData.startsWith('%PDF')) {
              pdfBytes = Uint8List.fromList(utf8.encode(strData));
            }
          } else if (response.data is List) {
            final List<int> bytesList = List<int>.from(response.data as List);
            final String decodedStr = utf8.decode(bytesList, allowMalformed: true);

            if (decodedStr.trim().startsWith('{')) {
              jsonMap = Map<String, dynamic>.from(json.decode(decodedStr) as Map);
            } else if (decodedStr.startsWith('%PDF')) {
              pdfBytes = Uint8List.fromList(bytesList);
            }
          }

          if (jsonMap != null) {
            final String pdfUrl = (jsonMap['download_url'] ?? jsonMap['pdf_url'] ?? '').toString().trim();

            if (pdfUrl.isNotEmpty) {
              debugPrint('Downloading PDF bytes from URL: $pdfUrl');

              final pdfFileResponse = await dioClient.downloadFileBytes(pdfUrl);
              if (pdfFileResponse.statusCode == 200 && pdfFileResponse.data != null) {
                pdfBytes = Uint8List.fromList(pdfFileResponse.data!);
              } else {
                final freshDio = Dio();
                final fallbackResponse = await freshDio.get<List<int>>(
                  pdfUrl,
                  options: Options(responseType: ResponseType.bytes),
                );
                if (fallbackResponse.statusCode == 200 && fallbackResponse.data != null) {
                  pdfBytes = Uint8List.fromList(fallbackResponse.data!);
                }
              }
            }
          }
        }
      } on DioException catch (e) {
        debugPrint('Server /invoices/$invoiceId/pdf DioException [${e.response?.statusCode}]: ${e.response?.data}');
      } catch (e) {
        debugPrint('Server /invoices/$invoiceId/pdf error: $e');
      }

      if (pdfBytes != null && pdfBytes.isNotEmpty) {
        _showDownloadSuccessDialog(pdfBytes, selectedInvoice);
      } else {
        AppSnackbar.error(
          title: 'Download Failed',
          message: 'Unable to download invoice PDF from server.',
        );
      }
    } catch (e) {
      debugPrint('Unexpected PDF Download Error: $e');

      AppSnackbar.error(
        title: 'Error',
        message: 'Something went wrong while downloading the PDF.',
      );
    } finally {
      isLoading.value = false;
      isDownloadingPdf.value = false;
    }
  }

  // ============================================================
  // DOWNLOAD e-INVOICE (ZUGFeRD) XML
  // ============================================================

  Future<void> downloadEInvoice() async {
    final selectedInvoice = invoice.value;

    if (selectedInvoice == null) {
      AppSnackbar.error(
        title: 'Error',
        message: 'No invoice selected.',
      );
      return;
    }

    final accessToken = SessionManager.accessToken;

    if (accessToken == null || accessToken.isEmpty) {
      AppSnackbar.error(
        title: 'Error',
        message: 'Access token is not available.',
      );
      return;
    }

    try {
      isDownloadingPdf.value = true;
      downloadProgressMessage.value = 'Downloading e-Invoice...';
      isLoading.value = true;

      final invoiceId = selectedInvoice.id;

      final response = await dioClient.downloadEInvoice(
        invoiceId: invoiceId,
        accessToken: accessToken,
      );

      if (response.data != null && response.data!.isNotEmpty) {
        final xmlBytes = Uint8List.fromList(response.data!);

        final directory = await getApplicationDocumentsDirectory();

        final invoiceNumber =
            selectedInvoice.invoiceNumber.isNotEmpty ? selectedInvoice.invoiceNumber : invoiceId.toString();

        final filePath = '${directory.path}/INV-$invoiceNumber.xml';
        final file = File(filePath);

        await file.writeAsBytes(xmlBytes);

        _showXmlSuccessDialog(filePath, invoiceNumber, xmlBytes);
      } else {
        AppSnackbar.error(
          title: 'Download Failed',
          message: 'e-Invoice file is empty.',
        );
      }
    } on DioException catch (e) {
      debugPrint('e-Invoice API Error: ${e.response?.statusCode}');

      AppSnackbar.error(
        title: 'Download Failed',
        message: 'Unable to download e-Invoice.',
      );
    } catch (e) {
      debugPrint('e-Invoice Download Error: $e');

      AppSnackbar.error(
        title: 'Error',
        message: 'Something went wrong while downloading the e-Invoice.',
      );
    } finally {
      isLoading.value = false;
      isDownloadingPdf.value = false;
    }
  }

  // ============================================================
  // XML SUCCESS DIALOG
  // ============================================================

  void _showXmlSuccessDialog(
      String filePath, String invoiceNumber, Uint8List xmlBytes) {
    Get.dialog(
      ResponsiveDialogBody(
        child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Color(0xFFE6F4EA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.code_rounded,
                  color: Color(0xFF16A34A),
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'e-Invoicen (ZUGFeRD) Downloaded Successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF172033),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Storage Location:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF667085),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F4F7),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE4E7EC)),
                ),
                child: Text(
                  filePath,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: Color(0xFF344054),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: const BorderSide(
                          color: Color(0xFFD1D5DB),
                        ),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.back();
                        Printing.sharePdf(
                          bytes: xmlBytes,
                          filename: 'INV-$invoiceNumber.xml',
                        );
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: const Text('Open XML'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        backgroundColor: const Color(0xFF063C70),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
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
      ),
    );
  }

  // ============================================================
  // SUCCESS DIALOG
  // ============================================================

  void _showDownloadSuccessDialog(Uint8List pdfBytes, InvoicesModel inv) {
    Get.dialog(
      ResponsiveDialogBody(
        child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Color(0xFFE6F4EA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF16A34A),
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Invoice Downloaded Successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF172033),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'invoice_${inv.invoiceNumber}.pdf is ready to view or open.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF667085),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: const BorderSide(
                          color: Color(0xFFD1D5DB),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.back();
                        Printing.sharePdf(
                          bytes: pdfBytes,
                          filename: 'invoice_${inv.invoiceNumber}.pdf',
                        );
                      },
                      icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                      label: const Text('Open PDF'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 46),
                        backgroundColor: const Color(0xFF063C70),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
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
      ),
    );
  }

  Future<void> savePdf(
    Uint8List pdfBytes,
    InvoicesModel invoice,
  ) async {
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'invoice_${invoice.id}.pdf',
    );
  }
}