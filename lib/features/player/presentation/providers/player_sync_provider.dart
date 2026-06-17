import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:cineparty_as/features/room/domain/models/room_model.dart';
import 'package:cineparty_as/features/room/presentation/providers/room_provider.dart';

class PlayerSyncNotifier extends StateNotifier<void> {
  final Ref _ref;
  final Player _player;
  Timer? _hostUpdateTimer;
  StreamSubscription? _roomSubscription;
  StreamSubscription? _playerPlayingSubscription;
  bool _isInternalChange = false;

  PlayerSyncNotifier(this._ref, this._player) : super(null);

  void startSync() {
    final roomState = _ref.read(roomProvider);
    final room = roomState.currentRoom;
    if (room == null) return;

    final isHost = room.hostName == roomState.currentUser;

    if (isHost) {
      _startHostSync();
    } else {
      _startGuestSync(room.roomCode);
    }
  }

  void _startHostSync() {
    _playerPlayingSubscription = _player.stream.playing.listen((playing) {
      if (_isInternalChange) return;
      _updateRemotePlayback();
    });

    _hostUpdateTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _updateRemotePlayback();
    });
  }

  Future<void> _updateRemotePlayback() async {
    final roomState = _ref.read(roomProvider);
    final room = roomState.currentRoom;
    if (room == null) return;

    final updatedRoom = room.copyWith(
      isPlaying: _player.state.playing,
      currentPositionMs: _player.state.position.inMilliseconds,
      lastUpdate: DateTime.now(),
    );

    await _ref.read(roomServiceProvider).updateRoom(updatedRoom);
  }

  void _startGuestSync(String roomCode) {
    _roomSubscription = _ref.read(roomServiceProvider).watchRoom(roomCode).listen((remoteRoom) {
      if (remoteRoom == null) return;
      _syncToRemote(remoteRoom);
    });
  }

  void _syncToRemote(RoomModel remoteRoom) {
    _isInternalChange = true;

    // 1. Play/Pause Sync
    if (remoteRoom.isPlaying != _player.state.playing) {
      if (remoteRoom.isPlaying) {
        _player.play();
      } else {
        _player.pause();
      }
    }

    // 2. Drift Correction
    int targetPosMs = remoteRoom.currentPositionMs;
    if (remoteRoom.isPlaying) {
      final timeSinceUpdate = DateTime.now().difference(remoteRoom.lastUpdate);
      targetPosMs += timeSinceUpdate.inMilliseconds;
    }

    final drift = (_player.state.position.inMilliseconds - targetPosMs).abs();

    if (drift > 500) {
      _player.seek(Duration(milliseconds: targetPosMs));
    }

    _isInternalChange = false;
  }

  @override
  void dispose() {
    _hostUpdateTimer?.cancel();
    _roomSubscription?.cancel();
    _playerPlayingSubscription?.cancel();
    super.dispose();
  }
}

final playerProvider = Provider.autoDispose<Player>((ref) {
  final player = Player();
  ref.onDispose(() => player.dispose());
  return player;
});

final playerSyncProvider = Provider.autoDispose.family<PlayerSyncNotifier, Player>((ref, player) {
  final notifier = PlayerSyncNotifier(ref, player);
  ref.onDispose(() => notifier.dispose());
  return notifier;
});
