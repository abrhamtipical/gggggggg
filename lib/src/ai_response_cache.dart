import 'i_chat_local_database.dart';

/// Handles normalization and retrieval of cached AI responses
/// to significantly reduce LLM calls for repetitive questions.
class AiResponseCache {
  final IChatLocalDatabase _database;

  AiResponseCache(this._database);

  /// Normalizes the prompt by lowercasing and removing punctuation.
  /// Example: "What is faith?" -> "what is faith"
  String normalizePrompt(String prompt) {
    return prompt
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s\u1200-\u137F]'),
            '') // Keep Amharic script & alphanumeric
        .replaceAll(RegExp(r'\s+'), ' ') // Squash multiple spaces
        .trim();
  }

  /// Checks if a normalized prompt exists in the cache.
  Future<Map<String, dynamic>?> checkCache(String prompt) async {
    final normalized = normalizePrompt(prompt);
    if (normalized.isEmpty) return null;
    return await _database.getCachedResponse(normalized);
  }

  /// Stores an AI response in the cache.
  Future<void> storeResponse(
      String prompt, String responseText, List<String> relatedQuestions) async {
    final normalized = normalizePrompt(prompt);
    if (normalized.isEmpty) return;
    await _database.saveCachedResponse(
        normalized, responseText, relatedQuestions);
  }
}
