import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/offer.dart';
import '../models/review.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initializeDatabase();
    return _database!;
  }

  Future<Database> _initializeDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'foodhub.db');

    return openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
           CREATE TABLE offers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            price REAL NOT NULL
          )
        ''');

    await _createReviewsTable(db);
      },
    );
  }

  Future<void> _createReviewsTable(Database db) async {
    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerName TEXT NOT NULL,
        rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
        comment TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertOffer(Offer offer) async {
    final db = await database;

    return db.insert(
      'offers',
      offer.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Offer>> getOffers() async {
    final db = await database;
    final rows = await db.query('offers', orderBy: 'id DESC');

    return rows.map((row) => Offer.fromMap(row)).toList();
  }

  Future<int> updateOffer(Offer offer) async {
    if (offer.id == null) {
      return 0;
    }

    final db = await database;

    return db.update(
      'offers',
      offer.toMap(),
      where: 'id = ?',
      whereArgs: [offer.id],
    );
  }

  Future<int> deleteOffer(int id) async {
    final db = await database;

    return db.delete(
      'offers',
      where: 'id = ?',
      whereArgs: [id],
    );
  }


  Future<int> insertReview(Review review) async {
    final db = await database;

    return db.insert(
      'reviews',
      review.toMap(),
    );
  }

  Future<List<Review>> getReviews() async {
    final db = await database;
    final rows = await db.query(
      'reviews',
      orderBy: 'createdAt DESC, id DESC',
    );

    return rows.map((row) => Review.fromMap(row)).toList();
  }
}