import 'models/chat_message.dart';
import 'token_budget_manager.dart';

enum ContextStrategy {
  fullHistory,
  summaryPlusRecent,
  recentOnly,
}

class ContextSelector {
  final TokenBudgetManager _budgetManager;

  ContextSelector(this._budgetManager);

  /// Determines the optimal context strategy based on token load and chat length.
  ContextStrategy selectStrategy(List<ChatMessage> messages,
      {bool topicShiftDetected = false}) {
    if (messages.isEmpty) return ContextStrategy.fullHistory;

    // 1. If topic shift is detected (e.g. user completely changed subject),
    // we only need recent messages to avoid confusing the AI with unrelated history.
    if (topicShiftDetected) {
      return ContextStrategy.recentOnly;
    }

    // 2. Check token pressure
    final currentTokens = _budgetManager.estimateMessagesTokens(messages);
    final pressure = currentTokens / _budgetManager.maxContextTokens;

    if (pressure > 0.8 || messages.length > 15) {
      // Chat is getting long or tokens are high -> Use summary + recent
      return ContextStrategy.summaryPlusRecent;
    }

    // 3. Otherwise, full history is safe
    return ContextStrategy.fullHistory;
  }
}
