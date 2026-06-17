import '../models/room_model.dart';

abstract class RoomService {
  Future<void> createRoom(RoomModel room);
  Future<RoomModel?> getRoom(String roomCode);
  Future<void> updateRoom(RoomModel room);
  Stream<RoomModel?> watchRoom(String roomCode);
  Future<void> joinRoom(String roomCode, String userName);
}
