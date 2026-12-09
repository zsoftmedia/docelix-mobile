import 'package:docelix_mobileapp/core/responsive/responsive.dart';
import 'package:docelix_mobileapp/utils/colors_list.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

double designWidth(BuildContext context) {
  final rs = context.rs;
  return rs.isPhone ? rs.width : ResponsiveBreakpoints.designWidth * rs.scale;
}

InputDecoration sheetInputDecoration(double width) {
  return InputDecoration(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: colorsList.borderColor),
    ),
    contentPadding: EdgeInsets.symmetric(
      horizontal: width * 0.035,
      vertical: width * 0.03,
    ),
  );
}

class MiniChip extends StatelessWidget {
  const MiniChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final width = designWidth(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.02,
        vertical: width * 0.006,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: width.fontSizeW(0.024),
          fontWeight: FontWeight.normal,
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final width = designWidth(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(width * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorsList.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: colorsList.primaryText,
              fontSize: width.fontSizeW(0.034),
              fontWeight: FontWeight.normal,
            ),
          ),
          SizedBox(height: width * 0.015),
          ...children,
        ],
      ),
    );
  }
}

class MetaRow extends StatelessWidget {
  const MetaRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final width = designWidth(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: width * 0.014),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: width * 0.32,
            child: Text(
              label,
              style: TextStyle(
                color: colorsList.mutedTextColor,
                fontSize: width.fontSizeW(0.03),
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: colorsList.primaryText,
                fontSize: width.fontSizeW(0.032),
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ListCard extends StatelessWidget {
  const ListCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final width = designWidth(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: EdgeInsets.all(width * 0.035),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colorsList.borderColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: colorsList.primaryText,
                        fontSize: width.fontSizeW(0.034),
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    if (subtitle.trim().isNotEmpty) ...[
                      SizedBox(height: width * 0.01),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: colorsList.secondaryText,
                          fontSize: width.fontSizeW(0.027),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: width * 0.025),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final width = designWidth(context);

    return Column(
      children: [
        Icon(icon, size: width * 0.12, color: colorsList.mutedTextColor),
        SizedBox(height: width * 0.03),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colorsList.secondaryText,
            fontSize: width.fontSizeW(0.034),
            fontWeight: FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel({super.key, required this.text, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final width = designWidth(context);

    return Text.rich(
      TextSpan(
        text: text,
        style: TextStyle(
          color: colorsList.secondaryText,
          fontSize: width.fontSizeW(0.03),
          fontWeight: FontWeight.normal,
        ),
        children: [
          if (required)
            const TextSpan(
              text: '*',
              style: TextStyle(color: Color(0xFFDC2626)),
            ),
        ],
      ),
    );
  }
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.onTap,
    required this.width,
    this.muted = false,
  });

  final String label;
  final VoidCallback onTap;
  final double width;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: sheetInputDecoration(width),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: muted
                      ? colorsList.mutedTextColor
                      : colorsList.primaryText,
                  fontSize: width.fontSizeW(0.033),
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
            Icon(
              Icons.calendar_today_outlined,
              size: width * 0.045,
              color: colorsList.iconColor,
            ),
          ],
        ),
      ),
    );
  }
}

class SheetActions extends StatelessWidget {
  const SheetActions({
    super.key,
    required this.isSubmitting,
    required this.onCancel,
    required this.onSave,
    required this.saveLabel,
  });

  final bool isSubmitting;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final String saveLabel;

  @override
  Widget build(BuildContext context) {
    final width = designWidth(context);

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: isSubmitting ? null : onCancel,
            style: OutlinedButton.styleFrom(
              foregroundColor: colorsList.primaryText,
              side: BorderSide(color: colorsList.borderColor),
              padding: EdgeInsets.symmetric(vertical: width * 0.035),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Cancel'),
          ),
        ),
        SizedBox(width: width * 0.03),
        Expanded(
          child: ElevatedButton(
            onPressed: isSubmitting ? null : onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorsList.colorButton,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: EdgeInsets.symmetric(vertical: width * 0.035),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: isSubmitting
                ? SizedBox(
              width: width * 0.05,
              height: width * 0.05,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : Text(
              saveLabel,
              style: const TextStyle(fontWeight: FontWeight.normal),
            ),
          ),
        ),
      ],
    );
  }
}

class UrlFallback extends StatelessWidget {
  const UrlFallback({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.open_in_new_rounded,
                color: Color(0xFF2563EB),
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Online Document',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0A2342),
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              url,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(url),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.open_in_browser_rounded, size: 18),
              label: const Text('Open Document Online'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF063C70),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
