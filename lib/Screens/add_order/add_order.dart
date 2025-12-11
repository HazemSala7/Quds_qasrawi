import 'dart:io';

import 'package:date_format/date_format.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quds_yaghmour/Screens/printer/printer.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:quds_yaghmour/Services/AppBar/appbar_back.dart';
import 'package:location/location.dart';
import 'package:pdf/pdf.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../LocalDB/DataBase/DataBase.dart';
import '../../LocalDB/Models/CartModel.dart';
import '../../LocalDB/Provider/CartProvider.dart';
import '../../Server/server.dart';
import '../../Services/Drawer/drawer.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:provider/provider.dart';
import '../customers/customers.dart';
import '../settings/settings_card/setting_Card.dart';

class AddOrder extends StatefulWidget {
  final id, total, fatora_id, customer_name;
  const AddOrder(
      {Key? key, this.id, this.total, this.customer_name, this.fatora_id})
      : super(key: key);

  @override
  State<AddOrder> createState() => _AddOrderState();
}

class _AddOrderState extends State<AddOrder> {
  @override
  var total_tax;
  final GlobalKey<ScaffoldState> _scaffoldState = GlobalKey();
  String price_code = "";
  String CASH = "";
  setContrllers() async {
    valueController.text = widget.total.toString();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? _price = prefs.getString('price_code');
    String? _allowedDiscount = prefs.getString('allowed_discount');
    String? cash = prefs.getString('cash');
    price_code = _price!;
    CASH = cash!;
    if (CASH == "yes") {
      isCash = true;
    } else {
      isCash = false;
    }
    discountValueController.text = _allowedDiscount.toString();
    calculateDiscount();
    setState(() {});
  }

  var listPDF = [];
  late FocusNode discountFocusNode;

  CartProvider? cartProvider;
  @override
  void initState() {
    super.initState();
    cartProvider = Provider.of<CartProvider>(context, listen: false);
    setContrllers();
    discountFocusNode = FocusNode();

    discountFocusNode.addListener(() {
      if (!discountFocusNode.hasFocus) {
        // User left the text field
        calculateDiscount();
      }
    });
  }

  // bool _isMounted = true;

  @override
  void dispose() {
    discountFocusNode.dispose();
    super.dispose();
  }

  void calculateDiscount() {
    valueController.text = widget.total.toString();
    double totalBefore = double.tryParse(valueController.text) ?? 0.0;
    double discountValue = double.tryParse(DiscountController.text) ?? 0.0;

    // Clamp the discount between 0 and 3
    if (discountValue < 0.0) {
      discountValue = 0.0;
      DiscountController.text = "0.00";
    } else if (discountValue > 3.0) {
      discountValue = 3.0;
      DiscountController.text = "3";
    }

    double totalAfter = totalBefore - ((discountValue / 100.0) * totalBefore);

    double remainder = totalAfter - totalAfter.floor();
    double lasttot = totalAfter;
    if (remainder >= 0.5) {
      lasttot += (1 - remainder);
    } else {
      lasttot -= remainder;
    }

    double discountPercentage = ((totalBefore - lasttot) / totalBefore) * 100;
    print(discountPercentage);
    DiscountController.text = discountPercentage.toString();
    totalAfter = lasttot;
    totalAfter = totalBefore -
        (totalBefore - lasttot) -
        double.parse(discountValueController.text);

    valueafterController.text = totalAfter.toStringAsFixed(2);
  }

  bool orders = false;
  Widget build(BuildContext context) {
    return Container(
      color: Main_Color,
      child: SafeArea(
        child: Scaffold(
          key: _scaffoldState,
          drawer: DrawerMain(),
          appBar: PreferredSize(
              child: AppBarBack(), preferredSize: Size.fromHeight(50)),
          body: SingleChildScrollView(
            child: Container(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "اضافه فاتوره",
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "قيمه الفاتوره",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      child: TextField(
                        controller: valueController,
                        obscureText: false,
                        readOnly: true,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: "قيمه الفاتوره",
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "رصيد الخصم",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      child: TextField(
                        controller: discountValueController,
                        obscureText: false,
                        readOnly: true,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: "رصيد الخصم",
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: isCash == true &&
                            (price_code.toString() == "2" ||
                                price_code.toString() == "21")
                        ? true
                        : false,
                    child: Padding(
                      padding:
                          const EdgeInsets.only(top: 20, right: 15, left: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            "الخصم",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Visibility(
                    visible: isCash == true &&
                            (price_code.toString() == "2" ||
                                price_code.toString() == "21")
                        ? true
                        : false,
                    child: Padding(
                      padding:
                          const EdgeInsets.only(right: 15, left: 15, top: 5),
                      child: Container(
                        height: 50,
                        width: double.infinity,
                        child: TextField(
                          focusNode: discountFocusNode,
                          keyboardType: TextInputType.numberWithOptions(
                              signed: true, decimal: true),
                          controller: DiscountController,
                          obscureText: false,
                          decoration: InputDecoration(
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: Color(0xff34568B), width: 2.0),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  width: 2.0, color: Color(0xffD6D3D3)),
                            ),
                            hintText: "من 1-3",
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "المجموع بعد الخصم",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      child: TextField(
                        controller: valueafterController,
                        obscureText: false,
                        readOnly: true,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: "المجموع بعد الخصم",
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 20, right: 15, left: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          "الملاحظات",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15, top: 5),
                    child: Container(
                      height: 100,
                      width: double.infinity,
                      child: TextField(
                        controller: NotesController,
                        obscureText: false,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff34568B), width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                width: 2.0, color: Color(0xffD6D3D3)),
                          ),
                          hintText: "ملاحظات",
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      // ================== CASH SWITCH ==================
                      Padding(
                        padding:
                            const EdgeInsets.only(top: 5, right: 15, left: 15),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                spreadRadius: 7,
                                blurRadius: 5,
                              ),
                            ],
                            borderRadius: BorderRadius.circular(4),
                            color: Colors.white,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  right: 15, left: 15, top: 10),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "نقدا",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14),
                                  ),
                                  FlutterSwitch(
                                    activeColor: Colors.green,
                                    width: 60.0,
                                    height: 30.0,
                                    toggleSize: 27.0,
                                    value: isCash,
                                    borderRadius: 30.0,
                                    padding: 3.0,
                                    onToggle: (val) {
                                      setState(() {
                                        isCash = val;
                                        if (!isCash)
                                          isVisa =
                                              false; // إذا أغلق نقدا → أغلق فيزا أيضا
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // ================== VISA SWITCH APPEARS ONLY IF CASH == TRUE ==================
                      if (isCash) ...[
                        Padding(
                          padding: const EdgeInsets.only(
                              top: 5, right: 15, left: 15),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: Colors.white,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 15, vertical: 10),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "فيزا",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14),
                                  ),
                                  FlutterSwitch(
                                    activeColor: Colors.blue,
                                    width: 60.0,
                                    height: 30.0,
                                    toggleSize: 27.0,
                                    value: isVisa,
                                    borderRadius: 30.0,
                                    padding: 3.0,
                                    onToggle: (val) {
                                      setState(() {
                                        isVisa = val;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],

                      // ================== VISA NUMBER INPUT WHEN VISA == TRUE ==================
                      if (isVisa) ...[
                        Padding(
                          padding: const EdgeInsets.only(
                              right: 15, left: 15, top: 5),
                          child: Container(
                            height: 60,
                            width: double.infinity,
                            child: TextField(
                              controller: visaNumberController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Color(0xff34568B), width: 2.0),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                      width: 2.0, color: Color(0xffD6D3D3)),
                                ),
                                hintText: "أدخل رقم الفيزا",
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        right: 25, left: 25, top: 35, bottom: 20),
                    child: MaterialButton(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10))),
                      height: 50,
                      minWidth: double.infinity,
                      color: Color(0xff34568B),
                      textColor: Colors.white,
                      child: Text(
                        "حفظ الفاتورة",
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      onPressed: isButtonDisabled
                          ? null
                          : () {
                              // Disable the button
                              setState(() {
                                isButtonDisabled = true;
                              });

                              showDialog(
                                context: context,
                                barrierDismissible:
                                    false, // Prevent dismissing by tapping outside
                                builder: (BuildContext context) {
                                  return WillPopScope(
                                    onWillPop: () async =>
                                        false, // Prevent back button
                                    child: AlertDialog(
                                      content: SizedBox(
                                        height: 100,
                                        width: 100,
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );

                              // Call your function (send) here
                              send();
                            },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool isCash = false; // نقدا
  bool isVisa = false; // فيزا
  TextEditingController visaNumberController = TextEditingController();

  bool isButtonDisabled = false;

  nothing() {}

  pdfFatoraA4() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? shop_no = prefs.getString('shop_no');
    var now = DateTime.now();
    var formatterDate = DateFormat('yyyy-MM-dd');
    var formatterTime = DateFormat('kk:mm:ss');
    String actualDate = formatterDate.format(now);
    String actualTime = formatterTime.format(now);
    var arabicFont =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Hacen_Tunisia.ttf"));
    var imagelogo = pw.MemoryImage(
      (await rootBundle.load('assets/quds_logo.jpeg')).buffer.asUint8List(),
    );
    List<pw.Widget> widgets = [];
    final title = pw.Column(
      children: [
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("شركه يغمور للتجاره",
                style: pw.TextStyle(fontSize: 20))),
        pw.SizedBox(
          height: 5,
        ),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("الخليل  - دوار المناره",
                style: pw.TextStyle(fontSize: 20))),
        pw.SizedBox(
          height: 5,
        ),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("0595324689", style: pw.TextStyle(fontSize: 20))),
        pw.SizedBox(
          height: 5,
        ),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Row(children: [
            pw.Text(actualDate.toString(),
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 17)),
            pw.SizedBox(width: 5),
            pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child:
                    pw.Text("التاريخ : ", style: pw.TextStyle(fontSize: 17))),
          ]),
        ]),
        pw.SizedBox(height: 5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text(widget.fatora_id.toString(),
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 17)),
            pw.SizedBox(width: 5),
            pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text(
                    shop_no == "999999999" ? "رقم :" : "فاتورة ضريبه رقم : ",
                    style: pw.TextStyle(fontSize: 17))),
          ],
        ),
        pw.SizedBox(height: 5),
        shop_no == "999999999"
            ? pw.Container()
            : pw.Column(
                children: [
                  pw.SizedBox(height: 2),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.end,
                    children: [
                      pw.Container(
                          width: 100,
                          height: 15,
                          child: pw.Center(
                              child: pw.Directionality(
                            textDirection: pw.TextDirection.rtl,
                            child: pw.Text("Original",
                                style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 17)),
                          ))),
                    ],
                  ),
                ],
              ),
        pw.SizedBox(height: 10),
        shop_no == "999999999"
            ? pw.Container()
            : pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
                pw.Text(shop_no.toString(),
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 17)),
                pw.SizedBox(width: 5),
                pw.Directionality(
                    textDirection: pw.TextDirection.rtl,
                    child: pw.Text("مشتغل مرخص : ",
                        style: pw.TextStyle(fontSize: 17))),
              ]),
        pw.SizedBox(
          height: 15,
        ),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(widget.customer_name.toString(),
                style: pw.TextStyle(fontSize: 17)),
          ),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child:
                  pw.Text("أسم الزبون : ", style: pw.TextStyle(fontSize: 17))),
        ]),
        pw.SizedBox(
          height: 5,
        ),
      ],
    );
    widgets.add(title);
    final firstrow = pw.Container(
      height: 40,
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
      ),
      child: pw.Padding(
        padding: const pw.EdgeInsets.only(right: 5, left: 5),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Expanded(
                flex: 1,
                child: pw.Container(
                  // decoration: pw.BoxDecoration(
                  //   border: pw.Border.all(color: PdfColors.grey400),
                  // ),
                  child: pw.Center(
                    child: pw.Text(
                      "المبلغ",
                      style: pw.TextStyle(fontSize: 17),
                    ),
                  ),
                ),
              ),
            ),
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Expanded(
                flex: 1,
                child: pw.Container(
                  child: pw.Center(
                    child: pw.Text(
                      "السعر",
                      style: pw.TextStyle(fontSize: 17),
                    ),
                  ),
                ),
              ),
            ),
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Expanded(
                flex: 1,
                child: pw.Container(
                  child: pw.Center(
                    child: pw.Text(
                      "الكمية",
                      style: pw.TextStyle(fontSize: 17),
                    ),
                  ),
                ),
              ),
            ),
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Expanded(
                flex: 2,
                child: pw.Container(
                  child: pw.Center(
                    child: pw.Text(
                      "الصنف",
                      style: pw.TextStyle(fontSize: 17),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    widgets.add(firstrow);
    final listview = pw.ListView.builder(
      itemCount: listPDF.length,
      itemBuilder: (context, index) {
        return pw.Container(
          height: 40,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400),
          ),
          child: pw.Padding(
            padding: const pw.EdgeInsets.only(right: 5, left: 5),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${listPDF[index]['total'] ?? ""}",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${listPDF[index]['p_price'] ?? ""}",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${listPDF[index]['p_quantity'] ?? ""}",
                          style: pw.TextStyle(
                            fontSize: 17,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 2,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${listPDF[index]['product_name'].length > 10 ? listPDF[index]['product_name'].substring(0, 10) + '...' : listPDF[index]['product_name'] ?? ""}",
                          style: pw.TextStyle(
                            fontSize: 4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    widgets.add(listview);
    final total =
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
      pw.SizedBox(height: 10),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(widget.total.toString(),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 17)),
        pw.SizedBox(width: 5),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("المجوع قبل الخصم : ",
                style: pw.TextStyle(fontSize: 17))),
      ]),
      pw.SizedBox(height: 10),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(DiscountController.text,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 17)),
        pw.SizedBox(width: 5),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(" الخصم : ", style: pw.TextStyle(fontSize: 17))),
      ]),
      pw.SizedBox(height: 10),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(valueController.text,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 17)),
        pw.SizedBox(width: 5),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("المجموع النهائي : ",
                style: pw.TextStyle(fontSize: 17))),
      ]),
    ]);
    widgets.add(total);
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(
          base: arabicFont,
        ),
        pageFormat: PdfPageFormat.a4,

        build: (context) => widgets, //here goes the widgets list
      ),
    );
    Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  pdfFatora8CM(FatoraQabd) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? shop_no = prefs.getString('shop_no');
    int? qabd_first_num = prefs.getInt('qabd_first_num');
    int? fawater_first_num = prefs.getInt('fawater_first_num');
    var now = DateTime.now();
    var formatterDate = DateFormat('yyyy-MM-dd');
    var formatterTime = DateFormat('kk:mm:ss');
    String actualDate = formatterDate.format(now);
    String actualTime = formatterTime.format(now);
    var arabicFont =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Hacen_Tunisia.ttf"));
    var imagelogo = pw.MemoryImage(
      (await rootBundle.load('assets/quds_logo.jpeg')).buffer.asUint8List(),
    );
    List<pw.Widget> widgets = [];
    final title = pw.Padding(
      padding: pw.EdgeInsets.only(left: 20),
      child: pw.Column(
        children: [
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
            pw.Row(children: [
              pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text("شركه القصراوي للمواد الغذائية",
                    style: pw.TextStyle(fontSize: 12)),
              ),
            ]),
          ]),
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
            pw.Row(children: [
              pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text("الخليل  - دوار التحرير",
                    style: pw.TextStyle(fontSize: 12)),
              ),
            ]),
          ]),
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
            pw.Row(children: [
              pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child:
                    pw.Text("02222595687", style: pw.TextStyle(fontSize: 12)),
              ),
            ]),
          ]),
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
            pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text(
                    "ـــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــــ",
                    style: pw.TextStyle(fontSize: 10))),
          ]),
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
            pw.Row(children: [
              pw.Text(actualDate.toString(),
                  style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold, fontSize: 12)),
              pw.SizedBox(width: 5),
              pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child:
                      pw.Text("التاريخ : ", style: pw.TextStyle(fontSize: 10))),
            ]),
          ]),
          pw.SizedBox(height: 2),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Text(FatoraQabd.toString(),
                  style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold, fontSize: 10)),
              pw.SizedBox(width: 5),
              pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Text(
                      shop_no == "999999999" ? "رقم :" : "فاتورة ضريبة رقم : ",
                      style: pw.TextStyle(fontSize: 10))),
            ],
          ),
          shop_no == "999999999"
              ? pw.Container()
              : pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.SizedBox(height: 2),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Container(
                            width: 130,
                            height: 15,
                            child: pw.Center(
                                child: pw.Directionality(
                              textDirection: pw.TextDirection.rtl,
                              child: pw.Text("Original",
                                  style: pw.TextStyle(
                                      fontWeight: pw.FontWeight.bold,
                                      fontSize: 10)),
                            ))),
                        pw.Row(children: [
                          pw.Directionality(
                              textDirection: pw.TextDirection.rtl,
                              child: pw.Padding(
                                padding: pw.EdgeInsets.all(12.0),
                                child: pw.Column(
                                  children: [
                                    pw.Text("مشتغل مرخص",
                                        style: pw.TextStyle(fontSize: 10)),
                                    pw.Text(shop_no.toString(),
                                        style: pw.TextStyle(fontSize: 10)),
                                  ],
                                ),
                              )),
                        ]),
                      ],
                    ),
                  ],
                ),
          pw.SizedBox(
            height: 2,
          ),
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text(widget.customer_name.toString(),
                  style: pw.TextStyle(fontSize: 10)),
            ),
            pw.SizedBox(width: 5),
            pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text("أسم الزبون : ",
                    style: pw.TextStyle(fontSize: 10))),
          ]),
          pw.SizedBox(
            height: 5,
          ),
        ],
      ),
    );
    widgets.add(title);
    final firstrow = pw.Padding(
      padding: pw.EdgeInsets.only(left: 20),
      child: pw.Container(
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey400),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Expanded(
                flex: 1,
                child: pw.Container(
                  // decoration: pw.BoxDecoration(
                  //   border: pw.Border.all(color: PdfColors.grey400),
                  // ),
                  child: pw.Center(
                    child: pw.Text(
                      "المبلغ",
                      style: pw.TextStyle(fontSize: 9),
                    ),
                  ),
                ),
              ),
            ),
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Expanded(
                flex: 1,
                child: pw.Container(
                  child: pw.Center(
                    child: pw.Text(
                      "السعر",
                      style: pw.TextStyle(fontSize: 9),
                    ),
                  ),
                ),
              ),
            ),
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Expanded(
                flex: 1,
                child: pw.Container(
                  child: pw.Center(
                    child: pw.Text(
                      "الكمية",
                      style: pw.TextStyle(fontSize: 9),
                    ),
                  ),
                ),
              ),
            ),
            pw.SizedBox(
              width: 15,
            ),
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Expanded(
                flex: 5,
                child: pw.Container(
                  child: pw.Center(
                    child: pw.Text(
                      "الصنف",
                      style: pw.TextStyle(fontSize: 9),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    widgets.add(firstrow);
    final listview = pw.Padding(
      padding: pw.EdgeInsets.only(left: 20),
      child: pw.ListView.builder(
        itemCount: listPDF.length,
        itemBuilder: (context, index) {
          return pw.Column(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 5, bottom: 5),
                child: pw.Container(
                  height: 15,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Directionality(
                        textDirection: pw.TextDirection.rtl,
                        child: pw.Container(
                          child: pw.Center(
                            child: pw.Text(
                              "${listPDF[index]['total'] ?? ""}",
                              style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ),
                      ),
                      pw.Directionality(
                        textDirection: pw.TextDirection.rtl,
                        child: pw.Container(
                          child: pw.Center(
                            child: pw.Text(
                              "${listPDF[index]['p_price'] ?? ""}",
                              style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ),
                      ),
                      pw.Directionality(
                        textDirection: pw.TextDirection.rtl,
                        child: pw.Container(
                          child: pw.Center(
                            child: pw.Text(
                              "${listPDF[index]['p_quantity'] ?? ""}",
                              style: pw.TextStyle(
                                fontSize: 9,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      pw.SizedBox(
                        width: 18,
                      ),
                      pw.Directionality(
                        textDirection: pw.TextDirection.rtl,
                        child: pw.Container(
                          child: pw.Text(
                            "${listPDF[index]['product_name'].length > 10 ? listPDF[index]['product_name'].substring(0, 10) + '...' : listPDF[index]['product_name'] ?? ""}",
                            style: pw.TextStyle(
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Directionality(
                    textDirection: pw.TextDirection.rtl,
                    child: pw.Container(
                      child: pw.Text(
                        listPDF[index]['product_name'].substring(10),
                        style: pw.TextStyle(
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
    widgets.add(listview);
    final total = pw.Padding(
      padding: pw.EdgeInsets.only(left: 20),
      child:
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
        pw.SizedBox(height: 5),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Text(widget.total.toString(),
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text("المجوع قبل الخصم : ",
                  style: pw.TextStyle(fontSize: 9))),
        ]),
        pw.SizedBox(height: 5),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Text(DiscountController.text,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text(" الخصم : ", style: pw.TextStyle(fontSize: 9))),
        ]),
        pw.SizedBox(height: 5),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Text(valueController.text,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Text("المجموع النهائي : ",
                  style: pw.TextStyle(fontSize: 9))),
        ]),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.start,
          children: [
            pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child: pw.Container(
                child: pw.Text(
                  "برنامج القدس للمحاسبة",
                  style: pw.TextStyle(
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          ],
        ),
      ]),
    );
    widgets.add(total);
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(
          base: arabicFont,
        ),
        pageFormat: PdfPageFormat(
          7 * PdfPageFormat.cm,
          20 * PdfPageFormat.cm,
        ),
        build: (context) => widgets,
      ),
    );
    final Uint8List pdfBytes = await pdf.save();
    if (!await FlutterFileDialog.isPickDirectorySupported()) {
      print("Picking directory not supported");
      return;
    }

    final pickedDirectory = await FlutterFileDialog.pickDirectory();
    if (pickedDirectory != null) {
      final filePath = await FlutterFileDialog.saveFileToDirectory(
        directory: pickedDirectory!,
        data: pdfBytes,
        mimeType: "pdf",
        fileName: "fileName",
        replace: true,
      );
    }
    Fluttertoast.showToast(
      msg: "تم تنزيل الملف بنجاح",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  pdfFatora5CM() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? shop_no = prefs.getString('shop_no');
    var now = DateTime.now();
    var formatterDate = DateFormat('yyyy-MM-dd');
    var formatterTime = DateFormat('kk:mm:ss');
    String actualDate = formatterDate.format(now);
    String actualTime = formatterTime.format(now);
    var arabicFont =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Hacen_Tunisia.ttf"));
    var imagelogo = pw.MemoryImage(
      (await rootBundle.load('assets/quds_logo.jpeg')).buffer.asUint8List(),
    );
    List<pw.Widget> widgets = [];
    final title = pw.Column(
      children: [
        pw.Container(
            height: 70,
            width: double.infinity,
            child: pw.Image(imagelogo, fit: pw.BoxFit.cover)),
        pw.SizedBox(
          height: 5,
        ),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Row(children: [
            pw.Text(actualDate.toString(),
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 6)),
            pw.SizedBox(width: 2),
            pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text("التاريخ : ", style: pw.TextStyle(fontSize: 6))),
          ]),
        ]),
        pw.SizedBox(height: 2),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text(widget.fatora_id.toString(),
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 6)),
            pw.SizedBox(width: 5),
            pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text(
                    shop_no == "999999999" ? "رقم :" : "فاتورة ضريبه رقم : ",
                    style: pw.TextStyle(fontSize: 6))),
          ],
        ),
        shop_no == "999999999"
            ? pw.Container()
            : pw.Column(
                children: [
                  pw.SizedBox(height: 2),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.end,
                    children: [
                      pw.Container(
                          width: 50,
                          height: 15,
                          child: pw.Center(
                              child: pw.Directionality(
                            textDirection: pw.TextDirection.rtl,
                            child: pw.Text("Original",
                                style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 6)),
                          ))),
                    ],
                  ),
                ],
              ),
        pw.SizedBox(height: 2),
        shop_no == "999999999"
            ? pw.Container()
            : pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
                pw.Text(shop_no.toString(),
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 6)),
                pw.SizedBox(width: 5),
                pw.Directionality(
                    textDirection: pw.TextDirection.rtl,
                    child: pw.Text("مشتغل مرخص : ",
                        style: pw.TextStyle(fontSize: 6))),
              ]),
        pw.SizedBox(
          height: 2,
        ),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(widget.customer_name.toString(),
                style: pw.TextStyle(fontSize: 6)),
          ),
          pw.SizedBox(width: 5),
          pw.Directionality(
              textDirection: pw.TextDirection.rtl,
              child:
                  pw.Text("أسم الزبون : ", style: pw.TextStyle(fontSize: 6))),
        ]),
        pw.SizedBox(
          height: 5,
        ),
      ],
    );
    widgets.add(title);
    final firstrow = pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 1,
              child: pw.Container(
                // decoration: pw.BoxDecoration(
                //   border: pw.Border.all(color: PdfColors.grey400),
                // ),
                child: pw.Center(
                  child: pw.Text(
                    "المبلغ",
                    style: pw.TextStyle(fontSize: 6),
                  ),
                ),
              ),
            ),
          ),
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 1,
              child: pw.Container(
                child: pw.Center(
                  child: pw.Text(
                    "السعر",
                    style: pw.TextStyle(fontSize: 6),
                  ),
                ),
              ),
            ),
          ),
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 1,
              child: pw.Container(
                child: pw.Center(
                  child: pw.Text(
                    "الكمية",
                    style: pw.TextStyle(fontSize: 6),
                  ),
                ),
              ),
            ),
          ),
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Expanded(
              flex: 2,
              child: pw.Container(
                child: pw.Center(
                  child: pw.Text(
                    "الصنف",
                    style: pw.TextStyle(fontSize: 6),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    widgets.add(firstrow);
    final listview = pw.ListView.builder(
      itemCount: listPDF.length,
      itemBuilder: (context, index) {
        return pw.Padding(
          padding: const pw.EdgeInsets.only(top: 5),
          child: pw.Container(
            height: 15,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${listPDF[index]['total'] ?? ""}",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 6,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${listPDF[index]['p_price'] ?? ""}",
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 6,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 1,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${listPDF[index]['p_quantity'] ?? ""}",
                          style: pw.TextStyle(
                            fontSize: 6,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                pw.Directionality(
                  textDirection: pw.TextDirection.rtl,
                  child: pw.Expanded(
                    flex: 2,
                    child: pw.Container(
                      child: pw.Center(
                        child: pw.Text(
                          "${listPDF[index]['product_name'].length > 10 ? listPDF[index]['product_name'].substring(0, 10) + '...' : listPDF[index]['product_name'] ?? ""}",
                          style: pw.TextStyle(
                            fontSize: 4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    widgets.add(listview);
    final total =
        pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
      pw.SizedBox(height: 5),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(widget.total.toString(),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 6)),
        pw.SizedBox(width: 2),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("المجوع قبل الخصم : ",
                style: pw.TextStyle(fontSize: 6))),
      ]),
      pw.SizedBox(height: 5),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(DiscountController.text,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 6)),
        pw.SizedBox(width: 2),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text(" الخصم : ", style: pw.TextStyle(fontSize: 6))),
      ]),
      pw.SizedBox(height: 5),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Text(valueController.text,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 6)),
        pw.SizedBox(width: 2),
        pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Text("المجموع النهائي : ",
                style: pw.TextStyle(fontSize: 6))),
      ]),
    ]);
    widgets.add(total);
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(
          base: arabicFont,
        ),
        pageFormat: PdfPageFormat(
          4 * PdfPageFormat.cm,
          20 * PdfPageFormat.cm,
        ),

        build: (context) => widgets, //here goes the widgets list
      ),
    );
    Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  TimeOfDay selectedTime = TimeOfDay(hour: 00, minute: 00);
  String setTimet = '';
  TextEditingController Controller = TextEditingController();

  String _hour = '', _minute = '', _time = '';

  Future<Null> sat_start(BuildContext context) async {
    TimeOfDay? picked1 = await showTimePicker(
        context: context,
        initialTime: selectedTime,
        initialEntryMode: TimePickerEntryMode.dial,
        builder: (BuildContext context, Widget? child) {
          return MediaQuery(
              data:
                  MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
              child: child!);
        });

    if (picked1 != null)
      setState(() {
        selectedTime = picked1;
        _hour = selectedTime.hour.toString();
        _minute = selectedTime.minute.toString();
        _time = _hour + ' : ' + _minute;
        Controller.text = _time;
        Controller.text = formatDate(
            DateTime(2019, 08, 1, selectedTime.hour, selectedTime.minute),
            [HH, ':', nn, ":", "00"]).toString();
      });
  }

  TextEditingController dateinput = TextEditingController();
  _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(
            2000), //DateTime.now() - not to allow to choose before today.
        lastDate: DateTime(2101));

    if (pickedDate != null) {
      // print(pickedDate); //pickedDate output format => 2021-03-10 00:00:00.000
      String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
      // print(
      //     formattedDate); //formatted date output using intl package =>  2021-03-16
      //you can implement different kind of Date Format here according to your requirement

      setState(() {
        dateinput.text = formattedDate; //set output date to TextField value.
      });
    } else {
      // print("Date is not selected");
    }
  }

  TextEditingController DiscountController = TextEditingController();
  TextEditingController valueController = TextEditingController();
  TextEditingController discountValueController = TextEditingController();
  TextEditingController valueafterController = TextEditingController();
  TextEditingController NotesController = TextEditingController();

  Future<String?> _getId() async {
    var deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      // import 'dart:io'
      var iosDeviceInfo = await deviceInfo.iosInfo;
      return iosDeviceInfo.identifierForVendor; // unique ID on iOS
    } else if (Platform.isAndroid) {
      var androidDeviceInfo = await deviceInfo.androidInfo;
      return androidDeviceInfo.androidId; // unique ID on Android
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'حسنا',
                style: TextStyle(color: Color(0xff34568B)),
              ),
            ),
          ],
        );
      },
    );
  }

  send() async {
    try {
      if (double.parse(valueafterController.text) < 1) {
        Navigator.of(context, rootNavigator: true).pop();
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              content: Text('المجموع بعد الخصم لا يمكن ان يكون أقل 1'),
              actions: <Widget>[
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'حسنا',
                    style: TextStyle(color: Color(0xff34568B)),
                  ),
                ),
              ],
            );
          },
        );
      } else {
        print("test");
        if (double.parse(valueController.text.toString()) == 0.0) {
          Navigator.of(context, rootNavigator: true).pop();
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                content: Text('المجموع لا يمكن أن يساوي صفر'),
                actions: <Widget>[
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      'حسنا',
                      style: TextStyle(color: Color(0xff34568B)),
                    ),
                  ),
                ],
              );
            },
          );
        } else {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          LocationData? currentLocation;
          var location = new Location();
          try {
            currentLocation = await location.getLocation();
          } on Exception {
            currentLocation = null;
          }

          // if (!mounted) return;
          var now = DateTime.now();
          var formatterDate = DateFormat('yy-MM-dd');
          var formatterTime = DateFormat('kk:mm:ss');
          String actualDate = formatterDate.format(now);
          String actualTime = formatterTime.format(now);
          int? company_id = prefs.getInt('company_id');
          int? salesman_id = prefs.getInt('salesman_id');
          String? store_id_order = prefs.getString('store_id');
          var headers = {'ContentType': 'application/json'};
          var urlMax =
              'http://app.qasrawi.ps:8800/quds_qasrawi/api/max_variables/$company_id/$salesman_id';
          var responseMax = await http.get(Uri.parse(urlMax), headers: headers);
          var FatoraQabd = jsonDecode(responseMax.body)['max_fawater'] ?? 1;
          String? deviceId = await _getId();
          List<Map<String, dynamic>> productsArray =
              cartProvider!.getProductsArray();
          String jsonData = jsonEncode(productsArray);
          List<dynamic> parsedData = jsonDecode(jsonData);
          List ProductsIDarray = [];
          List ProductsNamearray = [];
          List qtyArray = [];
          List priceArray = [];
          List ponus1Array = [];
          List ponus2Array = [];
          List discountArray = [];
          List totalArray = [];
          List notesArray = [];
          for (int i = 0; i < parsedData.length; i++) {
            ProductsIDarray.add(parsedData[i]["product_id"]);
            ProductsNamearray.add(parsedData[i]["name"]);
            priceArray.add(parsedData[i]["price"]);
            qtyArray.add(parsedData[i]["quantity"]);
            ponus1Array.add(parsedData[i]["ponus1"]);
            ponus2Array.add(0);
            discountArray.add(0);
            totalArray.add(0);
            notesArray.add("-");
          }

          var url = 'http://app.qasrawi.ps:8800/quds_qasrawi/api/add_order';
          var request = new http.MultipartRequest("POST", Uri.parse(url));
          for (int i = 0; i < ProductsIDarray.length; i++) {
            request.fields['product_id[$i]'] = ProductsIDarray[i].toString();
          }
          for (int i = 0; i < ProductsNamearray.length; i++) {
            request.fields['product_name[$i]'] =
                ProductsNamearray[i].toString();
          }
          for (int i = 0; i < priceArray.length; i++) {
            request.fields['p_price[$i]'] = priceArray[i].toString();
          }
          for (int i = 0; i < qtyArray.length; i++) {
            request.fields['p_quantity[$i]'] = qtyArray[i].toString();
          }
          for (int i = 0; i < ponus1Array.length; i++) {
            request.fields['bonus1[$i]'] = ponus1Array[i].toString();
          }
          for (int i = 0; i < ponus2Array.length; i++) {
            request.fields['bonus2[$i]'] = ponus2Array[i].toString();
          }
          for (int i = 0; i < discountArray.length; i++) {
            request.fields['discount[$i]'] = discountArray[i].toString();
          }
          for (int i = 0; i < totalArray.length; i++) {
            request.fields['total[$i]'] = totalArray[i].toString();
          }
          for (int i = 0; i < notesArray.length; i++) {
            request.fields['notes[$i]'] = notesArray[i].toString();
          }
          request.fields['f_date'] = actualDate.toString();
          request.fields['allowed_discount'] = discountValueController.text;
          request.fields['device_id'] = deviceId!;
          request.fields['customer_id'] = widget.id.toString();
          request.fields['company_id'] = company_id.toString();
          request.fields['salesman_id'] = salesman_id.toString();
          request.fields['lattiude'] = currentLocation!.latitude.toString();
          request.fields['longitude'] = currentLocation.longitude.toString();
          request.fields['f_code'] = "1";
          request.fields['cash'] = isCash.toString();
          request.fields['visa'] = isVisa.toString();
          request.fields['visa_number'] = visaNumberController.text;
          var f_dos = (double.parse(DiscountController.text == ""
                      ? "0"
                      : DiscountController.text) /
                  100) *
              double.parse(valueController.text);
          request.fields['f_discount'] = f_dos.toString();
          request.fields['store_id'] = store_id_order.toString();
          request.fields['notes'] =
              NotesController.text == "" ? "-" : NotesController.text;
          request.fields['f_time'] = actualTime.toString();
          if (store_id_order == "") {
            Navigator.of(context, rootNavigator: true).pop();
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  content:
                      Text("الرجاء اضافه رقم المخزن في صفحه تعريفات أوليه"),
                  actions: <Widget>[
                    InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        'حسنا',
                        style: TextStyle(color: Color(0xff34568B)),
                      ),
                    ),
                  ],
                );
              },
            );
          } else {
            request.headers.addAll(headers);
            var response = await request.send();
            response.stream.transform(utf8.decoder).listen((value) async {
              Map valueMap = json.decode(value);
              if (valueMap['status'].toString() == 'true') {
                Navigator.of(context, rootNavigator: true).pop();
                Fluttertoast.showToast(msg: "تم اضافه الفاتوره بنجاح");
                cartProvider!.clearCart();
                if (print_order) {
                  pdfFatora8CM(FatoraQabd);
                }
                if (discountValueController.text != "0") {
                  updateCustomerDiscount(
                      customerId: int.parse(widget.id.toString()),
                      allowedDiscount: 0.0);
                }

                Navigator.pop(context);
                Navigator.pop(context);
                Navigator.pop(context);
              } else {
                Navigator.of(context, rootNavigator: true).pop();
                Fluttertoast.showToast(
                    msg:
                        "قمت باضافة نفس الفاتورة خلال أقل من 100 ثانية , يرجى المحاولة فيما بعد");
              }
            });
          }
        }
      }
    } catch (e) {
      print("here");
      Navigator.of(context, rootNavigator: true).pop();
      _showErrorDialog("حدث خطأ: ${e.toString()}");
    }
  }

  Future<void> updateCustomerDiscount({
    required int customerId,
    required double allowedDiscount,
  }) async {
    final url = Uri.parse(
        'https://yourdomain.com/api/customers/$customerId/update-discount');

    final response = await http.post(
      url,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        // Add Authorization if needed, e.g.:
        // 'Authorization': 'Bearer YOUR_TOKEN',
      },
      body: jsonEncode({
        'allowed_discount': allowedDiscount,
      }),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      print('Success: ${json['message']}');
    } else {
      print('Failed: ${response.body}');
    }
  }
}
