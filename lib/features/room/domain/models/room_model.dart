class RoomModel {
  final String roomCode;
  final String hostName;
  final String? videoName;
  final bool isPlaying;
  final int currentPositionMs;
  final DateTime lastUpdate;
  final List<String> participants;

  RoomModel({
    required this.roomCode,
    required this.hostName,
    this.videoName,
    this.isPlaying = false,
    this.currentPositionMs = 0,
    DateTime? lastUpdate,
    this.participants = const [],
  }) : lastUpdate = lastUpdate ?? DateTime.now();

  RoomModel copyWith({
    String? roomCode,
    String? hostName,
    String? videoName,
    bool? isPlaying,
    int? currentPositionMs,
    DateTime? lastUpdate,
    List<String>? participants,
  }) {
    return RoomModel(
      roomCode: roomCode ?? this.roomCode,
      hostName: hostName ?? this.hostName,
      videoName: videoName ?? this.videoName,
      isPlaying: isPlaying ?? this.isPlaying,
      currentPositionMs: currentPositionMs ?? this.currentPositionMs,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      participants: participants ?? this.participants,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'roomCode': roomCode,
      'hostName': hostName,
      'videoName': videoName,
      'isPlaying': isPlaying,
      'currentPositionMs': currentPositionMs,
      'lastUpdate': lastUpdate.toIso8601String(),
      'participants': participants,
    };
  }

  factory RoomModel.fromMap(Map<dynamic, dynamic> map) {
    return RoomModel(
      roomCode: map['roomCode'] ?? '',
      hostName: map['hostName'] ?? '',
      videoName: map['videoName'],
      isPlaying: map['isPlaying'] ?? false,
      currentPositionMs: map['currentPositionMs'] ?? 0,
      lastUpdate: DateTime.parse(map['lastUpdate'] ?? DateTime.now().toIso8601String()),
      participants: List<String>.from(map['participants'] ?? []),
    );
  }
}
