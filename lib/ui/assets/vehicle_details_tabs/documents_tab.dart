import 'package:docelix_mobileapp/components/app_snackbar.dart';
import 'package:docelix_mobileapp/config/api_constants.dart';
import 'package:docelix_mobileapp/controllers/vehicle_details_controller.dart';
import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/models/vehicle_model.dart';
import 'package:docelix_mobileapp/ui/assets/vehicle_details_tabs/vehicle_details_widgets.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';

class DocumentsTab extends StatelessWidget {
  const DocumentsTab({super.key, required this.controller});

  final VehicleDetailsController controller;

  Future<void> _openUpload(BuildContext context) async {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (_) {
        final sheetChild = Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: UploadDocumentSheet(controller: controller),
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

  Future<void> _confirmDeleteDocument(
    BuildContext context,
    VehicleDocument doc,
  ) async {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => ResponsiveDialogBody(
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Delete Document',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: isTablet ? rs.sp(18) : rs.sp(16),
              fontWeight: FontWeight.w500,
              color: const Color(0xFF0A2342),
            ),
          ),
          content: Text(
            'Are you sure you want to delete this document (${doc.titleLabel})?',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: isTablet ? rs.sp(14) : rs.sp(13),
              fontWeight: FontWeight.normal,
              color: const Color(0xFF475569),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: isTablet ? rs.sp(13.5) : rs.sp(12.5),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorsList.red,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Delete',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: isTablet ? rs.sp(13.5) : rs.sp(12.5),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await controller.deleteVehicleDocument(doc);
    }
  }

  void _openDocumentPreview(BuildContext context, VehicleDocument document) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    final String? rawUrl = document.url?.trim();
    if (rawUrl == null || rawUrl.isEmpty) {
      AppSnackbar.error(
        title: 'Unavailable',
        message: 'No file URL available for this document.',
      );
      return;
    }

    String fullUrl = rawUrl;
    if (!fullUrl.startsWith('http://') && !fullUrl.startsWith('https://')) {
      if (fullUrl.startsWith('/')) {
        fullUrl = '${ApiConstants.baseUrl}$fullUrl';
      } else {
        fullUrl = '${ApiConstants.baseUrl}/$fullUrl';
      }
    }

    final lower = fullUrl.toLowerCase();
    final isPdf = lower.contains('.pdf') ||
        (document.documentType?.toLowerCase().contains('pdf') ?? false);
    final isImage = ['.png', '.jpg', '.jpeg', '.webp', '.heic', '.gif', '.svg']
        .any(lower.contains);

    if (!isPdf && !isImage) {
      launchUrl(
        Uri.parse(fullUrl),
        mode: LaunchMode.externalApplication,
      );
      return;
    }

    Get.to(
      () => Scaffold(
        backgroundColor: colorsList.backgroundColor,
        appBar: AppBar(
          backgroundColor: colorsList.colorWhite,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: colorsList.iconColor,
              size: 20,
            ),
          ),
          title: Text(
            document.titleLabel,
            style: TextStyle(
              fontFamily: 'Roboto',
              color: const Color(0xFF0A2342),
              fontSize: isTablet ? rs.sp(16) : rs.sp(16),
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.open_in_browser_rounded,
                color: colorsList.iconColor,
              ),
              onPressed: () => launchUrl(
                Uri.parse(fullUrl),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
        ),
        body: isPdf
            ? SfPdfViewer.network(
                fullUrl,
                onDocumentLoadFailed: (details) {
                  debugPrint('PDF Load Error: ${details.description}');
                },
              )
            : InteractiveViewer(
                child: Center(
                  child: Image.network(
                    fullUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) =>
                        UrlFallback(url: fullUrl),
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
      if (controller.isLoadingDocuments.value &&
          controller.documents.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final docs = controller.documents;

      return RefreshIndicator(
        onRefresh: controller.loadDocuments,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            isTablet ? rs.s(20) : rs.s(16),
            isTablet ? rs.s(16) : rs.s(12),
            isTablet ? rs.s(20) : rs.s(16),
            rs.s(32),
          ),
          children: [
            // HEADER ROW
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vehicle Documents',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: const Color(0xFF0A2342),
                          fontSize: isTablet ? rs.sp(16) : rs.sp(16),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${docs.length} document${docs.length == 1 ? '' : 's'}',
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
                  onPressed: () => _openUpload(context),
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
                    Icons.upload_file_rounded,
                    size: isTablet ? 20 : 18,
                  ),
                  label: Text(
                    'Upload Document',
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

            // DOCUMENT LIST OR EMPTY STATE
            if (docs.isEmpty)
              Padding(
                padding: EdgeInsets.only(top: isTablet ? 24 : 16),
                child: _EmptyDocumentsState(
                  onUpload: () => _openUpload(context),
                ),
              )
            else if (isTablet)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: rs.isLandscape ? 3 : 2,
                  childAspectRatio: rs.isLandscape ? 3.4 : 3.0,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  return _DocumentCard(
                    doc: doc,
                    dateLabel: controller.formatDate(doc.createdAt),
                    onPreview: () => _openDocumentPreview(context, doc),
                    onDelete: () => _confirmDeleteDocument(context, doc),
                  );
                },
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: docs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  return _DocumentCard(
                    doc: doc,
                    dateLabel: controller.formatDate(doc.createdAt),
                    onPreview: () => _openDocumentPreview(context, doc),
                    onDelete: () => _confirmDeleteDocument(context, doc),
                  );
                },
              ),
          ],
        ),
      );
    });
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.doc,
    required this.dateLabel,
    required this.onPreview,
    required this.onDelete,
  });

  final VehicleDocument doc;
  final String dateLabel;
  final VoidCallback onPreview;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    final url = doc.url?.toLowerCase() ?? '';
    final isPdf = url.contains('.pdf') ||
        (doc.documentType?.toLowerCase().contains('pdf') ?? false);
    final isImage =
        ['.png', '.jpg', '.jpeg', '.webp', '.heic', '.gif', '.svg']
            .any(url.contains);

    final IconData fileIcon = isPdf
        ? Icons.picture_as_pdf_rounded
        : (isImage ? Icons.image_rounded : Icons.insert_drive_file_rounded);

    final Color iconBgColor = isPdf
        ? const Color(0xFFFEF2F2)
        : (isImage ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9));

    final Color iconColor = isPdf
        ? const Color(0xFFDC2626)
        : (isImage ? const Color(0xFF2563EB) : const Color(0xFF475569));

    return Container(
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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onPreview,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: EdgeInsets.all(isTablet ? 16 : 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: isTablet ? 48 : 42,
                  height: isTablet ? 48 : 42,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    fileIcon,
                    color: iconColor,
                    size: isTablet ? 24 : 22,
                  ),
                ),
                SizedBox(width: isTablet ? 14 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        doc.titleLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          color: const Color(0xFF0A2342),
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (doc.documentType?.trim().isNotEmpty == true)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                doc.documentType!.trim(),
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  color: const Color(0xFF475569),
                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          Text(
                            dateLabel,
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: const Color(0xFF64748B),
                              fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: isTablet ? 12 : 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      onPressed: onPreview,
                      style: TextButton.styleFrom(
                        foregroundColor: colorsList.colorButton,
                        padding: EdgeInsets.symmetric(
                          horizontal: isTablet ? 12 : 8,
                          vertical: isTablet ? 8 : 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: Icon(
                        Icons.visibility_outlined,
                        size: isTablet ? 18 : 16,
                      ),
                      label: Text(
                        'View',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    IconButton(
                      onPressed: onDelete,
                      tooltip: 'Delete document',
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: colorsList.red,
                        size: isTablet ? 22 : 20,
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
}

class _EmptyDocumentsState extends StatelessWidget {
  const _EmptyDocumentsState({required this.onUpload});

  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isTablet ? 32 : 20,
        vertical: isTablet ? 48 : 36,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(isTablet ? 20 : 16),
            decoration: const BoxDecoration(
              color: Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.description_outlined,
              size: isTablet ? 40 : 32,
              color: const Color(0xFF2563EB),
            ),
          ),
          SizedBox(height: isTablet ? 18 : 14),
          Text(
            'No documents uploaded',
            style: TextStyle(
              fontFamily: 'Roboto',
              color: const Color(0xFF0A2342),
              fontSize: isTablet ? rs.sp(15) : rs.sp(15),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: isTablet ? 8 : 6),
          Text(
            'Upload registration papers, insurance policies, contracts, or inspection certificates to keep them organized.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Roboto',
              color: const Color(0xFF64748B),
              fontSize: isTablet ? rs.sp(12) : rs.sp(12),
              fontWeight: FontWeight.normal,
              height: 1.4,
            ),
          ),
          SizedBox(height: isTablet ? 22 : 18),
          OutlinedButton.icon(
            onPressed: onUpload,
            style: OutlinedButton.styleFrom(
              foregroundColor: colorsList.colorButton,
              side: BorderSide(color: colorsList.colorButton),
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 20 : 16,
                vertical: isTablet ? 12 : 10,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: Icon(Icons.upload_file_rounded, size: isTablet ? 20 : 18),
            label: Text(
              'Upload Document',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UploadDocumentSheet extends StatefulWidget {
  const UploadDocumentSheet({super.key, required this.controller});

  final VehicleDetailsController controller;

  @override
  State<UploadDocumentSheet> createState() => _UploadDocumentSheetState();
}

class _UploadDocumentSheetState extends State<UploadDocumentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _urlController = TextEditingController();

  String _documentType = vehicleDocumentTypes.last;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _close([bool saved = false]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (!mounted) return;
    Navigator.of(context).pop(saved);
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final ok = await widget.controller.createVehicleDocument(
      name: _nameController.text,
      documentType: _documentType,
      fileUrl: _urlController.text,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (ok) await _close(true);
  }

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;
    final bottomInset =
        MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isTablet ? rs.s(24) : rs.s(18),
        isTablet ? rs.s(20) : rs.s(16),
        isTablet ? rs.s(24) : rs.s(18),
        rs.s(18) + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Upload Document',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: const Color(0xFF0A2342),
                        fontSize: isTablet ? rs.sp(16) : rs.sp(16),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => _close(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: colorsList.iconColor,
                      size: isTablet ? 22 : 20,
                    ),
                  ),
                ],
              ),
              SizedBox(height: isTablet ? 14 : 10),

              // FORM CARD
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isTablet ? 20 : 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FormLabel(text: 'Document Name', required: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        color: const Color(0xFF0A2342),
                      ),
                      decoration: _customInputDecoration(
                        context,
                        hint: 'e.g. Registration Certificate',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    SizedBox(height: isTablet ? 16 : 12),
                    _FormLabel(text: 'Document Type'),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _documentType,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        color: const Color(0xFF0A2342),
                      ),
                      decoration: _customInputDecoration(context),
                      items: vehicleDocumentTypes
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(
                                type,
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _documentType = value);
                        }
                      },
                    ),
                    SizedBox(height: isTablet ? 16 : 12),
                    _FormLabel(text: 'File URL', required: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                        color: const Color(0xFF0A2342),
                      ),
                      decoration: _customInputDecoration(
                        context,
                        hint: 'https://example.com/document.pdf',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Required';
                        final uri = Uri.tryParse(v.trim());
                        if (uri == null ||
                            !(uri.isScheme('http') || uri.isScheme('https'))) {
                          return 'Enter a valid URL';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Provide a valid HTTP or HTTPS URL to the document.',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        color: const Color(0xFF64748B),
                        fontSize: isTablet ? rs.sp(12) : rs.sp(11),
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isTablet ? 18 : 14),

              // ACTIONS
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting ? null : () => _close(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF334155),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 14 : 12,
                        ),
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
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorsList.colorButton,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(
                          vertical: isTablet ? 14 : 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isSubmitting
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Save Document',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: isTablet ? rs.sp(12) : rs.sp(12),
                                fontWeight: FontWeight.w500,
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
    );
  }

  InputDecoration _customInputDecoration(BuildContext context, {String? hint}) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontFamily: 'Roboto',
        color: const Color(0xFF94A3B8),
        fontSize: isTablet ? rs.sp(12) : rs.sp(12),
        fontWeight: FontWeight.normal,
      ),
      isDense: true,
      contentPadding: EdgeInsets.symmetric(
        horizontal: isTablet ? 14 : 12,
        vertical: isTablet ? 14 : 12,
      ),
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
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  const _FormLabel({required this.text, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final rs = context.rs;
    final isTablet = rs.isTablet;

    return Text.rich(
      TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Roboto',
          color: const Color(0xFF334155),
          fontSize: isTablet ? rs.sp(12) : rs.sp(12),
          fontWeight: FontWeight.w500,
        ),
        children: [
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Color(0xFFDC2626)),
            ),
        ],
      ),
    );
  }
}
