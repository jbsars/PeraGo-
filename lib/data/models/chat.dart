enum ChatSender { user, tarsi }

class ChatMessage {
  final String id;
  ChatSender sender;
  String text;
  DateTime timestamp;
  List<String> createdTxIds; // actions taken as a result of this message
  bool pendingConfirmation;

  ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    DateTime? timestamp,
    List<String>? createdTxIds,
    this.pendingConfirmation = false,
  })  : timestamp = timestamp ?? DateTime.now(),
        createdTxIds = createdTxIds ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'sender': sender.name,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
        'createdTxIds': createdTxIds,
        'pendingConfirmation': pendingConfirmation,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'],
        sender: ChatSender.values.byName(j['sender']),
        text: j['text'],
        timestamp: DateTime.parse(j['timestamp']),
        createdTxIds: (j['createdTxIds'] as List?)?.cast<String>() ?? [],
        pendingConfirmation: j['pendingConfirmation'] ?? false,
      );
}
