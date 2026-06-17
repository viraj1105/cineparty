import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cineparty_as/features/room/domain/models/room_model.dart';
import 'package:cineparty_as/features/room/domain/services/room_service.dart';
import 'package:cineparty_as/features/room/data/services/firebase_room_service.dart';
import 'package:cineparty_as/features/room/room_code_generator.dart';

final roomServiceProvider = Provider<RoomService>((ref) {
  return FirebaseRoomService();
});

@immutable
class RoomState {
  final RoomModel? currentRoom;
  final String? currentUser;
  final String? localVideoPath;
  final bool isLoading;
  final String? error;

  const RoomState({
    this.currentRoom,
    this.currentUser,
    this.localVideoPath,
    this.isLoading = false,
    this.error,
  });

  RoomState copyWith({
    RoomModel? currentRoom,
    String? currentUser,
    String? localVideoPath,
    bool? isLoading,
    String? error,
  }) {
    return RoomState(
      currentRoom: currentRoom ?? this.currentRoom,
      currentUser: currentUser ?? this.currentUser,
      localVideoPath: localVideoPath ?? this.localVideoPath,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class RoomNotifier extends Notifier<RoomState> {
  @override
  RoomState build() {
    return const RoomState();
  }

  RoomService get _roomService => ref.read(roomServiceProvider);

  Future<void> createRoom(String hostName) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final roomCode = RoomCodeGenerator.generate();
      final room = RoomModel(
        roomCode: roomCode,
        hostName: hostName,
        participants: [hostName],
      );
      await _roomService.createRoom(room);
      state = state.copyWith(
        currentRoom: room,
        currentUser: hostName,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> joinRoom(String roomCode, String userName) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _roomService.joinRoom(roomCode, userName);
      final room = await _roomService.getRoom(roomCode);
      state = state.copyWith(
        currentRoom: room,
        currentUser: userName,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setLocalVideoPath(String path) {
    state = state.copyWith(localVideoPath: path);
  }

  void updateRoom(RoomModel room) {
    state = state.copyWith(currentRoom: room);
  }

  bool isHost() {
    return state.currentRoom != null && state.currentRoom!.hostName == state.currentUser;
  }
}

final roomProvider = NotifierProvider<RoomNotifier, RoomState>(RoomNotifier.new);

final roomStreamProvider = StreamProvider.family<RoomModel?, String>((ref, roomCode) {
  final service = ref.watch(roomServiceProvider);
  return service.watchRoom(roomCode);
});
