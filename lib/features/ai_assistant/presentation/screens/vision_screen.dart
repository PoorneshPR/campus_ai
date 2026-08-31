import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_theme.dart';
import '../providers/ai_provider.dart';

/// Holds the locally selected image bytes for the vision screen. Kept in a
/// [ValueNotifier] (behind an autoDispose provider) so the [ConsumerWidget]
/// stays stateless while still reacting to selection changes.
final _visionImageProvider = Provider.autoDispose<ValueNotifier<Uint8List?>>((
  ref,
) {
  final notifier = ValueNotifier<Uint8List?>(null);
  ref.onDispose(notifier.dispose);
  return notifier;
});

final _visionPromptProvider = Provider.autoDispose<TextEditingController>((
  ref,
) {
  final controller = TextEditingController();
  ref.onDispose(controller.dispose);
  return controller;
});

/// Smart Scanner workspace: pick an image, add an optional prompt, and stream
/// the model's analysis through an [AsyncValue] rendered non-blockingly.
class VisionScreen extends ConsumerWidget {
  const VisionScreen({super.key});

  Future<void> _pickImage(
    WidgetRef ref,
    ValueNotifier<Uint8List?> imageNotifier,
    ImageSource source,
  ) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (file == null) return;

    imageNotifier.value = await file.readAsBytes();
    ref.read(visionProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final imageNotifier = ref.watch(_visionImageProvider);
    final promptController = ref.watch(_visionPromptProvider);
    final result = ref.watch(visionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Scanner')),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              EntranceFade(
                child: ValueListenableBuilder<Uint8List?>(
                  valueListenable: imageNotifier,
                  builder: (context, bytes, _) {
                    return _ImageSelectorBox(bytes: bytes);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _pickImage(ref, imageNotifier, ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Camera'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _pickImage(ref, imageNotifier, ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Gallery'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: promptController,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'What should I look for? (optional)',
                  hintText: 'e.g. Explain this circuit / summarise these notes',
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ValueListenableBuilder<Uint8List?>(
                valueListenable: imageNotifier,
                builder: (context, bytes, _) {
                  final isLoading = result.isLoading;
                  final canAnalyze = bytes != null && !isLoading;
                  return FilledButton.icon(
                    onPressed: canAnalyze
                        ? () => ref
                              .read(visionProvider.notifier)
                              .analyze(
                                imageBytes: bytes,
                                prompt: promptController.text,
                              )
                        : null,
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(isLoading ? 'Analyzing…' : 'Analyze Image'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              _ResultPanel(result: result),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImageSelectorBox extends StatelessWidget {
  const _ImageSelectorBox({required this.bytes});

  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (bytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.memory(
          bytes!,
          height: 240,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    }
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              'Select a diagram, circuit, or notes',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({required this.result});

  final AsyncValue<String> result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.6,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: result.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (error, _) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline, color: theme.colorScheme.error),
                const SizedBox(width: 12),
                Expanded(
                  child: SelectableText(
                    error.toString(),
                    style: TextStyle(
                      color: theme.colorScheme.error,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            data: (text) => SelectableText(
              text.isEmpty
                  ? 'Pick an image and tap "Analyze Image" to see the AI breakdown here.'
                  : text,
              style: TextStyle(
                height: 1.5,
                color: text.isEmpty
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
