sealed class AppFailure implements Exception {
  const AppFailure();
}

class SerialOpenFailure extends AppFailure {
  const SerialOpenFailure();
}

class SerialWriteFailure extends AppFailure {
  const SerialWriteFailure();
}

class SerialConnectionLostFailure extends AppFailure {
  const SerialConnectionLostFailure();
}

class MissingApiKeyFailure extends AppFailure {
  const MissingApiKeyFailure();
}

class InvalidApiKeyFailure extends AppFailure {
  const InvalidApiKeyFailure();
}

class NetworkFailure extends AppFailure {
  const NetworkFailure();
}

class AssistantApiFailure extends AppFailure {
  final String detail;

  const AssistantApiFailure(this.detail);
}

class ReportFailure extends AppFailure {
  const ReportFailure();
}

class UnexpectedFailure extends AppFailure {
  final String detail;

  const UnexpectedFailure(this.detail);
}
