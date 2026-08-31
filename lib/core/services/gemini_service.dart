import 'dart:typed_data';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

/// A human-readable exception surfaced by [GeminiService].
///
/// The presentation layer never sees raw SDK errors or HTTP codes — it only
/// receives one of these clean, student-friendly messages.
class GeminiException implements Exception {
  const GeminiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Isolated gateway to the Google Generative AI (Gemini 3.6 Flash) endpoint.
///
/// This is the ONLY class in the codebase that talks to the network SDK. Both
/// the text and vision [GenerativeModel] instances are created here and reused,
/// keeping the presentation layer completely decoupled from the transport.
class GeminiService {
  GeminiService({required String apiKey})
    : _apiKey = apiKey,
      _textModel = GenerativeModel(model: _modelName, apiKey: apiKey),
      _visionModel = GenerativeModel(model: _modelName, apiKey: apiKey);

  static const String _modelName = 'gemini-3.6-flash';
  static const String _emptyResponse =
      'The model returned an empty response. Try rephrasing your request.';

  final String _apiKey;
  final GenerativeModel _textModel;
  final GenerativeModel _visionModel;

  /// Sends a text prompt and returns the generated answer.
  ///
  /// When [systemInstruction] is provided a lightweight scoped model is used so
  /// each campus feature can carry its own persona without leaking state.
  Future<String> generateText(
    String prompt, {
    String? systemInstruction,
  }) async {
    try {
      final model = systemInstruction == null
          ? _textModel
          : GenerativeModel(
              model: _modelName,
              apiKey: _apiKey,
              systemInstruction: Content.system(systemInstruction),
            );

      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text?.trim();
      return (text == null || text.isEmpty) ? _emptyResponse : text;
    } on GenerativeAIException catch (error) {
      throw _mapException(error);
    } catch (_) {
      throw const GeminiException(
        'Could not reach the AI service. Check your internet connection and try again.',
      );
    }
  }

  /// Sends an image plus a text prompt to the vision model and returns the
  /// generated description/analysis.
  Future<String> analyzeImage({
    required Uint8List imageBytes,
    required String prompt,
    String mimeType = 'image/jpeg',
  }) async {
    try {
      final content = Content.multi([
        TextPart(prompt),
        DataPart(mimeType, imageBytes),
      ]);

      final response = await _visionModel.generateContent([content]);
      final text = response.text?.trim();
      return (text == null || text.isEmpty) ? _emptyResponse : text;
    } on GenerativeAIException catch (error) {
      throw _mapException(error);
    } catch (_) {
      throw const GeminiException(
        'Could not analyze the image. Check your internet connection and try again.',
      );
    }
  }

  /// Translates raw SDK errors into readable [GeminiException]s. This is where
  /// the free-tier HTTP 429 quota block and invalid-key cases are detected.
  GeminiException _mapException(GenerativeAIException error) {
    final details = error.message.toLowerCase();

    final isRateLimited =
        details.contains('429') ||
        details.contains('quota') ||
        details.contains('rate limit') ||
        details.contains('resource has been exhausted') ||
        details.contains('resource_exhausted');
    if (isRateLimited) {
      return const GeminiException(
        'Free-tier limit reached (HTTP 429). The key safely auto-blocked to keep '
        'this workshop 100% free — wait about a minute and try again.',
      );
    }

    final isKeyProblem =
        details.contains('api key') ||
        details.contains('api_key') ||
        details.contains('permission') ||
        details.contains('unauthenticated') ||
        details.contains('invalid') ||
        details.contains('400');
    if (isKeyProblem) {
      return const GeminiException(
        'Invalid or missing API key. Open your ".env" file and confirm '
        'GEMINI_API_KEY holds a valid free key from Google AI Studio.',
      );
    }

    return GeminiException('AI service error: ${error.message}');
  }
}

/// Provides a fully initialized [GeminiService] to the widget tree.
///
/// The key is read from the loaded ".env" asset — no secrets are hard-coded.
final geminiServiceProvider = Provider<GeminiService>((ref) {
  final apiKey = dotenv.maybeGet('GEMINI_API_KEY')?.trim() ?? '';

  if (apiKey.isEmpty || apiKey == 'YOUR_FREE_GEMINI_API_KEY_HERE') {
    throw const GeminiException(
      'GEMINI_API_KEY is not configured. Copy ".env.example" to ".env" and paste '
      'your free Google AI Studio key.',
    );
  }

  return GeminiService(apiKey: apiKey);
});
