class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.peerId,
    required this.text,
    required this.isFromMe,
    required this.sentAt,
  });

  final String id;
  final String peerId;
  final String text;
  final bool isFromMe;
  final DateTime sentAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'peerId': peerId,
      'text': text,
      'isFromMe': isFromMe,
      'sentAt': sentAt.toIso8601String(),
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String? ?? '',
      peerId: json['peerId'] as String? ?? 's1',
      text: json['text'] as String? ?? '',
      isFromMe: json['isFromMe'] as bool? ?? true,
      sentAt:
          DateTime.tryParse(json['sentAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
