import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'assistant_reply.dart';

enum AssistantFailure { noInternet, dailyLimit, cannotAnswer, generic }

class AssistantError implements Exception {
  const AssistantError(this.failure);
  final AssistantFailure failure;
}

/// Calls the assistant-chat Edge Function. Nothing is stored: the history
/// lives in the screen's memory and goes with each message (FR-22).
class AssistantRepository {
  AssistantRepository(this._client);
  final SupabaseClient _client;

  /// The last 10 turns go with the message (SPEC §7).
  static const historyTurns = 10;

  /// Longest message the server accepts.
  static const maxMessageLength = 1000;

  Future<AssistantReply> send({
    required String carId,
    required String message,
    required List<ChatTurn> history,
  }) async {
    try {
      final res = await _client.functions
          .invoke(
            'assistant-chat',
            body: {
              'car_id': carId,
              'message': message,
              'history': historyJson(history),
            },
          )
          .timeout(const Duration(seconds: 45));
      final reply = AssistantReply.fromJson(res.data);
      if (reply == null) throw const AssistantError(AssistantFailure.generic);
      return reply;
    } on AssistantError {
      rethrow;
    } on FunctionException catch (e) {
      throw AssistantError(switch (e.status) {
        429 => AssistantFailure.dailyLimit,
        422 => AssistantFailure.cannotAnswer,
        _ => AssistantFailure.generic,
      });
    } on SocketException {
      throw const AssistantError(AssistantFailure.noInternet);
    } on TimeoutException {
      throw const AssistantError(AssistantFailure.noInternet);
    } catch (_) {
      throw const AssistantError(AssistantFailure.generic);
    }
  }

  static List<Map<String, String>> historyJson(List<ChatTurn> turns) {
    final last = turns.length > historyTurns
        ? turns.sublist(turns.length - historyTurns)
        : turns;
    return [
      for (final t in last)
        switch (t) {
          UserTurn(:final text) => {'role': 'user', 'content': text},
          AssistantTurn(:final reply) => {
            'role': 'assistant',
            'content': reply.historyText,
          },
        },
    ];
  }
}
