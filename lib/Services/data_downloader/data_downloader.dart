import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:quds_yaghmour/LocalDB/DataBase/DataBase.dart';
import 'package:quds_yaghmour/LocalDB/Models/LastPriceModel.dart';
import 'package:quds_yaghmour/LocalDB/Models/catch-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/catch-vansale-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/category-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/price-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/product-model-vansale.dart';
import 'package:quds_yaghmour/LocalDB/Models/product-model-quds.dart';
import 'package:quds_yaghmour/Server/domains/domains.dart';
import 'package:quds_yaghmour/Server/functions/functions.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DataDownloader {
  final FunctionsAPI _functionsAPI = FunctionsAPI();

  Future<void> _clearAllTables() async {
    var db = await CartDatabaseHelper().database;
    await db!.delete('products_quds');
    await db.delete('products_vansale');
    await db.delete('prices');
    await db.delete('categories');
    await db.delete('last_prices');
    await db.delete('catch_receipts');
    await db.delete('catch_receipt_checks');
    await db.delete('catch_receipts_vansale');
    await db.delete('catch_receipt_checks_vansale');
    print("All tables cleared.");
  }

  Future<void> downloadAndSaveData(
      ValueNotifier<double> progress, ValueNotifier<String> message) async {
    await _clearAllTables();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? company_id = prefs.getInt('company_id');
    int? salesman_id = prefs.getInt('salesman_id');
    String? type = prefs.getString('type');

    message.value = "تنزيل المنتجات .....";
    progress.value = 0.05; // Initial loading progress

    var products = [];
    int page = 1;
    int totalPages = 1; // Default in case there's no pagination

    // ✅ Step 1: Fetch the first response (to check pagination)
    var firstResponse = await _functionsAPI.getRequest(type == "quds"
        ? "${AppLink.allProductsQudsLocal}/$company_id/$salesman_id?page=1"
        : "${AppLink.allProductsVansaleProductsLocal}/$company_id/$salesman_id?page=1");

    print(
        "📡 Fetching: ${AppLink.allProductsQudsLocal}/$company_id/$salesman_id?page=1");

    if (firstResponse == null) {
      Fluttertoast.showToast(msg: "Error: No response from server.");
      return;
    }

    // ✅ Detect if the response contains pagination
    if (firstResponse.containsKey("products")) {
      var productsData = firstResponse["products"];

      if (productsData is Map && productsData.containsKey("data")) {
        // ✅ This means pagination exists
        totalPages = productsData["last_page"] ?? 1;
        print("📄 Detected paginated response with $totalPages pages.");

        // ✅ Fetch products from paginated response
        while (page <= totalPages) {
          message.value = "Downloading products... (Page $page of $totalPages)";
          print("📄 Fetching Page $page...");

          var response = await _functionsAPI.getRequest(type == "quds"
              ? "${AppLink.allProductsQudsLocal}/$company_id/$salesman_id?page=$page"
              : "${AppLink.allProductsVansaleProductsLocal}/$company_id/$salesman_id?page=$page");

          if (response != null &&
              response.containsKey("products") &&
              response["products"] is Map &&
              response["products"].containsKey("data")) {
            List<dynamic> newProducts = response["products"]["data"];
            if (newProducts.isNotEmpty) {
              products.addAll(newProducts);
              print("✅ Added ${newProducts.length} products from page $page");
            }
          }

          progress.value = 0.1 + (page / totalPages) * 0.3; // Progress update
          page++;
        }
      } else if (productsData is List) {
        // ✅ No pagination, direct product list
        print("✅ Non-paginated response detected.");
        products = productsData; // Directly assign products array
      }
    }

    print("✅ Finished fetching all products.");
    progress.value = 0.4; // ✅ Reset to 40% to indicate product download is done

    // ✅ Step 2: Save all products **at once**
    if (products.isNotEmpty) {
      type == "quds"
          ? await _saveProductsQuds(products)
          : await _saveProductsVansale(products);
    } else {
      Fluttertoast.showToast(msg: 'No products found.');
      return;
    }

    Fluttertoast.showToast(msg: 'تم تنزيل المنتجات بنجاح!');
    message.value = "تنزيل الأسعار ....";
    progress.value = 0.5; // ✅ Move to next section

    // ✅ Step 3: Download prices
    var prices =
        await _functionsAPI.getRequest("${AppLink.prices}/$company_id");
    if (prices != null && prices.containsKey("prices")) {
      await _savePrices(prices["prices"]);
      Fluttertoast.showToast(msg: 'تم تنزيل الأسعار بنجاح!');
    }

    message.value = "تنزيل سندات القبض ....";
    progress.value = 0.6; // ✅ Progress for Catches

    // ✅ Step 4: Download Catches
    var catches = await _functionsAPI.getRequest(
        "${AppLink.CatchesReceiptQabdQuds}/$company_id/$salesman_id");
    if (catches != null && catches.containsKey("qabds")) {
      await _saveCatchesQuds(catches["qabds"]);
      Fluttertoast.showToast(msg: 'تم تنزيل سندات القبض بنجاح!');
    }

    message.value = "Downloading last prices...";
    progress.value = 0.7; // ✅ Progress for last prices

    // ✅ Step 5: Download last prices
    var lastPrices =
        await _functionsAPI.getRequest("${AppLink.lastPrices}/$company_id");
    if (lastPrices != null && lastPrices.containsKey("last_prices")) {
      await _saveLastPrices(lastPrices["last_prices"]);
      Fluttertoast.showToast(msg: 'تم تنزيل أخر الاسعار بنجاح!');
    }

    message.value = "Downloading categories...";
    progress.value = 0.9; // ✅ Progress for categories

    print("dosn cate");

    // ✅ Step 5: Download categories
    var categories =
        await _functionsAPI.getRequest("${AppLink.categories}/$company_id");
    if (categories != null && categories.containsKey("categories")) {
      await _saveCategories(categories["categories"]);
      Fluttertoast.showToast(
          msg: "تم تنزيل جميع البيانات بنجاح!", backgroundColor: Colors.green);
    }
    print("done");

    message.value = "Download Complete!";
    progress.value = 1.0; // ✅ 100% Done!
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
      var db = await CartDatabaseHelper().database;
      for (var product in products) {
        await db!.insert('products_vansale', product.toJson());
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _savePrices(List<dynamic> pricesData) async {
    List<Price> prices =
        pricesData.map((priceData) => Price.fromJson(priceData)).toList();
    var db = await CartDatabaseHelper().database;
    for (var price in prices) {
      await db!.insert('prices', price.toJson());
    }
  }

  Future<void> _saveCatchesQuds(List<dynamic> catchesData) async {
    try {
      List<CatchModel> catchesQuds = catchesData
          .map((catchData) => CatchModel.fromJson(catchData))
          .toList();
      var db = await CartDatabaseHelper().database;
      for (var catchQuds in catchesQuds) {
        await db!.insert('catch_receipts', catchQuds.toJson());
      }
    } catch (e) {
      print("error here");
      print("❌ Error saving catch receipts: $e");
    }
  }

  Future<void> _saveCatchesVansale(List<dynamic> catchesData) async {
    List<CatchVansaleModel> catchesVansale = catchesData
        .map((catchData) => CatchVansaleModel.fromDatabaseJson(catchData))
        .toList();
    var db = await CartDatabaseHelper().database;
    for (var catchVansale in catchesVansale) {
      await db!.insert('catch_receipts_vansale', catchVansale.toJson());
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
    List<LastPrice> lastPrices = lastPricesData
        .map((lastPriceData) => LastPrice.fromJson(lastPriceData))
        .toList();
    var db = await CartDatabaseHelper().database;
    for (var lastPrice in lastPrices) {
      await db!.insert('last_prices', lastPrice.toJson());
    }
  }
}
