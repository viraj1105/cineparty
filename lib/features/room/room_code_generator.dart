import 'dart:math';

class RoomCodeGenerator {
  static const _chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  static String generate() {
    final random = Random();

    return List.generate(
      6,
          (index) => _chars[random.nextInt(_chars.length)],
    ).join();
  }
}