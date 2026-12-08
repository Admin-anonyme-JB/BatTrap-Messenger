class ChatMessage {
  ChatMessage(this.text, this.time);
  final String text;
  final DateTime time;

  Map<String, dynamic> toJson() => {
    'text': text,
    'time': time.toIso8601String(),
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    json['text'] as String? ?? '',
    DateTime.tryParse(json['time'] as String? ?? '') ?? DateTime.now(),
  );
}

class ChatThread {
  ChatThread(this.id, this.name, [List<ChatMessage>? messages])
      : messages = messages ?? [];

  final String id;
  String name;
  final List<ChatMessage> messages;

  String get preview => messages.isEmpty ? 'Aucun message' : messages.last.text;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'messages': messages.map((message) => message.toJson()).toList(),
  };

  factory ChatThread.fromJson(Map<String, dynamic> json) => ChatThread(
    json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
    json['name'] as String? ?? 'Contact',
    (json['messages'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(ChatMessage.fromJson)
        .toList(),
  );
}
