import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:leavego_app/controllers/app_controller.dart';
import 'package:leavego_app/models/news_response.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';
import 'package:leavego_app/ui/theme/app_theme.dart';
import 'package:leavego_app/ui/widgets/app_back_button.dart';
import 'package:leavego_app/ui/widgets/app_loader.dart';

class EditNewsScreen extends StatefulWidget {
  const EditNewsScreen({super.key, required this.news});

  final NewsItem news;

  @override
  State<EditNewsScreen> createState() => _EditNewsScreenState();
}

class _EditNewsScreenState extends State<EditNewsScreen> {
  late final AppController _appController;
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  String _status = 'published';

  final titleError = ''.obs;
  final contentError = ''.obs;

  static const _statusOptions = <String>['published'];

  @override
  void initState() {
    super.initState();
    _appController = Get.find<AppController>();
    _titleController = TextEditingController(text: widget.news.title);
    _contentController = TextEditingController(text: widget.news.content);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(AppColors colors, {required String label}) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: colors.textSecondary),
      filled: true,
      fillColor: colors.inputFill,
    );
  }

  Future<void> _submit() async {
    titleError.value = '';
    contentError.value = '';
    var ok = true;

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (title.isEmpty) {
      titleError.value = 'Please enter title';
      ok = false;
    }
    if (content.isEmpty) {
      contentError.value = 'Please enter content';
      ok = false;
    }
    if (!ok) return;

    final response = await _appController.updateNews(
      newsId: widget.news.id,
      title: title,
      content: content,
      status: _status,
    );

    if (!mounted) return;

    if (response != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty ? response.message : 'News updated successfully',
          ),
        ),
      );
      Navigator.of(context).pop(true);
      return;
    }

    final err = _appController.updateNewsError ?? 'Failed to update news';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final fieldStyle = TextStyle(color: colors.textPrimary, fontSize: 16);

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: colors.scaffoldBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: AppBackButton(color: colors.primary),
        title: Text(
          'Edit News',
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.appBarForeground,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.border, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Update Announcement',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Obx(
                    () => TextField(
                      controller: _titleController,
                      style: fieldStyle,
                      cursorColor: colors.primary,
                      onChanged: (_) => titleError.value = '',
                      decoration: _fieldDecoration(colors, label: 'Title').copyWith(
                        errorText: titleError.value.isEmpty ? null : titleError.value,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => TextField(
                      controller: _contentController,
                      maxLines: 6,
                      style: fieldStyle,
                      cursorColor: colors.primary,
                      onChanged: (_) => contentError.value = '',
                      decoration: _fieldDecoration(colors, label: 'Content').copyWith(
                        errorText: contentError.value.isEmpty ? null : contentError.value,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _statusOptions.contains(_status) ? _status : null,
                    dropdownColor: colors.surface,
                    style: fieldStyle,
                    items: _statusOptions
                        .map(
                          (s) => DropdownMenuItem<String>(
                            value: s,
                            child: Text(s.toUpperCase(), style: TextStyle(color: colors.textPrimary)),
                          ),
                        )
                        .toList(),
                    onChanged: _appController.updateNewsLoading
                        ? null
                        : (v) => setState(() => _status = v ?? _status),
                    decoration: _fieldDecoration(colors, label: 'Status'),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: _appController.updateNewsLoading ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.textOnPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                        ),
                      ),
                      child: _appController.updateNewsLoading
                          ? AppButtonLoader(color: colors.textOnPrimary, size: 22)
                          : const Text('Update News'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
