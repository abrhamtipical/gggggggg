import 'models/chat_message.dart';

/// Manages the LLM token budget for context windows.
/// Ensures we do not send exponentially growing context to the LLM.
class TokenBudgetManager {
  // Approximate heuristic: 1 token = ~4 characters in English, slightly less in Amharic.
  // We'll use 3.5 chars per token as a conservative safety margin.
  static const double charsPerToken = 3.5;

  final int maxContextTokens;

  TokenBudgetManager({this.maxContextTokens = 2000});

  /// Estimates the number of tokens in a given text string.
  int estimateTokens(String text) {
    if (text.isEmpty) return 0;
    return (text.length / charsPerToken).ceil();
  }

  /// Estimates the number of tokens in a list of messages.
  int estimateMessagesTokens(List<ChatMessage> messages) {
    int count = 0;
    for (var msg in messages) {
      count += estimateTokens(msg.text);
      // Add roughly 10 tokens of overhead for roles/formatting per message
      count += 10;
    }
    return count;
  }

  /// Trims a list of messages to fit within the allowed budget.
  /// Always preserves the newest messages.
  List<ChatMessage> trimToBudget(List<ChatMessage> messages,
      {int reservedTokens = 0}) {
    if (messages.isEmpty) return [];

    final availableBudget = maxContextTokens - reservedTokens;
    if (availableBudget <= 0) return []; // No room

    int currentTokens = 0;
    List<ChatMessage> trimmedMessages = [];

    // Traverse from newest to oldest
    for (int i = messages.length - 1; i >= 0; i--) {
      final msg = messages[i];
      if (msg.isError || msg.isDeleted) continue; // Skip bad messages

      final msgTokens = estimateTokens(msg.text) + 10;

      if (currentTokens + msgTokens <= availableBudget) {
        trimmedMessages.insert(0, msg);
        currentTokens += msgTokens;
      } else {
        // Budget exceeded, stop including older messages.
        break;
      }
    }

    return trimmedMessages;
  }
}
