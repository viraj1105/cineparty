import 'package:firebase_database/firebase_database.dart';
import 'package:cineparty_as/features/room/domain/models/room_model.dart';
import 'package:cineparty_as/features/room/domain/services/room_service.dart';
import 'package:flutter/foundation.dart';

class FirebaseRoomService implements RoomService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  DatabaseReference _roomRef(String roomCode) => _database.ref('rooms/$roomCode');

  @override
  Future<void> createRoom(RoomModel room) async {
    try {
      await _roomRef(room.roomCode).set(room.toMap());
      debugPrint("✅ Firebase: Room ${room.roomCode} created successfully");
    } catch (e) {
      debugPrint("❌ Firebase: Failed to create room: $e");
    }
  }

  @override
  Future<RoomModel?> getRoom(String roomCode) async {
    final snapshot = await _roomRef(roomCode).get();
    if (snapshot.exists) {
      return RoomModel.fromMap(snapshot.value as Map);
    }
    return null;
  }

  @override
  Future<void> updateRoom(RoomModel room) async {
    try {
      await _roomRef(room.roomCode).update(room.toMap());
      // Heartbeat logs are noisy, so we only log in debug
      // debugPrint("📡 Firebase: Room sync update sent");
    } catch (e) {
      debugPrint("❌ Firebase: Sync update failed: $e");
    }
  }

  @override
  Stream<RoomModel?> watchRoom(String roomCode) {
    debugPrint("👂 Firebase: Starting listener for room $roomCode");
    return _roomRef(roomCode).onValue.map((event) {
      if (event.snapshot.value == null) {
        debugPrint("⚠️ Firebase: Received null data for room $roomCode");
        return null;
      }
      return RoomModel.fromMap(event.snapshot.value as Map);
    });
  }

  @override
  Future<void> joinRoom(String roomCode, String userName) async {
    final room = await getRoom(roomCode);
    if (room != null) {
      if (!room.participants.contains(userName)) {
        final updatedParticipants = [...room.participants, userName];
        await _roomRef(roomCode).update({'participants': updatedParticipants});
        debugPrint("✅ Firebase: User $userName joined room $roomCode");
      }
    } else {
      throw Exception("Room not found");
    }
  }
}
