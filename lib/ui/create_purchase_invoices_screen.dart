import 'dart:io';
import 'package:docelix_mobileapp/controllers/create_purchase_invoice_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CreatePurchaseInvoicesScreen extends StatefulWidget {
  const CreatePurchaseInvoicesScreen({super.key});

  @override
  State<CreatePurchaseInvoicesScreen> createState() =>
      _CreatePurchaseInvoicesScreenState();
}

class _CreatePurchaseInvoicesScreenState
    extends State<CreatePurchaseInvoicesScreen> {
  final CreatePurchaseInvoiceController incomingInvoiceController =
      Get.put(CreatePurchaseInvoiceController());

  static const Color _navyText = Color(0xFF0A2342);
  static const Color _secondaryText = Color(0xFF64748B);
  static const Color _primaryBlue = Color(0xFF063C70);
  static const Color _cardBorder = Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTab = rs.isTablet;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFFEFF6FF),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: _primaryBlue,
              size: 20.0,
            ),
          ),
        ),
        title: Text(
          'Create Purchase Invoice',
          style: TextStyle(
            fontFamily: 'Roboto',
            color: _navyText,
            fontSize: isTab ? 22.0 : rs.sp(18.0),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Obx(
              () => ResponsivePage(
                padding: EdgeInsets.symmetric(
                  horizontal: rs.pagePaddingH,
                  vertical: rs.s(16.0),
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isTab ? 720 : rs.sheetMaxWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: rs.s(10.0)),

                          // INSTRUCTIONS HEADER
                          Text(
                            'Capture a purchase invoice using your camera or select an image or PDF file.',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: isTab ? 15.0 : rs.sp(13.5),
                              color: _secondaryText,
                              height: 1.45,
                            ),
                          ),

                          SizedBox(height: rs.s(22.0)),

                          // MAIN DOCUMENT PREVIEW / UPLOAD DROPZONE CARD
                          _buildDocumentPreview(rs, isTab),

                          SizedBox(height: rs.s(20.0)),

                          // CAMERA & SELECT FILE ACTION BUTTONS
                          Row(
                            children: [
                              // CAMERA BUTTON
                              Expanded(
                                child: SizedBox(
                                  height: isTab ? 52.0 : 48.0,
                                  child: ElevatedButton.icon(
                                    onPressed: incomingInvoiceController
                                            .isLoading.value
                                        ? null
                                        : incomingInvoiceController
                                            .captureFromCamera,
                                    icon: Icon(
                                      Icons.camera_alt_outlined,
                                      size: isTab ? 21.0 : 19.0,
                                    ),
                                    label: Text(
                                      'Camera',
                                      style: TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: isTab ? 15.0 : rs.sp(14.0),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _primaryBlue,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12.0),

                              // SELECT FILE BUTTON
                              Expanded(
                                child: SizedBox(
                                  height: isTab ? 52.0 : 48.0,
                                  child: OutlinedButton.icon(
                                    onPressed: incomingInvoiceController
                                            .isLoading.value
                                        ? null
                                        : incomingInvoiceController.pickFile,
                                    icon: Icon(
                                      Icons.attach_file_rounded,
                                      size: isTab ? 21.0 : 19.0,
                                    ),
                                    label: Text(
                                      'Select File',
                                      style: TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: isTab ? 15.0 : rs.sp(14.0),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: _primaryBlue,
                                      side: const BorderSide(
                                        color: _primaryBlue,
                                        width: 1.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // SELECTED FILE INFO BAR (IF FILE SELECTED)
                          if (incomingInvoiceController
                              .filePath.value.isNotEmpty)
                            _buildSelectedFileInfo(rs, isTab),

                          SizedBox(height: rs.s(32.0)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // UPLOADING OVERLAY
            Obx(() {
              if (!incomingInvoiceController.isLoading.value) {
                return const SizedBox.shrink();
              }

              return Container(
                color: Colors.black.withValues(alpha: 0.45),
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: rs.s(28.0),
                      vertical: rs.s(24.0),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 16.0,
                          offset: const Offset(0.0, 4.0),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: _primaryBlue,
                          strokeWidth: 3.0,
                        ),
                        SizedBox(height: rs.s(16.0)),
                        Text(
                          'Uploading & scanning invoice...',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: isTab ? 16.0 : rs.sp(15.0),
                            fontWeight: FontWeight.bold,
                            color: _navyText,
                          ),
                        ),
                        SizedBox(height: rs.s(4.0)),
                        Text(
                          'Please wait a moment while AI extracts data',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: isTab ? 13.0 : rs.sp(12.0),
                            color: _secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // DOCUMENT PREVIEW WIDGET
  // =========================================================
  Widget _buildDocumentPreview(ResponsiveMetrics rs, bool isTab) {
    if (incomingInvoiceController.filePath.value.isEmpty) {
      return Container(
        width: double.infinity,
        height: isTab ? 260.0 : rs.s(220.0),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: _cardBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Icon(
                Icons.document_scanner_outlined,
                size: isTab ? 48.0 : rs.s(40.0),
                color: _primaryBlue,
              ),
            ),
            SizedBox(height: rs.s(14.0)),
            Text(
              'No document selected',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: isTab ? 16.0 : rs.sp(14.5),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF334155),
              ),
            ),
            SizedBox(height: rs.s(4.0)),
            Text(
              'Use Camera or Select File',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: isTab ? 13.0 : rs.sp(12.5),
                color: const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      );
    }

    if (incomingInvoiceController.fileType.value == 'image') {
      return Container(
        width: double.infinity,
        constraints: BoxConstraints(maxHeight: isTab ? 350.0 : rs.s(280.0)),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: _cardBorder),
        ),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20.0),
              child: Image.file(
                File(incomingInvoiceController.filePath.value),
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 4),
                  ],
                ),
                child: IconButton(
                  onPressed: incomingInvoiceController.clearFile,
                  icon: const Icon(Icons.close_rounded,
                      color: Color(0xFF64748B), size: 20),
                  tooltip: 'Remove',
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (incomingInvoiceController.fileType.value == 'pdf') {
      return Container(
        width: double.infinity,
        height: isTab ? 260.0 : rs.s(220.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: _cardBorder),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.picture_as_pdf_rounded,
                  size: 56.0,
                  color: Color(0xFFDC2626),
                ),
                SizedBox(height: rs.s(12.0)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    incomingInvoiceController.fileName.value,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: isTab ? 15.0 : rs.sp(14.0),
                      fontWeight: FontWeight.bold,
                      color: _navyText,
                    ),
                  ),
                ),
                SizedBox(height: rs.s(4.0)),
                const Text(
                  'PDF document',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 12.5,
                    color: _secondaryText,
                  ),
                ),
              ],
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 4),
                  ],
                ),
                child: IconButton(
                  onPressed: incomingInvoiceController.clearFile,
                  icon: const Icon(Icons.close_rounded,
                      color: Color(0xFF64748B), size: 20),
                  tooltip: 'Remove',
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  // =========================================================
  // SELECTED FILE INFO BAR WIDGET
  // =========================================================
  Widget _buildSelectedFileInfo(ResponsiveMetrics rs, bool isTab) {
    final bool isPdf = incomingInvoiceController.fileType.value == 'pdf';

    return Container(
      margin: EdgeInsets.only(top: rs.s(16.0)),
      padding: const EdgeInsets.symmetric(
        horizontal: 14.0,
        vertical: 10.0,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        children: [
          Icon(
            isPdf ? Icons.picture_as_pdf_rounded : Icons.image_rounded,
            size: 22.0,
            color: isPdf ? const Color(0xFFDC2626) : _primaryBlue,
          ),
          const SizedBox(width: 10.0),
          Expanded(
            child: Text(
              incomingInvoiceController.fileName.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: isTab ? 13.5 : rs.sp(13.0),
                fontWeight: FontWeight.w500,
                color: _navyText,
              ),
            ),
          ),
          IconButton(
            onPressed: incomingInvoiceController.clearFile,
            icon: const Icon(Icons.close_rounded,
                size: 18.0, color: Color(0xFF64748B)),
            tooltip: 'Remove file',
          ),
        ],
      ),
    );
  }
}