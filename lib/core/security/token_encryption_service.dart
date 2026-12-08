import 'dart:convert';

import 'package:cryptography/cryptography.dart';

class TokenEncryptionService {
  TokenEncryptionService._();

  static final AesGcm _algorithm = AesGcm.with256bits();

  // Generates a secure random encryption key.
  static Future<SecretKey> generateKey() async {
    return await _algorithm.newSecretKey();
  }

  // Converts encryption key to a base64 string for storage or transmission.
  static Future<String> exportKey(SecretKey key) async {
    final keyBytes = await key.extractBytes();
    return base64UrlEncode(keyBytes);
  }

  // Restore encryption key from a base64 representation.
  static SecretKey importKey(String encodedKey) {
    final keyBytes = base64Decode(encodedKey);

    if (keyBytes.length != 32) {
      throw ArgumentError('Invalid AES-256 encryption key.');
    }

    return SecretKey(keyBytes);
  }

  //  Encrypts token using AES-256-GCM
  static Future<String> encrypt(String token, SecretKey key) async {
    final SecretBox = await _algorithm.encrypt(
      utf8.encode(token),
      secretKey: key,
    );

    return jsonEncode({
      'cipherText': base64Encode(SecretBox.cipherText),
      'nonce': base64Encode(SecretBox.nonce),
      'mac': base64Encode(SecretBox.mac.bytes),
    });
  }

  // Decrypts an encrypted token
  static Future<String> decrypt(String encryptedToken, SecretKey key) async {
    final encryptedData = jsonDecode(encryptedToken) as Map<String, dynamic>;

    final secretBox = SecretBox(
      base64Decode(encryptedData['cipherText'] as String),
      nonce: base64Decode(encryptedData['nonce'] as String),
      mac: Mac(base64Decode(encryptedData['mac'] as String)),
    );

    final decryptedBytes = await _algorithm.decrypt(secretBox, secretKey: key);

    return utf8.decode(decryptedBytes);
  }

  
}
