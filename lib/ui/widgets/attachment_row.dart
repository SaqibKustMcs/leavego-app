import 'package:flutter/material.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';

/// Attachment picker row with document, gallery, and camera actions (Create Task / Apply Leave).
class AttachmentRow extends StatelessWidget {
  const AttachmentRow({
    super.key,
    required this.attachmentName,
    required this.onDocument,
    required this.onGallery,
    required this.onCamera,
    this.borderColor,
  });

  static const String documentIcon = 'assets/images/document-text-sharp.webp';
  static const String galleryIcon = 'assets/images/images-galary.webp';
  static const String cameraIcon = 'assets/images/camera-plus-outline.webp';

  final String? attachmentName;
  final VoidCallback onDocument;
  final VoidCallback onGallery;
  final VoidCallback onCamera;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fieldBorder = borderColor ?? colors.inputBorder;
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.inputFill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: fieldBorder, width: 0.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              attachmentName ?? 'Add Attachment',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: attachmentName == null ? colors.textHint : colors.textPrimary,
              ),
            ),
          ),
          _AttachmentIconButton(asset: documentIcon, onTap: onDocument, tintInDark: isDark, colors: colors),
          Container(
            width: 1,
            height: 28,
            color: fieldBorder,
            margin: const EdgeInsets.symmetric(horizontal: 8),
          ),
          _AttachmentIconButton(asset: galleryIcon, onTap: onGallery, tintInDark: isDark, colors: colors),
          Container(
            width: 1,
            height: 28,
            color: fieldBorder,
            margin: const EdgeInsets.symmetric(horizontal: 8),
          ),
          _AttachmentIconButton(asset: cameraIcon, onTap: onCamera, tintInDark: isDark, colors: colors),
        ],
      ),
    );
  }
}

class _AttachmentIconButton extends StatelessWidget {
  const _AttachmentIconButton({
    required this.asset,
    required this.onTap,
    required this.tintInDark,
    required this.colors,
  });

  final String asset;
  final VoidCallback onTap;
  final bool tintInDark;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(asset, width: 22, height: 22, fit: BoxFit.contain);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: tintInDark
              ? ColorFiltered(
                  colorFilter: ColorFilter.mode(colors.primary, BlendMode.srcIn),
                  child: image,
                )
              : image,
        ),
      ),
    );
  }
}
