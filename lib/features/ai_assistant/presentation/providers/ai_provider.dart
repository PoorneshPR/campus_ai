import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/gemini_service.dart';
import '../../data/models/chat_message.dart';

/// Sentinel text used for the transient "AI is typing…" bubble. The bubble is
/// stored inside the message list so the UI updates through normal state flow.
const String kTypingIndicator = '__campus_ai_typing__';

/// Manages the conversation state for a single chat feature.
///
/// State is a plain `List<ChatMessage>`: appending the user's prompt, showing a
/// temporary typing indicator, swapping in the AI reply, and clearing the canvas
/// are all expressed as immutable list transitions.
class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  ChatNotifier(this._ref, this._systemInstruction) : super(const []);

  final Ref _ref;
  final String _systemInstruction;
  bool _isResponding = false;

  bool get isResponding => _isResponding;

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _isResponding) return;

    _isResponding = true;
    state = [
      ...state,
      ChatMessage.user(text),
      ChatMessage.ai(kTypingIndicator),
    ];

    try {
      final service = _ref.read(geminiServiceProvider);
      final reply = await service.generateText(
        text,
        systemInstruction: _systemInstruction,
      );
      _replaceTypingIndicator(ChatMessage.ai(reply));
    } on GeminiException catch (error) {
      _replaceTypingIndicator(ChatMessage.ai(error.message));
    } catch (_) {
      _replaceTypingIndicator(
        ChatMessage.ai('Something went wrong. Please try again.'),
      );
    } finally {
      _isResponding = false;
    }
  }

  /// Wipes the conversation so the student can start a fresh session.
  void clearCanvas() {
    if (_isResponding) return;
    state = const [];
  }

  void _replaceTypingIndicator(ChatMessage message) {
    final updated = List<ChatMessage>.from(state);
    if (updated.isNotEmpty && updated.last.text == kTypingIndicator) {
      updated[updated.length - 1] = message;
    } else {
      updated.add(message);
    }
    state = updated;
  }
}

/// One [ChatNotifier] per feature, keyed by its system instruction (persona).
final chatProvider = StateNotifierProvider.autoDispose
    .family<ChatNotifier, List<ChatMessage>, String>(
      (ref, systemInstruction) => ChatNotifier(ref, systemInstruction),
    );

/// Drives the image-to-text scanning flow through explicit async states.
///
/// The state is an `AsyncValue<String>` so the UI can render loading, data, and
/// error branches without any manual boolean juggling.
class VisionNotifier extends StateNotifier<AsyncValue<String>> {
  VisionNotifier(this._ref) : super(const AsyncData<String>(''));

  final Ref _ref;

  Future<void> analyze({
    required Uint8List imageBytes,
    required String prompt,
  }) async {
    final effectivePrompt = prompt.trim().isEmpty
        ? 'Analyze this image and explain what it shows clearly for a student.'
        : prompt.trim();

    state = const AsyncValue<String>.loading();
    try {
      final service = _ref.read(geminiServiceProvider);
      final result = await service.analyzeImage(
        imageBytes: imageBytes,
        prompt: effectivePrompt,
      );
      state = AsyncValue<String>.data(result);
    } on GeminiException catch (error, stackTrace) {
      state = AsyncValue<String>.error(error.message, stackTrace);
    } catch (error, stackTrace) {
      state = AsyncValue<String>.error(
        'Failed to analyze the image. Please try again.',
        stackTrace,
      );
    }
  }

  void reset() => state = const AsyncData<String>('');
}

final visionProvider =
    StateNotifierProvider.autoDispose<VisionNotifier, AsyncValue<String>>(
      (ref) => VisionNotifier(ref),
    );
