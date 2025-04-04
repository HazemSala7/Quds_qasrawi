import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:quds_yaghmour/LocalDB/DataBase/DataBase.dart';
import 'package:quds_yaghmour/Server/domains/domains.dart';
import 'package:quds_yaghmour/Services/AppBar/appbar_back.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:intl/intl.dart';

class OrdersArchivePage extends StatefulWidget {
  @override
  _OrdersArchivePageState createState() => _OrdersArchivePageState();
}

class _OrdersArchivePageState extends State<OrdersArchivePage> {
  Database? db;
  List<Map<String, dynamic>> archivedOrders = [];

  @override
  void initState() {
    super.initState();
    initDatabase();
  }

  /// ✅ **Initialize the local database and fetch orders**
  Future<void> initDatabase() async {
    db = await CartDatabaseHelper().database;
    fetchArchivedOrders();
  }

  Future<void> fetchArchivedOrders() async {
    if (db == null) return;

    final List<Map<String, dynamic>> orders =
        (await db!.query('orders_archive'))
            .map((order) => Map<String, dynamic>.from(order))
            .toList();

    for (var order in orders) {
      final List<Map<String, dynamic>> items = await db!.query(
        'order_items_archive',
        where: 'order_id = ?',
        whereArgs: [order['id']],
      );
      order['items'] = items;
    }

    setState(() {
      archivedOrders = orders;
    });
  }

  Future<void> restoreOrder(Map<String, dynamic> order) async {
    print("order");
    print(order.toString());
    print(order);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? type = prefs.getString('type');
    String? _deviceId = prefs.getString('device_id') ?? "";
    int? company_id = prefs.getInt('company_id');
    int? salesman_id = prefs.getInt('salesman_id');
    var now = DateTime.now();
    var formatterDate = DateFormat('yy-MM-dd');
    var formatterTime = DateFormat('kk:mm:ss');
    String actualDate = formatterDate.format(now);
    String actualTime = formatterTime.format(now);
    var url = type == "quds" ? AppLink.addOrderQuds : AppLink.addOrderVansale;
    if (db == null) return;

    // Prepare the fields to send in the API request
    var request = new http.MultipartRequest("POST", Uri.parse(url));

    // Sending order items
    List<Map<String, dynamic>> items = order['items'];
    List<String> ProductsIDarray = [];
    List<String> colorArray = [];
    List<String> ProductsNamearray = [];
    List<String> priceArray = [];
    List<String> qtyArray = [];
    List<String> productBarcodeArray = [];
    List<String> ponus1Array = [];
    List<String> ponus2Array = [];
    List<String> discountArray = [];
    List<String> notesArray = [];

    // Collecting product data
    for (int i = 0; i < items.length; i++) {
      var item = items[i];
      ProductsIDarray.add(item['product_id'].toString());
      colorArray.add(item['color'].toString());
      ProductsNamearray.add(item['product_name'].toString());
      priceArray.add(item['price'].toString());
      qtyArray.add(item['quantity'].toString());
      productBarcodeArray.add(item['barcode'].toString());
      ponus1Array.add(item['bonus1'].toString());
      ponus2Array.add(item['bonus2'].toString());
      discountArray.add(item['discount'].toString());
      notesArray.add("-");
    }

    // Adding fields to the request
    for (int i = 0; i < ProductsIDarray.length; i++) {
      request.fields['product_id[$i]'] = ProductsIDarray[i];
    }
    for (int i = 0; i < colorArray.length; i++) {
      request.fields['color_name[$i]'] = colorArray[i];
    }
    for (int i = 0; i < ProductsNamearray.length; i++) {
      request.fields['product_name[$i]'] = ProductsNamearray[i];
    }
    for (int i = 0; i < priceArray.length; i++) {
      request.fields['p_price[$i]'] = priceArray[i];
    }
    for (int i = 0; i < qtyArray.length; i++) {
      request.fields['p_quantity[$i]'] = qtyArray[i];
    }
    for (int i = 0; i < productBarcodeArray.length; i++) {
      request.fields['product_barcode[$i]'] = productBarcodeArray[i];
    }
    for (int i = 0; i < ponus1Array.length; i++) {
      request.fields['bonus1[$i]'] = ponus1Array[i];
    }
    for (int i = 0; i < ponus2Array.length; i++) {
      request.fields['bonus2[$i]'] = ponus2Array[i];
    }
    for (int i = 0; i < discountArray.length; i++) {
      request.fields['discount[$i]'] = discountArray[i];
    }
    for (int i = 0; i < notesArray.length; i++) {
      request.fields['notes[$i]'] = notesArray[i];
    }

    // Add other order fields
    request.fields['f_date'] = actualDate.toString();
    request.fields['f_value'] = order['total_amount'].toString();
    request.fields['device_id'] = _deviceId;
    request.fields['customer_id'] = order['customer_id'].toString();
    request.fields['company_id'] = company_id.toString();
    request.fields['salesman_id'] = salesman_id.toString();
    request.fields['lattiude'] = "0.0";
    request.fields['longitude'] = "0.0";
    request.fields['cash'] = "true";
    request.fields['f_code'] = "1";
    request.fields['f_discount'] = order['discount'].toString();
    request.fields['store_id'] = order['store_id'].toString();
    request.fields['delivery_date'] = order['deliveryDate'].toString();
    request.fields['f_time'] = actualTime.toString();
    request.fields['note'] = "";

    // Send the request
    var response = await request.send();

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("تم استرجاع الطلب بنجاح!"),
        backgroundColor: Colors.green,
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("فشل استرجاع الطلب!"),
        backgroundColor: Colors.red,
      ));
    }
  }

  /// Format currency
  String formatCurrency(double amount) {
    final format = NumberFormat.currency(locale: 'ar', symbol: "₪");
    return format.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: AppBarBack(
          title: "الأرشيف",
        ),
      ),
      body: archivedOrders.isEmpty
          ? Center(
              child: Text("لا يوجد طلبيات مأرشفة",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))
          : ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: archivedOrders.length,
              itemBuilder: (context, index) {
                var order = archivedOrders[index];
                return Card(
                  elevation: 3,
                  margin: EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ExpansionTile(
                    leading:
                        Icon(Icons.archive, color: Colors.orange, size: 32),
                    title: Text("طلب #${order['id']}",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("المبلغ: ${formatCurrency(order['total_amount'])}",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w500)),
                        Text("تاريخ: ${order['order_date']}",
                            style: TextStyle(fontSize: 14, color: Colors.grey)),
                      ],
                    ),
                    children: [
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Column(
                          children: List.generate(order['items'].length, (i) {
                            var item = order['items'][i];
                            return ListTile(
                              leading:
                                  Icon(Icons.fastfood, color: Colors.grey[700]),
                              title: Text(
                                  item['product_name'] ?? "منتج غير معروف"),
                              subtitle: Text("الكمية: ${item['quantity']}"),
                              trailing: Text(formatCurrency(
                                  item['price'] * item['quantity'])),
                            );
                          }),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: ElevatedButton.icon(
                          onPressed: () => restoreOrder(order),
                          icon: Icon(Icons.restore),
                          label: Text("استرجاع الطلب"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
    );
  }
}
