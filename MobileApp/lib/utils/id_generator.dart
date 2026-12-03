import 'dart:math';

String generateRandomId() {
  final random = Random();
  const characters = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final charList = List.generate(16, (index) => characters[random.nextInt(characters.length)]);
  return charList.join();
}
