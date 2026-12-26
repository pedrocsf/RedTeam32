import 'dart:async';
import 'dart:convert';

import 'package:app/domain/entities/answer_report.dart';
import 'package:app/domain/entities/app_failure.dart';
import 'package:app/domain/repositories/report_repository.dart';
import 'package:http/http.dart' as http;

class HttpReportRepository implements ReportRepository {
  static const Duration _timeout = Duration(seconds: 15);
  static const int _successStatus = 204;
  static final Uri _endpoint =
      Uri.https('red-team32.vercel.app', '/api/report');

  final http.Client _client;

  HttpReportRepository({http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<void> send(AnswerReport report) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            _endpoint,
            headers: const {'content-type': 'application/json'},
            body: jsonEncode({
              'answer': report.answer,
              'reason': report.reason.name,
            }),
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw const NetworkFailure();
    } on http.ClientException {
      throw const NetworkFailure();
    }
    if (response.statusCode != _successStatus) {
      throw const ReportFailure();
    }
  }
}
