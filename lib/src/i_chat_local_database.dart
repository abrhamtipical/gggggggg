import 'models/chat_message.dart';
import 'models/chat_session.dart';

/// Abstraction layer for local chat storage.
/// This allows swapping between SQLite, Isar, or Hive without breaking the Context Engine.
abstract class IChatLocalDatabase {
  Future<void> initialize();

  // Sessions
  Future<void> saveSession(ChatSession session);
  Future<List<ChatSession>> getAllSessions();
  Future<void> deleteSession(String sessionId);
  Future<void> updateSessionSummary(String sessionId, String summary);

  // Messages
  Future<void> saveMessage(String sessionId, ChatMessage message);
  Future<List<ChatMessage>> getMessagesForSession(String sessionId);

  // AI Response Caching
  Future<void> saveCachedResponse(String normalizedPrompt, String responseText,
      List<String> relatedQuestions);
  Future<Map<String, dynamic>?> getCachedResponse(String normalizedPrompt);

  // Long-Term Semantic Memory (User Facts)
  Future<void> saveUserFact(String fact);
  Future<List<String>> getUserFacts();
  Future<void> deleteUserFact(String fact);
}
