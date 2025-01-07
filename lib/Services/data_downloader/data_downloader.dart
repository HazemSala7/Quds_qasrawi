import 'package:fluttertoast/fluttertoast.dart';
import 'package:quds_yaghmour/LocalDB/DataBase/DataBase.dart';
import 'package:quds_yaghmour/LocalDB/Models/LastPriceModel.dart';
import 'package:quds_yaghmour/LocalDB/Models/category-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/price-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/product-model-vansale.dart';
import 'package:quds_yaghmour/LocalDB/Models/product-model-quds.dart';
import 'package:quds_yaghmour/Server/domains/domains.dart';
import 'package:quds_yaghmour/Server/functions/functions.dart';
import 'package:quds_yaghmour/Server/server.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Adjust according to your API service

class DataDownloader {
  final FunctionsAPI _functionsAPI = FunctionsAPI();

  Future<void> _clearAllTables() async {
    var db = await CartDatabaseHelper().database;

    await db!.delete('products_quds');
    await db!.delete('products_vansale');
    await db.delete('prices');
    await db.delete('categories');
    await db.delete('last_prices');

    print("All tables cleared.");
  }

  Future<void> downloadAndSaveData() async {
    await _clearAllTables();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? company_id = prefs.getInt('company_id');
    int? salesman_id = prefs.getInt('salesman_id');
    String? type = prefs.getString('type');
    var products = type.toString() == "quds"
        ? await _functionsAPI.getRequest(
            "${AppLink.allProductsQudsLocal}/${company_id.toString()}/${salesman_id.toString()}")
        : await _functionsAPI.getRequest(
            "${AppLink.allProductsVansaleProductsLocal}/${company_id.toString()}/${salesman_id.toString()}");

    type.toString() == "quds"
        ? await _saveProductsQuds(products["products"])
        : await _saveProductsVansale(products["products"]);
    Fluttertoast.showToast(msg: 'تم تنزيل  المنتجات بنجاح!');

    // Download prices
    var prices = await _functionsAPI
        .getRequest("${AppLink.prices}/${company_id.toString()}");
    await _savePrices(prices["prices"]);
    Fluttertoast.showToast(msg: 'تم تنزيل  الاسعار بنجاح!');

    // Download last prices
    var lastPrices = await _functionsAPI
        .getRequest("${AppLink.lastPrices}/${company_id.toString()}");
    await _saveLastPrices(lastPrices["last_prices"]);
    Fluttertoast.showToast(msg: 'تم تنزيل أخر الاسعار بنجاح!');

    // Download categories
    var categories = await _functionsAPI
        .getRequest("${AppLink.categories}/${company_id.toString()}");
    await _saveCategories(categories["categories"]);

    Fluttertoast.showToast(msg: "تم تنزيل جميع البيانات بنجاح!");
  }

  Future<void> _saveProductsQuds(List<dynamic> productsData) async {
    try {
      List<ProductQuds> products = productsData
          .map((productData) => ProductQuds.fromJson(productData))
          .toList();
      var db = await CartDatabaseHelper().database;
      for (var product in products) {
        await db!.insert('products_quds', product.toJson());
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  Future<void> _saveProductsVansale(List<dynamic> productsData) async {
    try {
      List<ProductVansale> products = productsData
          .map((productData) => ProductVansale.fromJson(productData))
          .toList();

      // Use CartDatabaseHelper to save products
      var db = await CartDatabaseHelper().database;
      for (var product in products) {
        await db!.insert('products_vansale', product.toJson());
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _savePrices(List<dynamic> pricesData) async {
    // Convert dynamic data to a list of Price objects
    List<Price> prices =
        pricesData.map((priceData) => Price.fromJson(priceData)).toList();

    var db = await CartDatabaseHelper().database;
    for (var price in prices) {
      await db!.insert('prices', price.toJson());
    }
  }

  Future<void> _saveCategories(List<dynamic> categoriesData) async {
    List<Category> categories = categoriesData
        .map((categoryData) => Category.fromJson(categoryData))
        .toList();
    var db = await CartDatabaseHelper().database;
    for (var category in categories) {
      await db!.insert('categories', category.toJson());
    }
  }

  Future<void> _saveLastPrices(List<dynamic> lastPricesData) async {
    print("1 - lastPricesData: $lastPricesData"); // Debugging to see the data

    List<LastPrice> lastPrices = lastPricesData
        .map((lastPriceData) => LastPrice.fromJson(lastPriceData))
        .toList();

    print("2 - Successfully converted last prices");

    var db = await CartDatabaseHelper().database;

    print("3 - Database initialized for last prices");

    for (var lastPrice in lastPrices) {
      try {
        await db!.insert('last_prices', lastPrice.toJson());
      } catch (e) {
        print('Error during insert: $e');
      }
    }

    print("4 - Successfully saved last prices");
  }
}
