import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:cineparty_as/features/player/presentation/providers/player_sync_provider.dart';
import 'package:cineparty_as/features/room/presentation/providers/room_provider.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  final String videoPath;

  const PlayerScreen({
    super.key,
    required this.videoPath,
  });

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  VideoController? _controller;

  @override
  void initState() {
    super.initState();
    // Initialize the player and sync logic
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final player = ref.read(playerProvider);
      setState(() {
        _controller = VideoController(player);
      });
      player.open(Media(widget.videoPath), play: false);
      ref.read(playerSyncProvider(player)).startSync();
    });
  }

  @override
  void dispose() {
    // Note: Player disposal is handled by playerProvider (autoDispose)
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // IMPORTANT: We watch these providers to keep them alive, 
    // but since they are 'Providers' (not state providers), 
    // they won't trigger rebuilds unless the player instance itself changes.
    final player = ref.watch(playerProvider);
    ref.watch(playerSyncProvider(player));

    // We do NOT watch roomProvider here anymore. 
    // This prevents the Video widget from rebuilding every 2 seconds.
    final isHost = ref.read(roomProvider.notifier).isHost();

    return Scaffold(
      appBar: AppBar(
        title: Text(isHost ? 'Host - Syncing' : 'Guest - Synced'),
      ),
      body: Center(
        child: _controller != null
            ? Video(
                controller: _controller!,
                controls: MaterialVideoControls,
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}
