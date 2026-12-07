import 'package:flutter/material.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';
import 'package:leavego_app/ui/widgets/app_text_field.dart';

/// URL links sent as `links` on task create (replaces local file attachment for API).
class TaskLinksField extends StatelessWidget {
  const TaskLinksField({
    super.key,
    required this.links,
    required this.onAddLink,
    required this.onRemoveLink,
    this.borderColor,
  });

  final List<String> links;
  final Future<void> Function() onAddLink;
  final ValueChanged<int> onRemoveLink;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final fieldBorder = borderColor ?? colors.inputBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: colors.inputFill,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: fieldBorder, width: 0.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Add link',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => onAddLink(),
                icon: Icon(Icons.add_link_rounded, color: colors.primary),
                tooltip: 'Add URL',
              ),
            ],
          ),
        ),
        if (links.isNotEmpty) ...[
          const SizedBox(height: 10),
          ...List.generate(links.length, (index) {
            final link = links[index];
            return Padding(
              padding: EdgeInsets.only(bottom: index == links.length - 1 ? 0 : 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: fieldBorder, width: 0.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.link_rounded, size: 18, color: colors.textSecondary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        link,
                        style: TextStyle(fontSize: 13, color: colors.link, height: 1.3),
                      ),
                    ),
                    IconButton(
                      onPressed: () => onRemoveLink(index),
                      icon: Icon(Icons.close_rounded, size: 20, color: colors.textSecondary),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      tooltip: 'Remove',
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  static Future<String?> promptForLink(BuildContext context, {String? initial}) async {
    final controller = TextEditingController(text: initial ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final colors = AppColors.of(ctx);
        var errorText = '';
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: colors.surface,
              title: Text('Add link', style: TextStyle(color: colors.textPrimary)),
              content: AppTextFormField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.url,
                style: TextStyle(color: colors.textPrimary),
                cursorColor: colors.primary,
                decoration: InputDecoration(
                  hintText: 'https://example.com',
                  hintStyle: TextStyle(color: colors.textHint),
                  errorText: errorText.isEmpty ? null : errorText,
                  filled: true,
                  fillColor: colors.inputFill,
                ),
                onFieldSubmitted: (_) {
                  final normalized = normalizeLink(controller.text);
                  if (normalized == null) {
                    setDialogState(() => errorText = 'Enter a valid http or https URL');
                    return;
                  }
                  Navigator.of(ctx).pop(normalized);
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: TextButton.styleFrom(foregroundColor: colors.primary),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final normalized = normalizeLink(controller.text);
                    if (normalized == null) {
                      setDialogState(() => errorText = 'Enter a valid http or https URL');
                      return;
                    }
                    Navigator.of(ctx).pop(normalized);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.textOnPrimary,
                  ),
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
    return result;
  }

  static String? normalizeLink(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final withScheme = trimmed.contains('://') ? trimmed : 'https://$trimmed';
    final uri = Uri.tryParse(withScheme);
    if (uri == null || !uri.hasScheme) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    if (uri.host.isEmpty) return null;
    return uri.toString();
  }
}
