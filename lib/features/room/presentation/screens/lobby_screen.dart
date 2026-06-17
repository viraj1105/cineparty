import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cineparty_as/features/room/presentation/providers/room_provider.dart';
import 'package:cineparty_as/features/player/presentation/screens/player_screen.dart';

class LobbyScreen extends ConsumerWidget {
  const LobbyScreen({super.key});

  Future<void> selectVideo(WidgetRef ref) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.video,
    );

    if (result != null) {
      final file = result.files.first;
      final notifier = ref.read(roomProvider.notifier);
      final state = ref.read(roomProvider);
      
      if (notifier.isHost()) {
        final room = state.currentRoom;
        if (room != null) {
          final updatedRoom = room.copyWith(videoName: file.name);
          await ref.read(roomServiceProvider).updateRoom(updatedRoom);
          notifier.updateRoom(updatedRoom);
        }
        notifier.setLocalVideoPath(file.path!);
      } else {
        notifier.setLocalVideoPath(file.path!);
      }
    }
  }

  void watchVideo(BuildContext context, WidgetRef ref) {
    final state = ref.read(roomProvider);
    if (state.localVideoPath != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PlayerScreen(videoPath: state.localVideoPath!),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select your local copy of the video first")),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(roomProvider);
    final roomCode = state.currentRoom?.roomCode;
    
    // Listen for room updates in real-time
    if (roomCode != null) {
      ref.listen(roomStreamProvider(roomCode), (previous, next) {
        next.whenData((updatedRoom) {
          if (updatedRoom != null) {
            ref.read(roomProvider.notifier).updateRoom(updatedRoom);
          }
        });
      });
    }

    final room = state.currentRoom;

    return Scaffold(
      appBar: AppBar(title: const Text("Lobby")),
      body: Center(
        child: room == null
            ? const Text("No room found")
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Tap Code to Copy", style: TextStyle(color: Colors.grey, fontSize: 12)),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: room.roomCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Room code copied to clipboard!")),
                      );
                    },
                    child: Text(
                      room.roomCode, 
                      style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.blueAccent)
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text("Host: ${room.hostName}"),
                  const SizedBox(height: 20),
                  const Text("Participants:", style: TextStyle(fontWeight: FontWeight.bold)),
                  ...room.participants.map((p) => Text(p)),
                  const SizedBox(height: 30),
                  Text(
                    room.videoName == null
                        ? "Host hasn't selected a video yet"
                        : "Watching: ${room.videoName}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  if (state.localVideoPath != null)
                    Text("Your file: ${state.localVideoPath!.split('/').last}",
                        style: const TextStyle(color: Colors.green, fontSize: 12)),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => selectVideo(ref),
                    child: Text(ref.read(roomProvider.notifier).isHost() 
                        ? "Select Video" : "Select My Local Copy"),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => watchVideo(context, ref),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green, 
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)
                    ),
                    child: const Text("Watch Together", style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
      ),
    );
  }
}
