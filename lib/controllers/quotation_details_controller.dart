import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/controllers/quotation_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/quotation_model.dart';
import 'package:docelix_mobileapp/services/dio_client.dart';
import 'package:docelix_mobileapp/utils/session_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class QuotationDetailsController extends GetxController {
  final DioClient dioClient = DioClient();

  final Rxn<QuotationModel> quotation = Rxn<QuotationModel>();
  final RxList<QuotationItemModel> offerItems = <QuotationItemModel>[].obs;
  final RxBool isLoadingItems = false.obs;
  final RxBool isDeleting = false.obs;
  final RxBool isDownloading = false.obs;
  final RxBool isSendingEmail = false.obs;

  @override
  void onInit() {
    super.onInit();

    if (Get.arguments is QuotationModel) {
      quotation.value = Get.arguments as QuotationModel;
      if (quotation.value?.items.isNotEmpty == true) {
        offerItems.assignAll(quotation.value!.items);
      }
      getOfferItems();
    }
  }

  double get totalAmount {
    if (offerItems.isNotEmpty) {
      return offerItems.fold(0.0, (sum, item) => sum + item.total);
    }
    return quotation.value?.totalAmount ?? 0.0;
  }

  Future<void> getOfferItems() async {
    final currentOffer = quotation.value;
    if (currentOffer == null || currentOffer.id <= 0) return;

    try {
      isLoadingItems.value = true;

      final accessToken = SessionManager.accessToken;
      final companyId = SessionManager.accessCompanyid;

      if (accessToken == null || accessToken.isEmpty || companyId == null) {
        return;
      }

      final companyIdInt = int.parse(companyId.toString());

      debugPrint('Fetching items for offer ID: ${currentOffer.id}');

      final response = await dioClient.getOfferItems(
        offerId: currentOffer.id,
        companyId: companyIdInt,
        accessToken: accessToken,
      );

      debugPrint('Get Offer Items Status Code: ${response.statusCode}');

      if (response.statusCode == 200 && response.data != null) {
        List<dynamic> items = [];

        if (response.data is List) {
          items = response.data as List<dynamic>;
        } else if (response.data is Map) {
          final map = Map<String, dynamic>.from(response.data as Map);
          items = map['data'] as List<dynamic>? ?? map['items'] as List<dynamic>? ?? [];
        }

        final List<QuotationItemModel> loaded = items
            .map(
              (item) => QuotationItemModel.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();

        if (loaded.isNotEmpty) {
          offerItems.assignAll(loaded);
        }

        debugPrint('Offer Items Loaded: ${offerItems.length}');
      }
    } on DioException catch (e) {
      debugPrint('Get Offer Items Dio Error: ${e.message}');
    } catch (e) {
      debugPrint('Get Offer Items Exception: $e');
    } finally {
      isLoadingItems.value = false;
    }
  }

  Future<Uint8List?> _fetchOrGeneratePdfBytes(QuotationModel offer) async {
    final accessToken = SessionManager.accessToken;
    final companyId = SessionManager.accessCompanyid;

    if (accessToken != null && accessToken.isNotEmpty && companyId != null) {
      final offerId = offer.id;
      final companyIdInt = int.parse(companyId.toString());

      try {
        final response = await dioClient.downloadOfferPdf(
          offerId: offerId,
          accessToken: accessToken,
          companyId: companyIdInt,
        );

        Uint8List? pdfBytes;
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
            final String pdfUrl = (jsonMap['download_url'] ??
                    jsonMap['pdf_url'] ??
                    jsonMap['pdf_path'] ??
                    jsonMap['url'] ??
                    '')
                .toString()
                .trim();

            if (pdfUrl.isNotEmpty) {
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

        if (pdfBytes != null && pdfBytes.isNotEmpty) {
          return pdfBytes;
        }
      } catch (e) {
        debugPrint('Error fetching PDF from server: $e');
      }
    }

    return await _generateQuotationPdfLocally(offer, offerItems);
  }

  Future<void> downloadQuotationDocument() async {
    final currentOffer = quotation.value;
    if (currentOffer == null) {
      AppSnackbar.error(
        title: 'Error',
        message: 'No quotation selected.',
      );
      return;
    }

    try {
      isDownloading.value = true;
      final pdfBytes = await _fetchOrGeneratePdfBytes(currentOffer);

      if (pdfBytes != null && pdfBytes.isNotEmpty) {
        _showDownloadSuccessDialog(pdfBytes, currentOffer.offerNumber);
      } else {
        AppSnackbar.error(
          title: 'Download Failed',
          message: 'Unable to generate quotation PDF.',
        );
      }
    } catch (e) {
      debugPrint('Download Quotation Document Exception: $e');
      AppSnackbar.error(
        title: 'Error',
        message: 'Something went wrong while downloading quotation document.',
      );
    } finally {
      isDownloading.value = false;
    }
  }

  void _showDownloadSuccessDialog(Uint8List pdfBytes, String offerNumber) {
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
                  'Quotation PDF Ready!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF172033),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Quotation_$offerNumber.pdf is ready to view, print or share.',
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
                        child: const Text('Close'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Get.back();
                          Printing.sharePdf(
                            bytes: pdfBytes,
                            filename: 'Quotation_$offerNumber.pdf',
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

  Future<Uint8List> _generateQuotationPdfLocally(
    QuotationModel offer,
    List<QuotationItemModel> items,
  ) async {
    final pdf = pw.Document();

    final String clientNameStr = offer.clientName ?? 'Customer';
    final String clientAddressStr = offer.clientAddress ?? '—';
    final String offerNumStr = offer.offerNumber.isNotEmpty ? offer.offerNumber : 'QUOTATION';
    final String vortextStr = (offer.vortext ?? '').trim();
    final String schlusstextStr = (offer.schlusstext ?? '').trim();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'QUOTATION',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue900,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        '#$offerNumStr',
                        style: const pw.TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Date: ${offer.issueDate}'),
                      pw.Text('Status: ${offer.status.toUpperCase()}'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 12),

              pw.Text(
                'Customer Information:',
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                clientNameStr,
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              if (offer.clientEmail != null) pw.Text(offer.clientEmail!),
              if (clientAddressStr != '—') pw.Text(clientAddressStr),

              if (vortextStr.isNotEmpty) ...[
                pw.SizedBox(height: 18),
                pw.Text(
                  vortextStr,
                  style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800),
                ),
              ],

              pw.SizedBox(height: 18),

              pw.TableHelper.fromTextArray(
                headers: ['Description', 'Qty', 'Unit Price', 'VAT %', 'Total'],
                data: items.isNotEmpty
                    ? items.map((item) {
                        return [
                          item.description,
                          '${item.quantity}',
                          formatCurrency(item.unitPrice),
                          '${item.vatRate}%',
                          formatCurrency(item.total),
                        ];
                      }).toList()
                    : [
                        [
                          'Quotation Total',
                          '1',
                          formatCurrency(totalAmount),
                          '0%',
                          formatCurrency(totalAmount),
                        ]
                      ],
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.blue900,
                ),
                rowDecoration: const pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: PdfColors.grey300),
                  ),
                ),
                cellAlignment: pw.Alignment.centerLeft,
                cellAlignments: {
                  1: pw.Alignment.centerRight,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                  4: pw.Alignment.centerRight,
                },
              ),

              pw.SizedBox(height: 18),

              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: 220,
                    child: pw.Column(
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Grand Total:',
                                style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold)),
                            pw.Text(
                              formatCurrency(totalAmount),
                              style: pw.TextStyle(
                                fontSize: 14,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.blue900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (schlusstextStr.isNotEmpty) ...[
                pw.SizedBox(height: 24),
                pw.Divider(),
                pw.SizedBox(height: 8),
                pw.Text(
                  schlusstextStr,
                  style: const pw.TextStyle(fontSize: 10.5, color: PdfColors.grey700),
                ),
              ],
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  Future<void> deleteQuotation() async {
    final currentOffer = quotation.value;
    if (currentOffer == null || currentOffer.id <= 0) return;

    final bool? confirmed = await Get.dialog<bool>(
      ResponsiveDialogBody(
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Delete Quotation',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF0A2342),
            ),
          ),
          content: Text(
            'Are you sure you want to delete quotation #${currentOffer.offerNumber}? This action cannot be undone.',
            style: const TextStyle(
              color: Color(0xFF60728D),
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF60728D))),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    await _performDeleteQuotation(currentOffer.id);
  }

  Future<void> _performDeleteQuotation(int offerId) async {
    try {
      isDeleting.value = true;

      final accessToken = SessionManager.accessToken;
      final companyId = SessionManager.accessCompanyid;

      if (accessToken == null || accessToken.isEmpty) {
        AppSnackbar.error(
          title: 'Error',
          message: 'Authentication token is missing.',
        );
        return;
      }

      if (companyId == null) {
        AppSnackbar.error(
          title: 'Error',
          message: 'Company ID is missing.',
        );
        return;
      }

      final int companyIdInt = int.parse(companyId.toString());

      debugPrint('Deleting offer ID $offerId for Company ID $companyIdInt');

      final response = await dioClient.deleteOffer(
        offerId: offerId,
        companyId: companyIdInt,
        accessToken: accessToken,
      );

      debugPrint('Delete Offer Status: ${response.statusCode}');
      debugPrint('Delete Offer Response: ${response.data}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204 ||
          (response.data is Map && response.data['success'] == true)) {

        while (Get.isDialogOpen == true || Get.isBottomSheetOpen == true) {
          Get.back();
        }

        Get.back(result: true);

        AppSnackbar.success(
          title: 'Success',
          message: 'Quotation deleted successfully.',
        );

        if (Get.isRegistered<QuotationController>()) {
          Get.find<QuotationController>().refreshQuotations();
        }
      } else {
        AppSnackbar.error(
          title: 'Delete Failed',
          message: 'Unable to delete quotation.',
        );
      }
    } on DioException catch (e) {
      debugPrint('Delete Offer Dio Error: ${e.message}');
      String message = 'Unable to delete quotation.';

      if (e.response?.data is Map) {
        message = e.response?.data['message']?.toString() ??
            e.response?.data['error']?.toString() ??
            message;
      }

      AppSnackbar.error(
        title: 'Delete Failed',
        message: message,
      );
    } catch (e) {
      debugPrint('Delete Offer Exception: $e');

      AppSnackbar.error(
        title: 'Error',
        message: 'Something went wrong while deleting quotation.',
      );
    } finally {
      isDeleting.value = false;
    }
  }

  // ============================================================
  // SHOW SEND QUOTATION EMAIL DIALOG
  // ============================================================

  void showSendQuotationDialog() {
    final selectedOffer = quotation.value;

    if (selectedOffer == null) {
      AppSnackbar.error(
        title: 'Error',
        message: 'No quotation selected.',
      );
      return;
    }

    final String offerNumStr = selectedOffer.offerNumber.isNotEmpty
        ? selectedOffer.offerNumber
        : 'QUOTATION';

    final toEmailController = TextEditingController(
      text: selectedOffer.clientEmail?.trim() ?? '',
    );

    final subjectController = TextEditingController(
      text: 'Quotation $offerNumStr',
    );

    final companyName = SessionManager.accessCompanyname?.toString().trim() ?? '';

    final bodyController = TextEditingController(
      text: 'Hello,\n\n'
          'please find attached our quotation $offerNumStr as a PDF.\n\n'
          'Kind regards\n'
          '$companyName',
    );

    final RxBool includeAcceptReject = true.obs;

    Get.dialog(
      ResponsiveDialogBody(
        child: Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Send quotation $offerNumStr',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF101828),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF667085),
                          size: 22,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1, color: Color(0xFFEAECF0)),

                // Body content
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Recipient*
                      RichText(
                        text: const TextSpan(
                          text: 'Recipient',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF344054),
                          ),
                          children: [
                            TextSpan(
                              text: '*',
                              style: TextStyle(color: Color(0xFFD92D20)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: toEmailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF101828),
                        ),
                        decoration: InputDecoration(
                          hintText: 'recipient@example.com',
                          hintStyle: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF98A2B3),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFF0B579D),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Subject*
                      RichText(
                        text: const TextSpan(
                          text: 'Subject',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF344054),
                          ),
                          children: [
                            TextSpan(
                              text: '*',
                              style: TextStyle(color: Color(0xFFD92D20)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: subjectController,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF101828),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Quotation Subject',
                          hintStyle: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF98A2B3),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFF0B579D),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Email body
                      const Text(
                        'Email body',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF344054),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: bodyController,
                        maxLines: 7,
                        minLines: 5,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF101828),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Email body text...',
                          hintStyle: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF98A2B3),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFF0B579D),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Include accept/reject link checkbox
                      Obx(
                        () => Row(
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: Checkbox(
                                value: includeAcceptReject.value,
                                onChanged: (val) {
                                  includeAcceptReject.value = val ?? false;
                                },
                                activeColor: const Color(0xFF0B579D),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                side: const BorderSide(
                                  color: Color(0xFFD0D5DD),
                                  width: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                includeAcceptReject.value =
                                    !includeAcceptReject.value;
                              },
                              child: const Text(
                                'Include accept/reject link',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF344054),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Footer Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Get.back(),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(82, 42),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              side: const BorderSide(
                                color: Color(0xFFD0D5DD),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF344054),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Obx(
                            () => ElevatedButton(
                              onPressed: isSendingEmail.value
                                  ? null
                                  : () {
                                      sendCustomQuotationEmail(
                                        offerId: selectedOffer.id,
                                        to: toEmailController.text.trim(),
                                        subject: subjectController.text.trim(),
                                        body: bodyController.text.trim(),
                                        includeAcceptRejectLink:
                                            includeAcceptReject.value,
                                      );
                                    },
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(100, 42),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                backgroundColor: const Color(0xFF0B579D),
                                disabledBackgroundColor:
                                    const Color(0xFF0B579D).withValues(alpha: 0.6),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: isSendingEmail.value
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.send_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Send',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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
  // SEND QUOTATION EMAIL API
  // ============================================================

  Future<void> sendCustomQuotationEmail({
    required int offerId,
    required String to,
    required String subject,
    required String body,
    required bool includeAcceptRejectLink,
  }) async {
    if (to.isEmpty || subject.isEmpty || body.isEmpty) {
      AppSnackbar.error(
        title: 'Validation Error',
        message: 'Missing email, subject, or message body.',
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

      Uint8List? pdfBytes;
      if (quotation.value != null) {
        pdfBytes = await _fetchOrGeneratePdfBytes(quotation.value!);
      }

      final response = await dioClient.sendOffer(
        offerId: offerId,
        companyId: companyIdInt,
        to: to,
        subject: subject,
        text: body,
        includeLink: includeAcceptRejectLink,
        pdfBytes: pdfBytes,
        accessToken: accessToken,
      );

      debugPrint('Send Offer Response Status: ${response.statusCode}');
      debugPrint('Send Offer Response Data: ${response.data}');

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 202 ||
          response.statusCode == 204) {
        Get.back();

        if (quotation.value != null) {
          quotation.value = QuotationModel(
            id: quotation.value!.id,
            offerNumber: quotation.value!.offerNumber,
            createdAt: quotation.value!.createdAt,
            status: 'sent',
            companyId: quotation.value!.companyId,
            clientId: quotation.value!.clientId,
            issueDate: quotation.value!.issueDate,
            validUntil: quotation.value!.validUntil,
            acceptedAt: quotation.value!.acceptedAt,
            vortext: quotation.value!.vortext,
            schlusstext: quotation.value!.schlusstext,
            clientName: quotation.value!.clientName,
            clientEmail: quotation.value!.clientEmail,
            clientPhone: quotation.value!.clientPhone,
            clientAddress: quotation.value!.clientAddress,
            items: quotation.value!.items,
          );
        }

        if (Get.isRegistered<QuotationController>()) {
          Get.find<QuotationController>().refreshQuotations();
        }

        String successMsg = 'Quotation sent successfully.';
        if (response.data is Map && response.data['message'] != null) {
          successMsg = response.data['message'].toString();
        }

        AppSnackbar.success(
          title: 'Success',
          message: successMsg,
        );
      } else {
        AppSnackbar.error(
          title: 'Send Failed',
          message: 'Unable to send quotation email.',
        );
      }
    } on DioException catch (e) {
      debugPrint('Send Offer Dio Error: ${e.message}');
      String message = 'Unable to send quotation email.';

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
      debugPrint('Send Offer Exception: $e');
      AppSnackbar.error(
        title: 'Error',
        message: 'Something went wrong while sending quotation.',
      );
    } finally {
      isSendingEmail.value = false;
    }
  }

  String getCurrencySymbol(String? code) {
    final String rawCode = (code != null && code.trim().isNotEmpty)
        ? code.trim().toUpperCase()
        : (SessionManager.accessCorrencycode?.trim().toUpperCase() ?? 'EUR');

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
    final String integerPart = parts[0];
    final String decimalPart = parts[1];

    final String formattedInteger = integerPart.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );

    return '$symbol $formattedInteger.$decimalPart';
  }
}