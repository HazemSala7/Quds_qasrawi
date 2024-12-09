import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quds_yaghmour/LocalDB/Models/category-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/product-model-vansale.dart';
import 'package:sqflite/sqflite.dart';
import '../Models/CartModel.dart';

class CartDatabaseHelper {
  static final CartDatabaseHelper _instance = CartDatabaseHelper._internal();
  static final int dbVersion = 10;

  factory CartDatabaseHelper() => _instance;

  CartDatabaseHelper._internal();

  static Database? _database;

  Future<Database?> get database async {
    if (_database != null) return _database;

    _database = await _initDatabase();
    return _database;
  }

  Future<CartItem?> getCartItemByProductId(int productId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db!.query(
      'cart',
      where: 'productId = ?',
      whereArgs: [productId],
    );

    if (maps.isEmpty) {
      return null;
    }

    return CartItem.fromJson(maps.first);
  }

  Future<ProductVansale?> getProductVansaleItemByProductId(
      int productId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db!.query(
      'products_vansale',
      where: 'id = ?',
      whereArgs: [productId],
    );

    if (maps.isEmpty) {
      return null;
    }

    return ProductVansale.fromJson(maps.first);
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'quds.db');

    return await openDatabase(
      path,
      version: dbVersion,
      onUpgrade: _onUpgrade,
      onCreate: _createDb,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await db.execute('DROP TABLE IF EXISTS cart');
    await db.execute('DROP TABLE IF EXISTS products_quds');
    await db.execute('DROP TABLE IF EXISTS products_vansale');
    await db.execute('DROP TABLE IF EXISTS prices');
    await db.execute('DROP TABLE IF EXISTS categories');
    await db.execute('DROP TABLE IF EXISTS last_prices');
    await _createDb(db, dbVersion);
  }

  Future<void> _createDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cart (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId TEXT NOT NULL,
        notes TEXT NOT NULL,
        name TEXT NOT NULL,
        productBarcode TEXT NOT NULL,
        image TEXT NOT NULL,
        color TEXT NOT NULL,
        colorsNames TEXT NOT NULL,
        quantityexists DOUBLE  NOT NULL,
        price REAL NOT NULL,
        quantity DOUBLE  NOT NULL,
        ponus1 INTEGER NOT NULL,
        ponus2 INTEGER NOT NULL,
        discount REAL NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE products_quds (
        id TEXT NOT NULL,
        p_name TEXT NOT NULL,
        company_id TEXT NOT NULL,
        images TEXT NOT NULL,
        description TEXT NOT NULL,
        quantity TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        product_barcode TEXT NOT NULL
      )
  ''');

    await db.execute('''
      CREATE TABLE products_vansale (
        id TEXT NOT NULL,
        p_name TEXT NOT NULL,
        company_id TEXT NOT NULL,
        salesman_id TEXT NOT NULL,
        images TEXT NOT NULL,
        description TEXT NOT NULL,
        quantity TEXT NOT NULL,
        product_barcode TEXT NOT NULL
      )
  ''');

    await db.execute('''
    CREATE TABLE prices (
      id INTEGER NOT NULL,
      product_id TEXT NOT NULL,
      price_code TEXT NOT NULL,
      price TEXT NOT NULL,
      company_id INTEGER NOT NULL
    )
  ''');

    await db.execute('''
    CREATE TABLE categories (
      id INTEGER NOT NULL,
      name TEXT NOT NULL,
      company_id INTEGER NOT NULL,
      salesman_id INTEGER NOT NULL
    )
  ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS last_prices (
      id INTEGER PRIMARY KEY,
      company_id INTEGER,
      product_id INTEGER,
      customer_id INTEGER,
      price REAL
  );
  ''');
  }

  // Method to clear the cart database
  Future<void> clearCart() async {
    final db = await database;
    await db!.delete('cart'); // Delete all records from the 'cart' table
  }

  Future<int> insertCartItem(CartItem item) async {
    final db = await database;
    return await db!.insert('cart', item.toJson());
  }

  Future<List<CartItem>> getCartItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db!.query('cart');
    return List.generate(
      maps.length,
      (i) => CartItem.fromJson(maps[i]),
    );
  }

  Future<void> deleteCartItem(int id) async {
    final db = await database;
    await db!.delete('cart', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateCartItem(CartItem item) async {
    final db = await database;
    await db!.update(
      'cart',
      item.toJson(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> updateProductVansaleItem(ProductVansale item) async {
    final db = await database;
    await db!.update(
      'products_vansale',
      item.toJson(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> insertCategory(Category category) async {
    final db = await database;
    return await db!.insert('categories', category.toJson());
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await database;
    return await db!.query('categories');
  }

  Future<List<Map<String, dynamic>>> getProductsVansale() async {
    final db = await database;
    return await db!.query('products_vansale');
  }

  Future<List<Map<String, dynamic>>> getProductsQuds() async {
    final db = await database;
    return await db!.query('products_quds');
  }

  Future<List<Map<String, dynamic>>> getPrices() async {
    final db = await database;
    return await db!.query('prices');
  }

  Future<List<Map<String, dynamic>>> getLastPrices() async {
    final db = await database;
    return await db!.query('last_prices');
  }

  Future<void> clearCategories() async {
    final db = await database;
    await db!.delete('categories');
  }
}
