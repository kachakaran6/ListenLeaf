import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../core/theme/theme.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_provider.dart';

class EditTextScreen extends ConsumerStatefulWidget {
  const EditTextScreen({
    super.key,
    required this.initialText,
    required this.title,
  });

  final String initialText;
  final String title;

  @override
  ConsumerState<EditTextScreen> createState() => _EditTextScreenState();
}

class _EditTextScreenState extends ConsumerState<EditTextScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.readerEditText),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_controller.text),
            style: TextButton.styleFrom(
              minimumSize: const Size(LL.minTap, LL.minTap),
            ),
            child: const Text(AppStrings.save),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(LL.s3),
        child: TextField(
          controller: _controller,
          maxLines: null,
          expands: true,
          textAlignVertical: TextAlignVertical.top,
          style: readerTextStyle(
            context,
            size: settings.fontSize,
            lineHeight: settings.lineSpacing,
            dyslexiaFont: settings.dyslexiaFont,
          ),
          decoration: InputDecoration(
            hintText: AppStrings.readerEditHint,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(LL.rCard),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
}
