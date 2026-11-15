import 'models/chat_message.dart';

/// The Prompt Optimization Layer.
/// Responsible for shrinking the payload BEFORE it hits the LLM by removing redundancies
/// and merging fragmented messages, saving tokens on every call.
class PromptOptimizer {
  /// Merges consecutive messages from the same role.
  /// E.g., User: "Hi", User: "I have a question", User: "About Mary"
  /// Becomes User: "Hi\nI have a question\nAbout Mary"
  /// This saves the JSON overhead of multiple role markers.
  List<ChatMessage> mergeConsecutiveMessages(List<ChatMessage> rawMessages) {
    if (rawMessages.isEmpty) return [];

    final List<ChatMessage> merged = [];
    ChatMessage? currentBlock;

    for (var msg in rawMessages) {
      if (currentBlock == null) {
        currentBlock = msg;
        continue;
      }

      if (currentBlock.isUser == msg.isUser) {
        // Same role, merge text
        currentBlock =
            currentBlock.copyWith(text: "${currentBlock.text}\n${msg.text}");
      } else {
        // Role changed, push the block and start a new one
        merged.add(currentBlock);
        currentBlock = msg;
      }
    }

    if (currentBlock != null) {
      merged.add(currentBlock);
    }

    return merged;
  }

  /// Simplifies and compresses string content by removing common filler that LLMs don't need.
  String compressText(String text) {
    // Basic compression: squash excessive newlines and spaces.
    return text
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .replaceAll(RegExp(r' {2,}'), ' ')
        .trim();
  }

  /// Takes the raw list of trimmed messages and applies optimization before PromptBuilder sees them.
  List<ChatMessage> optimizeMessages(List<ChatMessage> messages) {
    final merged = mergeConsecutiveMessages(messages);

    // Return a new list with compressed text
    return merged.map((m) => m.copyWith(text: compressText(m.text))).toList();
  }
}
