import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// PBKDF2 with SHA-256: slow on purpose, so a stolen database does not give the password away.
///
/// [rounds] is lower only in tests, where it would take most of the time.
String hashPassword(String password, {int rounds = 150000}) {
  final random = Random.secure();
  final salt = List.generate(16, (_) => random.nextInt(256));
  return '$rounds:${base64Encode(salt)}:${base64Encode(_stretch(password, salt, rounds))}';
}

bool passwordMatches(String password, String saved) {
  final parts = saved.split(':');
  if (parts.length != 3) return false;
  return sameText(base64Encode(_stretch(password, base64Decode(parts[1]), int.parse(parts[0]))), parts[2]);
}

/// Compares without stopping at the first difference.
bool sameText(String a, String b) {
  if (a.length != b.length) return false;
  var difference = 0;
  for (var i = 0; i < a.length; i++) {
    difference |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return difference == 0;
}

List<int> _stretch(String password, List<int> salt, int rounds) {
  final hmac = Hmac(sha256, utf8.encode(password));
  var block = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
  final result = Uint8List.fromList(block);
  for (var i = 1; i < rounds; i++) {
    block = hmac.convert(block).bytes;
    for (var j = 0; j < result.length; j++) {
      result[j] ^= block[j];
    }
  }
  return result;
}

/// A password that is easy to read off a screen and type once.
String newPassword() {
  const letters = 'abcdefghjkmnpqrstuvwxyz23456789';
  final random = Random.secure();
  return List.generate(3, (_) => List.generate(4, (_) => letters[random.nextInt(letters.length)]).join()).join('-');
}
