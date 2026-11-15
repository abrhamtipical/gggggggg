import 'package:flutter_test/flutter_test.dart';
import 'package:tewahedo_ai/src/models/chat_message.dart';
import 'package:tewahedo_ai/src/token_budget_manager.dart';

void main() {
  group('TokenBudgetManager Tests', () {
    late TokenBudgetManager manager;

    setUp(() {
      // 100 max context tokens for easy testing
      manager = TokenBudgetManager(maxContextTokens: 100);
    });

    test('estimateTokens calculates correctly based on charsPerToken', () {
      final text = "Hello World!"; // 12 chars
      // 12 / 3.5 = 3.42 -> ceil -> 4
      expect(manager.estimateTokens(text), 4);
    });

    test('trimToBudget keeps newest messages when budget is tight', () {
      final msgs = [
        ChatMessage(
            id: '1',
            text: "Very long text that takes up lots of tokens. " * 10,
            isUser: true,
            timestamp: DateTime.now()), // ~130 tokens
        ChatMessage(
            id: '2',
            text: "Short text 1",
            isUser: false,
            timestamp: DateTime.now()), // ~4 + 10 = 14 tokens
        ChatMessage(
            id: '3',
            text: "Short text 2",
            isUser: true,
            timestamp: DateTime.now()), // ~4 + 10 = 14 tokens
      ];

      final trimmed = manager.trimToBudget(msgs);

      // Should drop message 1 because it alone exceeds the budget
      // Should keep 2 and 3
      expect(trimmed.length, 2);
      expect(trimmed[0].id, '2');
      expect(trimmed[1].id, '3');
    });

    test('trimToBudget respects reservedTokens', () {
      final msgs = [
        ChatMessage(
            id: '1',
            text: "Short text 1",
            isUser: true,
            timestamp: DateTime.now()), // 14
        ChatMessage(
            id: '2',
            text: "Short text 2",
            isUser: false,
            timestamp: DateTime.now()), // 14
        ChatMessage(
            id: '3',
            text: "Short text 3",
            isUser: true,
            timestamp: DateTime.now()), // 14
      ];

      // Reserve 80 tokens, leaving only 20.
      // It should only be able to fit the newest message (14 tokens).
      final trimmed = manager.trimToBudget(msgs, reservedTokens: 80);

      expect(trimmed.length, 1);
      expect(trimmed.first.id, '3');
    });

    test('trimToBudget drops error and deleted messages', () {
      final msgs = [
        ChatMessage(
            id: '1', text: "Ok", isUser: true, timestamp: DateTime.now()),
        ChatMessage(
            id: '2',
            text: "Error",
            isUser: false,
            timestamp: DateTime.now(),
            isError: true),
        ChatMessage(
            id: '3',
            text: "Deleted",
            isUser: true,
            timestamp: DateTime.now(),
            isDeleted: true),
        ChatMessage(
            id: '4', text: "Fine", isUser: false, timestamp: DateTime.now()),
      ];

      final trimmed = manager.trimToBudget(msgs);

      expect(trimmed.length, 2);
      expect(trimmed[0].id, '1');
      expect(trimmed[1].id, '4');
    });
  });
}
