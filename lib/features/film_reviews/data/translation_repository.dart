import '../../find/data/api_client.dart';
import '../../find/data/movie.dart';

class TranslatedText {
  const TranslatedText({required this.text, required this.sourceLanguage});

  final String text;
  final String sourceLanguage;
}

abstract class TranslationRepository {
  Future<TranslatedText> translate(
    String text, {
    required String targetLanguage,
  });

  /// Parts of a take's page by key: `title`, `body`, `scene`, `option:3`,
  /// `comment:12`. Parts that could not be translated are missing.
  Future<Map<String, TranslatedText>> translatePage(
    int takeId,
    List<String> keys, {
    required String targetLanguage,
  });
}

class ApiTranslationRepository implements TranslationRepository {
  ApiTranslationRepository({ApiClient? client})
      : _client = client ?? ApiClient();

  final ApiClient _client;

  @override
  Future<TranslatedText> translate(
    String text, {
    required String targetLanguage,
  }) async {
    final json = await _client.postJson(
      '/api/takes/translate/',
      body: {'text': text, 'target_language': targetLanguage},
    );
    final translated = json['text'];
    if (translated is! String) {
      throw ServerFailure('bad_response', 'Unexpected response from server.');
    }
    return TranslatedText(
      text: translated,
      sourceLanguage: json['source_language'] as String? ?? '',
    );
  }

  @override
  Future<Map<String, TranslatedText>> translatePage(
    int takeId,
    List<String> keys, {
    required String targetLanguage,
  }) async {
    final json = await _client.postJson(
      '/api/takes/$takeId/translate/',
      body: {'keys': keys, 'target_language': targetLanguage},
    );
    final parts = json['parts'];
    if (parts is! Map) {
      throw ServerFailure('bad_response', 'Unexpected response from server.');
    }
    return {
      for (final MapEntry(:key, :value) in parts.entries)
        if (value case {'text': final String text})
          key as String: TranslatedText(
            text: text,
            sourceLanguage: value['source_language'] as String? ?? '',
          ),
    };
  }
}
