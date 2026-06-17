import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../room/presentation/providers/room_provider.dart';
import '../room/presentation/screens/lobby_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController joinController = TextEditingController();

  Future<void> createRoom() async {
    await ref.read(roomProvider.notifier).createRoom("User_${DateTime.now().millisecond}");
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LobbyScreen()),
      );
    }
  }

  Future<void> joinRoom() async {
    final code = joinController.text.trim();
    if (code.isEmpty) return;

    await ref.read(roomProvider.notifier).joinRoom(code, "Guest_${DateTime.now().millisecond}");
    if (mounted) {
      final state = ref.read(roomProvider);
      if (state.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.error!)),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LobbyScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomState = ref.watch(roomProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("CineParty")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (roomState.isLoading)
              const CircularProgressIndicator()
            else ...[
              ElevatedButton(
                onPressed: createRoom,
                child: const Text("Create Room"),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: joinController,
                decoration: const InputDecoration(
                  hintText: "Enter Room Code",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: joinRoom,
                child: const Text("Join Room"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
