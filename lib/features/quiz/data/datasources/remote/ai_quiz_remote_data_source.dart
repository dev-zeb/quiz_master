import 'dart:typed_data';
import 'package:quiz_master/core/config/backend_config.dart';
import 'package:quiz_master/core/network/app_http_client.dart';

class AiQuizRemoteDataSource {
  final AppHttpClient _client;

  AiQuizRemoteDataSource(this._client);

  Future<Map<String, dynamic>> generateFromText({
    required String text,
    required int numQuestions,
  }) async {
    final uri = Uri.parse(BackendConfig.quizFromText);
    return _client.postJson(
      uri: uri,
      body: {'text': text, 'num_questions': numQuestions},
      serviceName: 'AI service',
    );
  }

  Future<Map<String, dynamic>> generateFromFile({
    required Uint8List bytes,
    required String filename,
    required int numQuestions,
    String? extraInstructions,
  }) async {
    final uri = Uri.parse(BackendConfig.quizFromFile);
    final fields = <String, String>{'num_questions': numQuestions.toString()};

    if (extraInstructions != null && extraInstructions.trim().isNotEmpty) {
      fields['extra_instructions'] = extraInstructions.trim();
    }

    return _client.postMultipart(
      uri: uri,
      bytes: bytes,
      filename: filename,
      fields: fields,
      serviceName: 'AI service',
    );
  }
}
