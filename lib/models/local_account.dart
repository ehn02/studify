part of '../main.dart';

class LocalAccount {
  static const sessionKey = 'signed_in_account';

  static String normalizedEmail(String email) => email.trim().toLowerCase();

  static String accountKey(String email) =>
      'account_${base64Url.encode(utf8.encode(normalizedEmail(email)))}';

  static String dataKey(String email, String kind) =>
      '${accountKey(email)}_$kind';

  static String newSalt() {
    final random = Random.secure();
    return base64Encode(List<int>.generate(32, (_) => random.nextInt(256)));
  }

  static Future<String> _hash(String password, String salt) async {
    final key = await Pbkdf2.hmacSha256(iterations: 100000, bits: 256)
        .deriveKeyFromPassword(password: password, nonce: base64Decode(salt));
    return base64Encode(await key.extractBytes());
  }

  static Future<bool> matches(
      String password, String salt, String expected) async {
    final actual = base64Decode(await _hash(password, salt));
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
    final hash = await _hash(password, salt);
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
