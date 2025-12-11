import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quds_yaghmour/Screens/add_sarf/add_sarf.dart';
import 'package:quds_yaghmour/Screens/catch_receipt/catch_receipt.dart';
import 'package:quds_yaghmour/Screens/categories/categories.dart';
import 'package:quds_yaghmour/Screens/discount_ishar/discount_ishar.dart';
import 'package:quds_yaghmour/Screens/kashf_hesab/kashf_hesab.dart';
import 'package:quds_yaghmour/Screens/products/products.dart';
import 'package:quds_yaghmour/Screens/sarf/sarf.dart';
import 'package:quds_yaghmour/Server/server.dart';
import 'package:quds_yaghmour/Services/AppBar/appbar_back.dart';
import 'package:quds_yaghmour/main.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Services/Drawer/drawer.dart';
import '../add_product/add_product.dart';
import '../customers/customers.dart';
import 'customer_details_card/customer_details_card.dart';

class CustomerDetails extends StatefulWidget {
  final id, name, latt, long, l_active, priceCode;
  bool edit;
  CustomerDetails({
    Key? key,
    this.id,
    this.name,
    required this.priceCode,
    required this.edit,
    required this.l_active,
    required this.latt,
    required this.long,
  }) : super(key: key);

  @override
  State<CustomerDetails> createState() => _CustomerDetailsState();
}

class _CustomerDetailsState extends State<CustomerDetails> {
  @override
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
  TextEditingController idController = TextEditingController();
  var Price_Code;
  currentLocation() async {
    LocationData? currentLocation;
    var location = new Location();
    try {
      currentLocation = await location.getLocation();
    } on Exception {
      currentLocation = null;
    }
    double diff = calculateDistance(currentLocation!.latitude,
        currentLocation.longitude, widget.latt, widget.long);
    return diff;
  }

  double calculateDistance(lat1, lon1, lat2, lon2) {
    var p = 0.017453292519943295;
    var c = cos;
    var a = 0.5 -
        c((lat2 - lat1) * p) / 2 +
        c(lat1 * p) * c(lat2 * p) * (1 - c((lon2 - lon1) * p)) / 2;
    return 1000 * 12742 * asin(sqrt(a));
  }

  initiatePrefs() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? code_price = prefs.getString('price_code');
    setState(() {
      Price_Code = code_price;
    });
  }

  Timer? _timer;
  bool dontgo = false;
  _AnimatedFlutterLogoState() {
    _timer = new Timer(const Duration(milliseconds: 400), () {
      setState(() {});
    });
  }

  TextEditingController nameController = TextEditingController();
  editName() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? company_id = prefs.getInt('company_id');
    int? salesman_id = prefs.getInt('salesman_id');
    var url = 'http://app.qasrawi.ps:8800/quds_qasrawi/api/edit_customer_name';
    final response = await http.post(
      Uri.parse(url),
      body: {
        'customer_id': widget.id.toString(),
        'company_id': company_id.toString(),
        'salesman_id': salesman_id.toString(),
        'c_name': nameController.text,
      },
    );

    var data = jsonDecode(response.body);
    if (data['status'] == 'true') {
      Navigator.of(context, rootNavigator: true).pop();
      Fluttertoast.showToast(msg: "تم تعديل أسم الزبون بنجاح");
      Navigator.pop(context, true);
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (BuildContext context) => Customers(),
        ),
        (route) => false,
      );
    } else {
      Navigator.of(context, rootNavigator: true).pop();
      // print('fsdsdfs');
    }
  }

  Widget build(BuildContext context) {
    return Container(
      color: Main_Color,
      child: SafeArea(
        child: Scaffold(
          key: _scaffoldState,
          drawer: DrawerMain(),
          appBar: PreferredSize(
              child: AppBarBack(), preferredSize: Size.fromHeight(50)),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 20),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Visibility(
                      visible: widget.edit,
                      child: Padding(
                        padding: const EdgeInsets.only(
                            left: 10, right: 25, bottom: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: Text('تعديل بيانات المنتج'),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          TextField(
                                            controller: nameController,
                                            decoration: InputDecoration(
                                                labelText: 'أسم الزبون'),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                          child: Text('خروج'),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            // print("priceController.text");
                                            // print(priceController.text);
                                            if (nameController.text == "") {
                                              // Navigator.of(context, rootNavigator: true).pop();
                                              showDialog(
                                                context: context,
                                                builder:
                                                    (BuildContext context) {
                                                  return AlertDialog(
                                                    content: Text(
                                                      'الجراء ادخال أسم للزبون',
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                    actions: <Widget>[
                                                      InkWell(
                                                        onTap: () {
                                                          Navigator.of(context)
                                                              .pop();
                                                        },
                                                        child: Container(
                                                          width: 100,
                                                          height: 40,
                                                          decoration: BoxDecoration(
                                                              color: Main_Color,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          10)),
                                                          child: Center(
                                                            child: Text(
                                                              "حسنا",
                                                              style: TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Colors
                                                                      .white),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );
                                            } else {
                                              showDialog(
                                                context: context,
                                                builder:
                                                    (BuildContext context) {
                                                  return AlertDialog(
                                                    content: SizedBox(
                                                        height: 100,
                                                        width: 100,
                                                        child: Center(
                                                            child:
                                                                CircularProgressIndicator())),
                                                  );
                                                },
                                              );
                                              editName();
                                            }
                                          },
                                          child: Text('حفظ البيانات'),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              child: Container(
                                width: 120,
                                height: 40,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    Text(
                                      "تعديل الأسم",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          fontSize: 15),
                                    ),
                                    Icon(
                                      Icons.edit,
                                      color: Colors.white,
                                    )
                                  ],
                                ),
                                decoration: BoxDecoration(
                                    color: Main_Color,
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    // Padding(
                    //   padding: const EdgeInsets.only(top: 20),
                    //   child: Padding(
                    //     padding: const EdgeInsets.only(right: 20, left: 20),
                    //     child: Row(
                    //       mainAxisAlignment: MainAxisAlignment.spaceAround,
                    //       children: [
                    //         Expanded(
                    //           flex: 1,
                    //           child: Visibility(
                    //             visible: JUST,
                    //             child: InkWell(
                    //               onTap: () {
                    //                 setState(() {
                    //                   qr_barcode = true;
                    //                 });
                    //                 dontgo
                    //                     ? Navigator.of(context,
                    //                             rootNavigator: true)
                    //                         .pop()
                    //                     : lastStep();
                    //                 // setState(() {
                    //                 //   _scanBarcode = "";
                    //                 // });
                    //               },
                    //               child: Container(
                    //                 height: 50,
                    //                 child: Center(
                    //                   child: Text(
                    //                     "بحث عن طريق الباركود",
                    //                     style: TextStyle(
                    //                         fontWeight: FontWeight.bold,
                    //                         fontSize: 15,
                    //                         color: Colors.white),
                    //                   ),
                    //                 ),
                    //                 decoration: BoxDecoration(
                    //                     borderRadius: BorderRadius.circular(10),
                    //                     color: Main_Color),
                    //               ),
                    //             ),
                    //           ),
                    //         ),
                    //         SizedBox(
                    //           width: 20,
                    //         ),
                    //         Expanded(
                    //           flex: 1,
                    //           child: Visibility(
                    //             visible: JUST,
                    //             child: InkWell(
                    //               onTap: () {
                    //                 setState(() {
                    //                   qr_barcode = false;
                    //                 });
                    //                 dontgo
                    //                     ? Navigator.of(context,
                    //                             rootNavigator: true)
                    //                         .pop()
                    //                     : lastStep();
                    //                 // setState(() {
                    //                 //   _scanBarcode = "";
                    //                 // });
                    //               },
                    //               child: Container(
                    //                 height: 50,
                    //                 child: Center(
                    //                   child: Text(
                    //                     "بحث عن طريق QR",
                    //                     style: TextStyle(
                    //                         fontWeight: FontWeight.bold,
                    //                         fontSize: 15,
                    //                         color: Colors.white),
                    //                   ),
                    //                 ),
                    //                 decoration: BoxDecoration(
                    //                     borderRadius: BorderRadius.circular(10),
                    //                     color: Main_Color),
                    //               ),
                    //             ),
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ),
                    Container(
                      height: 500,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Visibility(
                            visible: widget.priceCode == "2" ||
                                    widget.priceCode == "21"
                                ? false
                                : true,
                            child: CustomerDetailsCard(
                              name: "فاتورة مبيعات",
                              my_icon: Icons.request_page,
                              navi: () async {
                                if (widget.l_active.toString() == "false") {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        content: SizedBox(
                                            height: 100,
                                            width: 100,
                                            child: Center(
                                                child:
                                                    CircularProgressIndicator())),
                                      );
                                    },
                                  );
                                  var distance = await currentLocation();
                                  if (distance > 50) {
                                    Navigator.of(context, rootNavigator: true)
                                        .pop();
                                    Fluttertoast.showToast(
                                        msg: "الرجاء الاقتراب من المحل ");
                                  } else {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => Products(
                                                  id: widget.id,
                                                  name: widget.name,
                                                )));
                                  }
                                } else {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => Products(
                                                id: widget.id,
                                                name: widget.name,
                                              )));
                                }
                              },
                            ),
                          ),

                          Visibility(
                            visible: JUST,
                            child: CustomerDetailsCard(
                              name: "سند قبض",
                              my_icon: Icons.money,
                              navi: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => CatchReceipt(
                                              name: widget.name.toString(),
                                              id: widget.id,
                                            )));
                              },
                            ),
                          ),
                          // Visibility(
                          //   visible: JUST,
                          //   child: CustomerDetailsCard(
                          //     name: "اشعار خصم",
                          //     my_icon: Icons.notification_important,
                          //     navi: () {
                          //       Navigator.push(
                          //           context,
                          //           MaterialPageRoute(
                          //               builder: (context) =>
                          //                   DiscountNotificationPage(
                          //                     customerID: widget.id.toString(),
                          //                     name: widget.name,
                          //                   )));
                          //     },
                          //   ),
                          // ),
                          // CustomerDetailsCard(
                          //   name: "الطلبيات",
                          //   my_icon: Icons.pages,
                          //   navi: () {
                          //     Navigator.push(context,
                          //         MaterialPageRoute(builder: (context) => Orders()));
                          //   },
                          // ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initiatePrefs();
  }
}
