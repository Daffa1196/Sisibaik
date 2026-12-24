class ChatMessage {
  final int? id;
  final String roomId;
  final String pengirimId;
  final String pesan;
  final String waktu;

  const ChatMessage({
    this.id,
    required this.roomId,
    required this.pengirimId,
    required this.pesan,
    required this.waktu,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomId': roomId,
      'pengirimId': pengirimId,
      'pesan': pesan,
      'waktu': waktu,
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as int?,
      roomId: map['roomId'] as String,
      pengirimId: map['pengirimId'] as String,
      pesan: map['pesan'] as String,
      waktu: map['waktu'] as String,
    );
  }
}
