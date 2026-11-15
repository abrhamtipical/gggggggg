import 'package:flutter_test/flutter_test.dart';
import 'package:tewahedo_ai/src/models/chat_message.dart';
import 'package:tewahedo_ai/src/prompt_optimizer.dart';

void main() {
  group('PromptOptimizer Tests', () {
    final optimizer = PromptOptimizer();

    test('mergeConsecutiveMessages merges adjacent messages from same role',
        () {
      final msgs = [
        ChatMessage(
            id: '1', text: "Hello", isUser: true, timestamp: DateTime.now()),
        ChatMessage(
            id: '2',
            text: "I have a question",
            isUser: true,
            timestamp: DateTime.now()),
        ChatMessage(
            id: '3', text: "Yes?", isUser: false, timestamp: DateTime.now()),
        ChatMessage(
            id: '4',
            text: "What is faith?",
            isUser: true,
            timestamp: DateTime.now()),
      ];

      final merged = optimizer.mergeConsecutiveMessages(msgs);

      // Should result in 3 blocks
      expect(merged.length, 3);

      // The first block should be the merged user messages
      expect(merged[0].isUser, true);
      expect(merged[0].text, "Hello\nI have a question");

      // Second block is AI
      expect(merged[1].isUser, false);
      expect(merged[1].text, "Yes?");

      // Third block is User
      expect(merged[2].isUser, true);
      expect(merged[2].text, "What is faith?");
    });

    test('compressText removes excess whitespace', () {
      final text = "This is  a   test.\n\n\nIt should be compressed.";
      final compressed = optimizer.compressText(text);

      expect(compressed, "This is a test.\n\nIt should be compressed.");
    });
  });
}
