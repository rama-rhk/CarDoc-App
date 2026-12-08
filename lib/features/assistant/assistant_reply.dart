/// The assistant's structured reply and the chat turns (SPEC §7, FR-24).
library;

enum Severity {
  low('low'),
  medium('medium'),
  high('high'),
  emergency('emergency');

  const Severity(this.db);
  final String db;

  static Severity fromDb(Object? v) =>
      values.where((s) => s.db == v).firstOrNull ?? medium;
}

enum SafeToDrive {
  yes('yes'),
  caution('caution'),
  no('no');

  const SafeToDrive(this.db);
  final String db;

  static SafeToDrive fromDb(Object? v) =>
      values.where((s) => s.db == v).firstOrNull ?? caution;
}

class AssistantReply {
  const AssistantReply({
    required this.reply,
    this.possibleCauses = const [],
    this.severity = Severity.medium,
    this.nextStep = '',
    this.needsWorkshop = false,
    this.safeToDrive = SafeToDrive.caution,
  });

  final String reply;
  final List<String> possibleCauses;
  final Severity severity;
  final String nextStep;
  final bool needsWorkshop;
  final SafeToDrive safeToDrive;

  /// Shows the emergency button above the reply (SPEC §7).
  bool get isUrgent =>
      severity == Severity.emergency || safeToDrive == SafeToDrive.no;

  /// Null when there is no reply text.
  static AssistantReply? fromJson(Object? json) {
    if (json is! Map) return null;
    final reply = (json['reply'] as Object?)?.toString().trim() ?? '';
    if (reply.isEmpty) return null;
    final causes = json['possible_causes'];
    return AssistantReply(
      reply: reply,
      possibleCauses: causes is List
          ? causes
                .map((c) => c.toString().trim())
                .where((c) => c.isNotEmpty)
                .take(3)
                .toList()
          : const [],
      severity: Severity.fromDb(json['severity']),
      nextStep: (json['next_step'] as Object?)?.toString().trim() ?? '',
      needsWorkshop: json['needs_workshop'] == true,
      safeToDrive: SafeToDrive.fromDb(json['safe_to_drive']),
    );
  }

  /// What is sent back as this turn's text in the history.
  String get historyText => nextStep.isEmpty ? reply : '$reply\n$nextStep';
}

/// One turn on screen. Kept in memory only (FR-22).
sealed class ChatTurn {
  const ChatTurn();
}

class UserTurn extends ChatTurn {
  const UserTurn(this.text);
  final String text;
}

class AssistantTurn extends ChatTurn {
  const AssistantTurn(this.reply);
  final AssistantReply reply;
}
