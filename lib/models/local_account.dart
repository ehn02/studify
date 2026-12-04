part of '../main.dart';

class LocalAccount {
  static String normalizedEmail(String email) => email.trim().toLowerCase();

  static String accountKey(String email) =>
      'account_${base64Url.encode(utf8.encode(normalizedEmail(email)))}';

  static String dataKey(String email, String kind) =>
      '${accountKey(email)}_$kind';

  static String newSalt() {
    final random = Random.secure();
    return base64Encode(List<int>.generate(32, (_) => random.nextInt(256)));
  }

  static String passwordHash(String password, String salt) {
    const rounds = 100000;
    final key = utf8.encode(password);
    final saltBytes = base64Decode(salt);
    final block = [...saltBytes, 0, 0, 0, 1];
    var digest = Hmac(sha256, key).convert(block).bytes;
    final result = List<int>.from(digest);
    for (var i = 1; i < rounds; i++) {
      digest = Hmac(sha256, key).convert(digest).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= digest[j];
      }
    }
    return base64Encode(result);
  }

  static Future<bool> matches(
      String password, String salt, String expected) async {
    final actual = base64Decode(await compute(_hashPassword, [password, salt]));
    final stored = base64Decode(expected);
    if (actual.length != stored.length) return false;
    var difference = 0;
    for (var i = 0; i < actual.length; i++) {
      difference |= actual[i] ^ stored[i];
    }
    return difference == 0;
  }

  static Future<void> create(SharedPreferences prefs, String email, String name,
      String password) async {
    final salt = newSalt();
    final hash = await compute(_hashPassword, [password, salt]);
    await prefs.setString(
        accountKey(email),
        jsonEncode({
          'name': name,
          'salt': salt,
          'passwordHash': hash,
        }));
  }

  static Map<String, dynamic>? read(SharedPreferences prefs, String email) {
    final raw = prefs.getString(accountKey(email));
    if (raw == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }
}

String _hashPassword(List<String> values) =>
    LocalAccount.passwordHash(values[0], values[1]);
