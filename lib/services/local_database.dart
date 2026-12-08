import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/chat_models.dart';

class LocalDatabase {
  LocalDatabase._(this._database);

  final Database _database;

  static Future<LocalDatabase> open() async {
    final root = await getDatabasesPath();
    final database = await openDatabase(
      p.join(root, 'battrap_messenger.db'),
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE conversations (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE messages (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            conversation_id TEXT NOT NULL,
            position INTEGER NOT NULL,
            body TEXT NOT NULL,
            sent_at TEXT NOT NULL,
            FOREIGN KEY (conversation_id) REFERENCES conversations(id)
              ON DELETE CASCADE
          )
        ''');
        await db.execute(
          'CREATE INDEX messages_conversation_position '
          'ON messages(conversation_id, position)',
        );
      },
    );
    return LocalDatabase._(database);
  }

  Future<List<ChatThread>> loadChats() async {
    final rows = await _database.query(
      'conversations',
      orderBy: 'updated_at DESC',
    );
    final chats = <ChatThread>[];
    for (final row in rows) {
      final id = row['id'] as String;
      final messageRows = await _database.query(
        'messages',
        where: 'conversation_id = ?',
        whereArgs: [id],
        orderBy: 'position ASC',
      );
      final messages = messageRows.map((message) => ChatMessage(
        message['body'] as String,
        DateTime.tryParse(message['sent_at'] as String) ?? DateTime.now(),
      )).toList();
      chats.add(ChatThread(id, row['name'] as String, messages));
    }
    return chats;
  }

  Future<void> saveChats(List<ChatThread> chats) async {
    await _database.transaction((txn) async {
      await txn.delete('messages');
      await txn.delete('conversations');
      for (final chat in chats) {
        final updatedAt = chat.messages.isEmpty
            ? DateTime.now().toIso8601String()
            : chat.messages.last.time.toIso8601String();
        await txn.insert('conversations', {
          'id': chat.id,
          'name': chat.name,
          'updated_at': updatedAt,
        });
        for (var index = 0; index < chat.messages.length; index++) {
          final message = chat.messages[index];
          await txn.insert('messages', {
            'conversation_id': chat.id,
            'position': index,
            'body': message.text,
            'sent_at': message.time.toIso8601String(),
          });
        }
      }
    });
  }

  Future<void> close() => _database.close();
}
