import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quds_yaghmour/LocalDB/Models/catch-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/catch-vansale-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/category-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/check-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/check-vansale-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-archive-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-item-archive-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-item-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-item-vansale-archive-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-item-vansale-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-vansale-archive-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/order-vansale-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/product-model-vansale.dart';
import 'package:sqflite/sqflite.dart';
import '../Models/CartModel.dart';

class CartDatabaseHelper {
  static final CartDatabaseHelper _instance = CartDatabaseHelper._internal();
  static final int dbVersion = 15;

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
    await db.execute('DROP TABLE IF EXISTS orders');
    await db.execute('DROP TABLE IF EXISTS orders_vansale');
    await db.execute('DROP TABLE IF EXISTS order_items');
    await db.execute('DROP TABLE IF EXISTS order_items_vansale');
    await db.execute('DROP TABLE IF EXISTS orders_archive');
    await db.execute('DROP TABLE IF EXISTS orders_vansale_archive');
    await db.execute('DROP TABLE IF EXISTS order_items_archive');
    await db.execute('DROP TABLE IF EXISTS order_items_vansale_archive');
    await db.execute('DROP TABLE IF EXISTS catch_receipts');
    await db.execute('DROP TABLE IF EXISTS catch_receipts_vansale');
    await db.execute('DROP TABLE IF EXISTS catch_receipt_checks');
    await db.execute('DROP TABLE IF EXISTS catch_receipt_checks_vansale');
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
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id TEXT,
        store_id TEXT,
        total_amount REAL,
        discount REAL,
        cash_paid REAL,
        order_date TEXT,
        order_time TEXT,
        deliveryDate TEXT,
        status TEXT DEFAULT 'pending'
      )
    ''');

    // ✅ Create Order Items Table (Cart Items)
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER,
        product_id TEXT,
        product_name TEXT,
        bonus1 TEXT,
        bonus2 TEXT,
        quantity REAL,
        price REAL,
        discount REAL,
        total REAL,
        color TEXT,
        barcode TEXT,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE orders_archive (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id TEXT,
        store_id TEXT,
        total_amount REAL,
        discount REAL,
        cash_paid REAL,
        order_date TEXT,
        order_time TEXT,
        deliveryDate TEXT,
        status TEXT DEFAULT 'pending'
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items_archive (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER,
        product_id TEXT,
        product_name TEXT,
        bonus1 TEXT,
        bonus2 TEXT,
        quantity REAL,
        price REAL,
        discount REAL,
        total REAL,
        color TEXT,
        barcode TEXT,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE orders_vansale (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id TEXT,
        store_id TEXT,
        latitude TEXT,
        longitude TEXT,
        total_amount REAL,
        discount REAL,
        cash_paid REAL,
        order_date TEXT,
        deliveryDate TEXT,
        order_time TEXT,
        status TEXT DEFAULT 'pending'
      )
    ''');

    // ✅ Create Order Items Table (Cart Items)
    await db.execute('''
      CREATE TABLE order_items_vansale (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER,
        product_id TEXT,
        product_name TEXT,
        bonus1 TEXT,
        bonus2 TEXT,
        quantity REAL,
        price REAL,
        discount REAL,
        total REAL,
        color TEXT,
        barcode TEXT,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE orders_vansale_archive (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id TEXT,
        store_id TEXT,
        latitude TEXT,
        longitude TEXT,
        total_amount REAL,
        discount REAL,
        cash_paid REAL,
        order_date TEXT,
        deliveryDate TEXT,
        order_time TEXT,
        status TEXT DEFAULT 'pending'
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items_vansale_archive (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER,
        product_id TEXT,
        product_name TEXT,
        bonus1 TEXT,
        bonus2 TEXT,
        quantity REAL,
        price REAL,
        discount REAL,
        total REAL,
        color TEXT,
        barcode TEXT,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
  CREATE TABLE IF NOT EXISTS catch_receipts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    customerID TEXT NOT NULL,
    customerName TEXT NOT NULL,
    cashAmount REAL NOT NULL,
    discount REAL NOT NULL,
    totalChecks REAL NOT NULL,
    finalTotal REAL NOT NULL,
    notes TEXT NOT NULL,
    qType TEXT NOT NULL,
    date TEXT NOT NULL,
    time TEXT NOT NULL,
    isUploaded INTEGER NOT NULL DEFAULT 0
  )
''');
    await db.execute('''
  CREATE TABLE IF NOT EXISTS catch_receipt_checks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    receiptId INTEGER NOT NULL,
    checkNumber TEXT NOT NULL,
    checkValue REAL NOT NULL,
    checkDate TEXT NOT NULL,
    bankNumber TEXT NOT NULL,
    accountNumber TEXT NOT NULL,
    FOREIGN KEY (receiptId) REFERENCES catch_receipts(id) ON DELETE CASCADE
  )
''');
    await db.execute('''
  CREATE TABLE IF NOT EXISTS catch_receipts_vansale (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    customerID TEXT NOT NULL,
    customerName TEXT NOT NULL,
    cashAmount REAL NOT NULL,
    discount REAL NOT NULL,
    totalChecks REAL NOT NULL,
    finalTotal REAL NOT NULL,
    notes TEXT NOT NULL,
    qType TEXT NOT NULL,
    date TEXT NOT NULL,
    time TEXT NOT NULL,
    isUploaded INTEGER NOT NULL DEFAULT 0
  )
''');
    await db.execute('''
  CREATE TABLE IF NOT EXISTS catch_receipt_checks_vansale (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    receiptId INTEGER NOT NULL,
    checkNumber TEXT NOT NULL,
    checkValue REAL NOT NULL,
    checkDate TEXT NOT NULL,
    bankNumber TEXT NOT NULL,
    accountNumber TEXT NOT NULL,
    FOREIGN KEY (receiptId) REFERENCES catch_receipts(id) ON DELETE CASCADE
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

  // ✅ Insert Order and Get order_id
  Future<int> insertOrder(OrderModel order) async {
    final db = await database;
    return await db!.insert('orders', order.toJson());
  }

  // ✅ Insert Order Items (Cart Items) with order_id
  Future<void> insertOrderItems(int orderId, List<OrderItemModel> items) async {
    final db = await database;
    for (var item in items) {
      item.orderId = orderId; // Assign order_id
      await db!.insert('order_items', item.toJson());
    }
  }

  Future<List<Map<String, dynamic>>> getPendingOrders() async {
    final db = await database;
    return await db!.query('orders'); // ✅ Fetch orders only (no joins)
  }

  // ✅ Delete Order & Its Items
  Future<int> deleteOrder(int orderId) async {
    final db = await database;
    return await db!.delete('orders', where: "id = ?", whereArgs: [orderId]);
  }

  Future<void> clearOrders() async {
    final db = await database;
    await db!.delete('order_items');
    await db.delete('orders');
  }

  Future<List<Map<String, dynamic>>> getOrderItems(int orderId) async {
    final db = await database;
    return await db!.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
  }

  Future<List<Map<String, dynamic>>> getAllOrderItems() async {
    final db = await database;
    return await db!.query(
      'order_items',
    );
  }

  Future<List<Map<String, dynamic>>> getAllOrderItemsVansale() async {
    final db = await database;
    return await db!.query(
      'order_items_vansale',
    );
  }

  // For Archive Orders
  Future<int> insertOrderArchive(OrderArchiveModel order) async {
    final db = await database;
    return await db!.insert('orders_archive', order.toJson());
  }

  // ✅ Insert Order Items (Cart Items) with order_id
  Future<void> insertOrderItemsArchive(
      int orderId, List<OrderItemArchiveModel> items) async {
    final db = await database;
    for (var item in items) {
      item.orderId = orderId; // Assign order_id
      await db!.insert('order_items_archive', item.toJson());
    }
  }

  Future<List<Map<String, dynamic>>> getPendingOrdersArchive() async {
    final db = await database;
    return await db!.query('orders_archive'); // ✅ Fetch orders only (no joins)
  }

  // ✅ Delete Order & Its Items
  Future<int> deleteOrderArchive(int orderId) async {
    final db = await database;
    return await db!
        .delete('orders_archive', where: "id = ?", whereArgs: [orderId]);
  }

  Future<void> clearOrdersArchive() async {
    final db = await database;
    await db!.delete('order_items_archive');
    await db.delete('orders_archive');
  }

  Future<List<Map<String, dynamic>>> getOrderItemsArchive(int orderId) async {
    final db = await database;
    return await db!.query(
      'order_items_archive',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
  }

  Future<List<Map<String, dynamic>>> getAllOrderItemsArchive() async {
    final db = await database;
    return await db!.query(
      'order_items_archive',
    );
  }

  Future<List<Map<String, dynamic>>> getAllOrderItemsVansaleArchive() async {
    final db = await database;
    return await db!.query(
      'order_items_vansale_archive',
    );
  }
  // For Archive Orders

  // ✅ Insert Order and Get order_id
  Future<int> insertOrderVansale(OrderVansaleModel order) async {
    final db = await database;
    return await db!.insert('orders_vansale', order.toJson());
  }

  Future<int> insertOrderVansaleArchive(OrderVansaleArchiveModel order) async {
    final db = await database;
    return await db!.insert('orders_vansale_archive', order.toJson());
  }

  // ✅ Insert Order Items (Cart Items) with order_id
  Future<void> insertOrderItemsVansale(
      int orderId, List<OrderItemVansaleModel> items) async {
    final db = await database;
    for (var item in items) {
      print("item.toJson()");
      print(item.toJson());
      item.orderId = orderId;
      await db!.insert('order_items_vansale', item.toJson());
    }
  }

  Future<void> insertOrderItemsVansaleArchive(
      int orderId, List<OrderItemVansaleArchiveModel> items) async {
    final db = await database;
    for (var item in items) {
      item.orderId = orderId;
      await db!.insert('order_items_vansale_archive', item.toJson());
    }
  }

  // ✅ Fetch Orders with Their Items
  Future<List<Map<String, dynamic>>> getPendingOrdersVansale() async {
    final db = await database;
    return await db!.query('orders_vansale');
  }

  // ✅ Delete Order & Its Items
  Future<int> deleteOrderVansale(int orderId) async {
    final db = await database;
    return await db!
        .delete('orders_vansale', where: "id = ?", whereArgs: [orderId]);
  }

  Future<void> clearOrdersVansale() async {
    final db = await database;
    await db!.delete('order_items_vansale');
    await db.delete('orders_vansale');
  }

  Future<List<Map<String, dynamic>>> getOrderItemsVansale(int orderId) async {
    final db = await database;
    return await db!.query(
      'order_items_vansale',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
  }

  Future<void> insertCheck(CheckModel check) async {
    final db = await database;
    await db!.insert('catch_receipt_checks', check.toJson());
  }

  Future<void> insertCheckVansale(CheckVansaleModel check) async {
    final db = await database;
    await db!.insert('catch_receipt_checks_vansale', check.toJson());
  }

  Future<List<CheckModel>> getChecksByReceiptId(int receiptId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db!.query(
      'catch_receipt_checks',
      where: 'receiptId = ?',
      whereArgs: [receiptId],
    );

    return List.generate(maps.length, (i) => CheckModel.fromJson(maps[i]));
  }

  Future<List<CatchModel>> getUnuploadedCatchReceipts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db!.query(
      'catch_receipts',
    );
    return List.generate(maps.length, (i) {
      return CatchModel.fromDatabaseJson(maps[i]);
    });
  }

  Future<List<CatchVansaleModel>> getUnuploadedCatchReceiptsVansale() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db!.query(
      'catch_receipts_vansale',
    );
    return List.generate(maps.length, (i) {
      return CatchVansaleModel.fromDatabaseJson(maps[i]);
    });
  }

  Future<List<CatchModel>> getAllCatchReceipts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db!.query('catch_receipts');
    print("maps");
    print(maps);
    return List.generate(maps.length, (i) {
      return CatchModel(
        id: maps[i]['id'],
        customerID: maps[i]['customerID']?.toString() ?? '',
        customerName: maps[i]['customerName']?.toString() ?? '-',
        cashAmount: _convertToDouble(maps[i]['cashAmount']),
        totalChecks: _convertToDouble(maps[i]['totalChecks']),
        discount: _convertToDouble(maps[i]['discount']),
        finalTotal: _convertToDouble(maps[i]['cashAmount']) +
            _convertToDouble(maps[i]['totalChecks']) -
            _convertToDouble(maps[i]['discount']),
        notes: maps[i]['notes']?.toString() ?? '',
        qType: maps[i]['qType']?.toString() ?? '',
        date: maps[i]['date']?.toString() ?? '',
        time: maps[i]['time']?.toString() ?? '',
        isUploaded: maps[i]['isUploaded'] ? 1 : 0,
      );
    });
  }

  static double _convertToDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  Future<List<CatchModel>> getCatchReceipts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db!.query(
      'catch_receipts',
      where: 'qType = ?',
      whereArgs: ['qabd'],
    );
    return List.generate(maps.length, (i) => CatchModel.fromJson(maps[i]));
  }

  Future<List<CatchVansaleModel>> getCatchReceiptsVansale() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db!.query(
      'catch_receipts_vansale',
      where: 'qType = ?',
      whereArgs: ['qabd'],
    );
    return List.generate(
        maps.length, (i) => CatchVansaleModel.fromDatabaseJson(maps[i]));
  }

  /// ✅ Get check data for a receipt Quds
  Future<List<Map<String, dynamic>>> getCheckDataByReceiptId(
      int receiptId) async {
    final db = await database;
    return await db!.query(
      'catch_receipt_checks',
      where: 'receiptId = ?',
      whereArgs: [receiptId],
    );
  }

  /// ✅ Get check data for a receipt Vansale
  Future<List<Map<String, dynamic>>> getCheckDataByReceiptIdVansale(
      int receiptId) async {
    final db = await database;
    return await db!.query(
      'catch_receipt_checks_vansale',
      where: 'receiptId = ?',
      whereArgs: [receiptId],
    );
  }

  /// ✅ Clear all receipts after syncing
  Future<void> clearCatchReceipts() async {
    final db = await database;
    await db!.delete('catch_receipt_checks');
    await db!.delete('catch_receipts');
  }

  // Insert a new Catch Receipt when offline
  Future<int> insertCatchReceipt(CatchModel receipt) async {
    final db = await database;
    return await db!.insert('catch_receipts', receipt.toJson());
  }

  // Insert a new Catch Receipt Vansake when offline
  Future<int> insertCatchReceiptVansale(CatchVansaleModel receipt) async {
    final db = await database;
    return await db!.insert('catch_receipts_vansale', receipt.toJson());
  }

// Mark Catch Receipt as uploaded
  Future<void> markCatchReceiptAsUploaded(int id) async {
    final db = await database;
    await db!.update('catch_receipts', {'isUploaded': 1},
        where: 'id = ?', whereArgs: [id]);
  }

// Clear all uploaded receipts from local database
  Future<void> deleteUploadedCatchReceipts() async {
    final db = await database;
    await db!.delete('catch_receipts', where: 'isUploaded = 1');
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
