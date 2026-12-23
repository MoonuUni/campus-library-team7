import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/book.dart';
import '../models/loan.dart';

/// Offline storage (SQLite, singleton as in Lab 5).
/// loans.book_id references books.id; dates are milliseconds since epoch.
class LocalDatabase {
  LocalDatabase._();
  static final LocalDatabase instance = LocalDatabase._();

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    return openDatabase(
      join(dir.path, 'campus_library.db'),
      version: 1,
      // SQLite ignores foreign keys unless they are switched on.
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE books (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            publisher TEXT NOT NULL DEFAULT '',
            year INTEGER,
            cover_id INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE loans (
            id TEXT PRIMARY KEY,
            uid TEXT NOT NULL,
            book_id TEXT NOT NULL REFERENCES books (id),
            borrowed_at INTEGER NOT NULL,
            due_at INTEGER NOT NULL,
            returned_at INTEGER,
            source TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT ''
          )
        ''');
        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// READ: loans of one reader with their book, nearest due date first.
  Future<List<Loan>> getLoans(String uid) async {
    final db = await _database;
    final rows = await db.rawQuery('''
      SELECT loans.*, books.title, books.author, books.publisher,
             books.year, books.cover_id
      FROM loans
      JOIN books ON books.id = loans.book_id
      WHERE loans.uid = ?
      ORDER BY loans.returned_at IS NOT NULL, loans.due_at
    ''', [uid]);
    return rows.map(Loan.fromRow).toList();
  }

  /// Mirrors the reader's Firebase loans. Keeps notes and manual rows.
  Future<void> syncLoans(String uid, List<Loan> remote) async {
    final db = await _database;
    await db.transaction((txn) async {
      for (final loan in remote) {
        await _saveBook(txn, loan.book);
        await _updateOrInsert(txn, 'loans', loan.id, {
          'uid': uid,
          'book_id': loan.book.id,
          'borrowed_at': loan.borrowedAt.millisecondsSinceEpoch,
          'due_at': loan.dueAt.millisecondsSinceEpoch,
          'returned_at': loan.returnedAt?.millisecondsSinceEpoch,
          'source': LoanSource.library,
        });
      }
      // Drop library loans that no longer exist on the server.
      final keep = remote.map((loan) => loan.id).toSet();
      final local = await txn.query(
        'loans',
        columns: ['id'],
        where: 'uid = ? AND source = ?',
        whereArgs: [uid, LoanSource.library],
      );
      for (final row in local) {
        if (!keep.contains(row['id'])) {
          await txn.delete('loans', where: 'id = ?', whereArgs: [row['id']]);
        }
      }
    });
  }

  // TODO(offline): CREATE. Save loan.book with _saveBook, then insert the loan
  // with source = LoanSource.manual, both inside one db.transaction.
  Future<void> addManualLoan(Loan loan) {
    throw UnimplementedError('LocalDatabase.addManualLoan');
  }

  // TODO(offline): UPDATE the note column of one loan (library or manual).
  Future<void> updateNote(String loanId, String note) {
    throw UnimplementedError('LocalDatabase.updateNote');
  }

  // TODO(offline): DELETE one loan, only if source = LoanSource.manual.
  Future<void> deleteManualLoan(String loanId) {
    throw UnimplementedError('LocalDatabase.deleteManualLoan');
  }

  // TODO(offline): read / write one row of the settings table.
  Future<String?> getSetting(String key) {
    throw UnimplementedError('LocalDatabase.getSetting');
  }

  Future<void> setSetting(String key, String value) {
    throw UnimplementedError('LocalDatabase.setSetting');
  }

  Future<void> _saveBook(DatabaseExecutor db, Book book) {
    return _updateOrInsert(db, 'books', book.id, {
      'title': book.title,
      'author': book.author,
      'publisher': book.publisher,
      'year': book.year,
      'cover_id': book.coverId,
    });
  }

  /// Updates the row, or inserts it when missing. Do not swap this for
  /// ConflictAlgorithm.replace: REPLACE deletes the old row first, which
  /// breaks the foreign key and wipes notes.
  Future<void> _updateOrInsert(
    DatabaseExecutor db,
    String table,
    String id,
    Map<String, Object?> values,
  ) async {
    final changed =
        await db.update(table, values, where: 'id = ?', whereArgs: [id]);
    if (changed == 0) await db.insert(table, {'id': id, ...values});
  }
}
