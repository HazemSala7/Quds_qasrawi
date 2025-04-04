import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:quds_yaghmour/LocalDB/DataBase/DataBase.dart';
import 'package:quds_yaghmour/LocalDB/Models/catch-model.dart';
import 'package:quds_yaghmour/LocalDB/Models/catch-vansale-model.dart';
import 'package:quds_yaghmour/Screens/customer_details/customer_details.dart';
import 'package:quds_yaghmour/Screens/customers/customer_card/customer_card.dart';
import 'package:quds_yaghmour/Server/functions/functions.dart';
import 'package:quds_yaghmour/Server/server.dart' as globals;
import 'package:quds_yaghmour/Services/AppBar/appbar.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:http/http.dart' as http;
import 'package:quds_yaghmour/Services/data_downloader/data_downloader.dart';
import 'package:quds_yaghmour/components/button-widget/button-widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Services/Drawer/drawer.dart';

class Customers extends StatefulWidget {
  List CustomersArray;
  var companiesArray;
  Customers({
    Key? key,
    required this.CustomersArray,
    this.companiesArray,
  }) : super(key: key);

  @override
  State<Customers> createState() => _CustomersState();
}

class _CustomersState extends State<Customers> {
  @override
  bool search = false;
  var filteredCustomers = [];
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
  TextEditingController qrCodeController = TextEditingController();
  Widget build(BuildContext context) {
    return Container(
      color: globals.Main_Color,
      child: SafeArea(
          child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Scaffold(
            key: _scaffoldState,
            drawer: DrawerMain(),
            appBar: PreferredSize(
                child: AppBarMain(), preferredSize: Size.fromHeight(50)),
            body: SingleChildScrollView(
                child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 10, left: 10, top: 25),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          height: 50,
                          child: TextField(
                            onChanged: (searchInput) {
                              if (searchInput.isEmpty) {
                                setState(() {
                                  filteredCustomers = widget.CustomersArray;
                                });
                              } else {
                                setState(() {
                                  filteredCustomers = widget.CustomersArray;
                                  filteredCustomers = filteredCustomers
                                      .where((customer) =>
                                          customer['c_name']
                                              .toLowerCase()
                                              .contains(
                                                  searchInput.toLowerCase()) ||
                                          customer['c_name']
                                              .contains(searchInput))
                                      .toList();
                                });
                              }
                            },
                            textInputAction: TextInputAction.done,
                            textAlign: TextAlign.center,
                            obscureText: false,
                            decoration: InputDecoration(
                              hintText: 'بحث عن أسم الزبون',
                              hintStyle: TextStyle(
                                  fontWeight: FontWeight.w400, fontSize: 14),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: globals.Main_Color, width: 2.0),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                    width: 2.0, color: Color(0xffD6D3D3)),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 15,
                      ),
                      Expanded(
                        flex: 1,
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            Container(
                              height: 50,
                              child: TextField(
                                controller: qrCodeController,
                                onChanged: (searchInput) {},
                                textInputAction: TextInputAction.done,
                                textAlign: TextAlign.start,
                                obscureText: false,
                                decoration: InputDecoration(
                                  hintText: 'بحث من خلال QR',
                                  hintStyle: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: globals.Main_Color, width: 2.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        width: 2.0, color: Color(0xffD6D3D3)),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: InkWell(
                                onTap: () {
                                  var customer =
                                      widget.CustomersArray.firstWhere(
                                    (customer) =>
                                        customer['id'].toString() ==
                                        qrCodeController.text,
                                    orElse: () => null,
                                  );

                                  if (customer != null) {
                                    // Navigate to the customer's page
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => CustomerDetails(
                                          edit: customer["c_name"].toString() ==
                                                  "زبون جديد"
                                              ? true
                                              : false,
                                          balance: customer["c_balance"],
                                          lattitude:
                                              customer["latitude"] ?? 0.0,
                                          longitude:
                                              customer["longitude"] ?? 0.0,
                                          id: customer["id"],
                                          name: customer["c_name"],
                                        ),
                                      ),
                                    );
                                  } else {
                                    // Handle no results found
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text('No customer found')),
                                    );
                                  }
                                },
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [
                                        Color.fromRGBO(83, 89, 219, 1),
                                        Color.fromRGBO(32, 39, 160, 0.6),
                                      ]),
                                      borderRadius: BorderRadius.circular(100)),
                                  child: Center(
                                    child: Icon(
                                      Icons.search,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: Container(
                    height: 40,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 15, left: 15),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Container(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [
                                    Color.fromRGBO(83, 89, 219, 1),
                                    Color.fromRGBO(32, 39, 160, 0.6),
                                  ]),
                                  border: Border.all(color: Colors.white)),
                              child: Center(
                                child: Text(
                                  "الرقم",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Container(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [
                                    Color.fromRGBO(83, 89, 219, 1),
                                    Color.fromRGBO(32, 39, 160, 0.6),
                                  ]),
                                  border: Border.all(color: Colors.white)),
                              child: Center(
                                child: Text(
                                  "أسم الزبون",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: Container(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [
                                    Color.fromRGBO(83, 89, 219, 1),
                                    Color.fromRGBO(32, 39, 160, 0.6),
                                  ]),
                                  border: Border.all(color: Colors.white)),
                              child: Center(
                                child: Text(
                                  "رقم الهاتف",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  scrollDirection: Axis.vertical,
                  itemCount: filteredCustomers.length,
                  itemBuilder: (BuildContext context, int index) {
                    return CustomerCard(
                      lattitude: filteredCustomers[index]['latitude'] ?? 0.0,
                      longitude: filteredCustomers[index]['longitude'] ?? 0.0,
                      index: index,
                      id: filteredCustomers[index]['id'] ?? 0,
                      name: filteredCustomers[index]['c_name'] ?? "",
                      cash: filteredCustomers[index]['cash'] ?? "",
                      balance: filteredCustomers[index]['c_balance'].toString(),
                      price_code: filteredCustomers[index]['price_code'] ?? "",
                      phone: filteredCustomers[index]['phone1'] ?? " - ",
                    );
                  },
                ),
              ],
            )),
          ),
          Visibility(
            visible: !globals.isOnline,
            child: Material(
              child: Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                  Color.fromRGBO(83, 89, 219, 1),
                  Color.fromRGBO(32, 39, 160, 0.6),
                ])),
                child: Row(
                  children: [
                    Expanded(
                        flex: 1,
                        child: InkWell(
                          onTap: () async {
                            final List<ConnectivityResult> connectivityResult =
                                await (Connectivity().checkConnectivity());

                            if (connectivityResult
                                .contains(ConnectivityResult.wifi)) {
                              await syncData(context);
                            } else {
                              Fluttertoast.showToast(
                                  msg: "لا يوجد اتصال بالانترنت");
                            }
                          },
                          child: Container(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.upload,
                                  color: Colors.white,
                                ),
                                Text(
                                  "تصدير",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.white),
                                )
                              ],
                            ),
                          ),
                        )),
                    Expanded(
                        flex: 1,
                        child: InkWell(
                          onTap: () async {
                            final dbHelper = CartDatabaseHelper();
                            List<CatchModel> receipts =
                                await dbHelper.getUnuploadedCatchReceipts();
                            List<CatchVansaleModel> receiptsVansale =
                                await dbHelper
                                    .getUnuploadedCatchReceiptsVansale();

                            List<Map<String, dynamic>> localOrders =
                                await dbHelper.getPendingOrders();

                            List<Map<String, dynamic>> localOrdersVansale =
                                await dbHelper.getPendingOrdersVansale();

                            if (receipts.isEmpty &&
                                receiptsVansale.isEmpty &&
                                localOrders.isEmpty &&
                                localOrdersVansale.isEmpty) {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    content: Text(
                                        'هل أنت متأكد انك تريد مزامنة البيانات ؟ '),
                                    actions: <Widget>[
                                      ButtonWidget(
                                          name: "نعم",
                                          height: 40,
                                          width: 100,
                                          BorderColor: globals.Main_Color,
                                          FontSize: 16,
                                          OnClickFunction: () async {
                                            if (!globals.isOnline) {
                                              ValueNotifier<String> message =
                                                  ValueNotifier<String>(
                                                      "Starting...");
                                              ValueNotifier<double> progress =
                                                  ValueNotifier<double>(0.0);
                                              showProgressDialog(
                                                  context, message, progress);
                                              try {
                                                await dataDownloader
                                                    .downloadAndSaveData(
                                                        progress, message);
                                              } catch (e) {
                                                print("error");
                                                print(e);
                                                Fluttertoast.showToast(
                                                    msg:
                                                        'Failed to download data');
                                                Navigator.pop(context);
                                              } finally {
                                                if (Navigator.canPop(context)) {
                                                  // ✅ Ensure there is an open dialog before closing
                                                  Navigator.of(context,
                                                          rootNavigator: true)
                                                      .pop();
                                                  Navigator.pop(context);
                                                }
                                              }
                                            } else {
                                              showDialog(
                                                context: context,
                                                builder:
                                                    (BuildContext context) {
                                                  return AlertDialog(
                                                    content: Text(
                                                        'لا يمكن مزامنة البيانات حتى يكون وضع العمل محليا مفعل'),
                                                    actions: <Widget>[
                                                      ButtonWidget(
                                                          name: "حسنا",
                                                          height: 40,
                                                          width: 100,
                                                          BorderColor: globals
                                                              .Main_Color,
                                                          FontSize: 16,
                                                          OnClickFunction: () {
                                                            Navigator.of(
                                                                    context)
                                                                .pop();
                                                          },
                                                          BorderRaduis: 10,
                                                          ButtonColor: globals
                                                              .Main_Color,
                                                          NameColor:
                                                              Colors.white)
                                                    ],
                                                  );
                                                },
                                              );
                                            }
                                          },
                                          BorderRaduis: 10,
                                          ButtonColor: globals.Main_Color,
                                          NameColor: Colors.white),
                                      ButtonWidget(
                                          name: "لا",
                                          height: 40,
                                          width: 100,
                                          BorderColor: globals.Main_Color,
                                          FontSize: 16,
                                          OnClickFunction: () {
                                            Navigator.of(context).pop();
                                          },
                                          BorderRaduis: 10,
                                          ButtonColor: globals.Main_Color,
                                          NameColor: Colors.white)
                                    ],
                                  );
                                },
                              );
                            } else {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    content: Text(
                                        'يوجد بيانات محلية , الرجاء تصدير البيانات ثم قم باستيراد البيانات'),
                                    actions: <Widget>[
                                      ButtonWidget(
                                          name: "حسنا",
                                          height: 40,
                                          width: 100,
                                          BorderColor: globals.Main_Color,
                                          FontSize: 16,
                                          OnClickFunction: () async {
                                            Navigator.pop(context);
                                          },
                                          BorderRaduis: 10,
                                          ButtonColor: globals.Main_Color,
                                          NameColor: Colors.white),
                                    ],
                                  );
                                },
                              );
                            }
                          },
                          child: Container(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.download,
                                  color: Colors.white,
                                ),
                                Text(
                                  "استيراد",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.white),
                                )
                              ],
                            ),
                          ),
                        )),
                  ],
                ),
              ),
            ),
          )
        ],
      )),
    );
  }

  DataDownloader dataDownloader = DataDownloader();

  @override
  void initState() {
    super.initState();
    setsettings();
  }

  setsettings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool? test_ponus1 = prefs.getBool('ponus1');
    setState(() {
      globals.isOnline = prefs.getBool('isOnline') ?? true;
    });
    bool? test_desc = prefs.getBool('desc');
    bool? test_ponus2 = prefs.getBool('ponus2');
    bool? test_discount = prefs.getBool('discount');
    // bool? test_notes = prefs.getBool('notes');
    bool? test_existed_qty = prefs.getBool('existed_qty');
    bool? _order_kashf_from_new_to_old =
        prefs.getBool('order_kashf_from_new_to_old');
    String? store_id_new = prefs.getString('store_id');
    bool? testDeliveryDate = prefs.getBool('deliveryDate');
    filteredCustomers = widget.CustomersArray;
    if (testDeliveryDate == true) {
      setState(() {
        globals.deliveryDate = true;
      });
    } else {
      setState(() {
        globals.deliveryDate = false;
      });
    }
    if (store_id_new == null) {
      setState(() {
        globals.store_id = "";
      });
    } else {
      setState(() {
        globals.store_id = store_id_new;
      });
    }

    if (test_ponus1 == true) {
      setState(() {
        globals.ponus1 = true;
      });
    } else {
      setState(() {
        globals.ponus1 = false;
      });
    }
    if (_order_kashf_from_new_to_old == true) {
      setState(() {
        globals.order_kashf_from_new_to_old = true;
      });
    } else {
      setState(() {
        globals.order_kashf_from_new_to_old = false;
      });
    }
    if (test_desc == true) {
      setState(() {
        globals.desc = true;
      });
    } else {
      setState(() {
        globals.desc = false;
      });
    }
    if (test_ponus2 == true) {
      setState(() {
        globals.ponus2 = true;
      });
    } else {
      setState(() {
        globals.ponus2 = false;
      });
    }
    if (test_discount == true) {
      setState(() {
        globals.discountSetting = true;
      });
    } else {
      setState(() {
        globals.discountSetting = false;
      });
    }
    if (test_existed_qty == true) {
      setState(() {
        globals.existed_qty = true;
      });
    } else {
      setState(() {
        globals.existed_qty = false;
      });
    }
  }
}
