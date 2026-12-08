import 'package:attendance_management_system/core/security/token_encryption_service.dart';
import 'package:attendance_management_system/data/database/database_service.dart';
import 'package:attendance_management_system/features/auth/tables/auth_token_table.dart';
import 'package:sqflite/sqflite.dart';

class SecureTokenStorage {
  SecureTokenStorage._();

  static final SecureTokenStorage instance = SecureTokenStorage._();

  final _databaseService = DatabaseService.instance;

  // Store the encrypted authentication token in the database.
  Future<void> storeToken(String token) async {
    if (token.isEmpty) {
      throw ArgumentError('Authentication Token cannot be empty');
    }

    final db = await _databaseService.database;
    final encriptionKey = await TokenEncryptionService.generateKey();
    final encryptedToken = await TokenEncryptionService.encrypt(
      token,
      encriptionKey,
    );
    final encodedKey = await TokenEncryptionService.exportKey(encriptionKey);
    final now = DateTime.now().toIso8601String();

    await db.insert(AuthTokenTable.tableName, {
      AuthTokenTable.id: 1,
      AuthTokenTable.encryptedToken: encryptedToken,
      AuthTokenTable.encryptionKey: encodedKey,
      AuthTokenTable.createdAt: now,
      AuthTokenTable.updatedAt: now,
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    // Retireves and decrypts the stored authentication token.
    Future<String?> getToken() async {
      final db = await _databaseService.database;
      final result = await db.query(
        AuthTokenTable.tableName,
        where: '${AuthTokenTable.id} = ?',
        whereArgs: [1],
        limit: 1,
      );

      if (result.isEmpty) return null;
      final row = result.first;

      final encryptedToken = row[AuthTokenTable.encryptedToken] as String;
      final encodedKey = row[AuthTokenTable.encryptionKey] as String;
      final encryptionKey = TokenEncryptionService.importKey(encodedKey);
      final decryptedToken = await TokenEncryptionService.decrypt(
        encryptedToken,
        encryptionKey,
      );
      return decryptedToken;
    }
  }

  // Checks whether an authentication token exists.
  Future<bool> hasToken() async {
    final db = await _databaseService.database;
    final result = await db.query(
      AuthTokenTable.tableName,
      where: '${AuthTokenTable.id} = ?',
      whereArgs: [1],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  // Deletes the stored authentication token.
  Future<void> deleteToken() async {
    final db = await _databaseService.database;

    await db.delete(
      AuthTokenTable.tableName,
      where: '[${AuthTokenTable.id} = ?]',
      whereArgs: [1],
    );
  }
}
