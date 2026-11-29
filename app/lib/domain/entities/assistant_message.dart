enum AssistantAuthor { user, assistant }

class AssistantMessage {
  final String text;
  final AssistantAuthor author;
  final bool isCommand;

  const AssistantMessage({
    required this.text,
    required this.author,
    this.isCommand = false,
  });
}
